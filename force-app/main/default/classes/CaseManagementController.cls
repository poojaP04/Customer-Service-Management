
public with sharing class CaseManagementController {

    private static final Integer DEFAULT_PAGE_SIZE = 50;
    private static final Integer MAX_PAGE_SIZE = 100;
    private static final Integer MAX_OFFSET = 2000;

    // =====================================================
    // READ: GET ALL CASES
    // =====================================================

    @AuraEnabled(cacheable=true)
    public static List<Case> getCases(
        String searchKey,
        String statusFilter,
        String priorityFilter
    ) {
        return queryCases(
            searchKey,
            statusFilter,
            priorityFilter,
            200,
            0
        );
    }

    // =====================================================
    // READ: GET PAGINATED CASES
    // =====================================================

    @AuraEnabled(cacheable=true)
    public static List<Case> getCasesPage(
        String searchKey,
        String statusFilter,
        String priorityFilter,
        Integer pageSize,
        Integer offsetValue
    ) {
        Integer safePageSize = pageSize == null
            ? DEFAULT_PAGE_SIZE
            : pageSize;

        Integer safeOffset = offsetValue == null
            ? 0
            : offsetValue;

        if (safePageSize < 1) {
            safePageSize = DEFAULT_PAGE_SIZE;
        }

        if (safePageSize > MAX_PAGE_SIZE) {
            safePageSize = MAX_PAGE_SIZE;
        }

        if (safeOffset < 0) {
            safeOffset = 0;
        }

        if (safeOffset > MAX_OFFSET) {
            throw new AuraHandledException(
                'The maximum pagination offset is 2000. ' +
                'Please refine your search.'
            );
        }

        return queryCases(
            searchKey,
            statusFilter,
            priorityFilter,
            safePageSize,
            safeOffset
        );
    }

    // =====================================================
    // SHARED QUERY LOGIC
    // =====================================================

    private static List<Case> queryCases(
        String searchKey,
        String statusFilter,
        String priorityFilter,
        Integer pageSize,
        Integer offsetValue
    ) {
        String searchTerm = '%' +
            (String.isBlank(searchKey) ? '' : searchKey.trim()) +
            '%';

        String queryString =
            'SELECT Id, CaseNumber, Subject, Status, Priority, ' +
            'Origin, Type, CreatedDate, LastModifiedDate, ' +
            'Owner.Name, Account.Name, Contact.Name, ' +
            'Category__c, SLA_Status__c, Escalation_Status__c, ' +
            'Resolution_Date__c ' +
            'FROM Case ' +
            'WHERE (CaseNumber LIKE :searchTerm ' +
            'OR Subject LIKE :searchTerm)';

        if (!String.isBlank(statusFilter) &&
            statusFilter != 'All') {

            queryString += ' AND Status = :statusFilter';
        }

        if (!String.isBlank(priorityFilter) &&
            priorityFilter != 'All') {

            queryString += ' AND Priority = :priorityFilter';
        }

        queryString +=
            ' ORDER BY LastModifiedDate DESC, Id DESC' +
            ' LIMIT :pageSize OFFSET :offsetValue';

        return Database.query(
            queryString,
            AccessLevel.USER_MODE
        );
    }

    // =====================================================
    // CREATE: CREATE A NEW CASE
    // =====================================================

    @AuraEnabled
    public static Id createCase(
        String subject,
        String description,
        String priority,
        String origin,
        String status,
        Id accountId,
        Id contactId
    ) {
        if (String.isBlank(subject)) {
            throw new AuraHandledException(
                'Case Subject is required.'
            );
        }

        if (String.isBlank(origin)) {
            throw new AuraHandledException(
                'Case Origin is required.'
            );
        }

        Case newCase = new Case(
            Subject = subject.trim(),
            Description = description,
            Priority = String.isBlank(priority)
                ? 'Medium'
                : priority,
            Origin = origin,
            Status = String.isBlank(status)
                ? 'New'
                : status,
            AccountId = accountId,
            ContactId = contactId
        );

        try {
            Database.insert(
                newCase,
                AccessLevel.USER_MODE
            );

            return newCase.Id;

        } catch (DmlException e) {
            throw new AuraHandledException(
                'Unable to create Case: ' +
                e.getDmlMessage(0)
            );
        }
    }

    // =====================================================
    // UPDATE: UPDATE CASE DETAILS
    // =====================================================

    @AuraEnabled
    public static void updateCase(
        Id caseId,
        String subject,
        String description,
        String priority,
        String status,
        String origin
    ) {
        if (caseId == null) {
            throw new AuraHandledException(
                'Case ID is required.'
            );
        }

        if (String.isBlank(subject)) {
            throw new AuraHandledException(
                'Case Subject is required.'
            );
        }

        if (String.isBlank(priority) ||
            String.isBlank(status) ||
            String.isBlank(origin)) {

            throw new AuraHandledException(
                'Priority, Status and Origin are required.'
            );
        }

        Case caseToUpdate = new Case(
            Id = caseId,
            Subject = subject.trim(),
            Description = description,
            Priority = priority,
            Status = status,
            Origin = origin
        );

        try {
            Database.update(
                caseToUpdate,
                AccessLevel.USER_MODE
            );

        } catch (DmlException e) {
            throw new AuraHandledException(
                'Unable to update Case: ' +
                e.getDmlMessage(0)
            );
        }
    }

    // =====================================================
    // UPDATE: UPDATE CASE STATUS ONLY
    // =====================================================

    @AuraEnabled
    public static void updateCaseStatus(
        Id caseId,
        String newStatus
    ) {
        if (caseId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException(
                'Case ID and new status are required.'
            );
        }

        Set<String> validStatuses = new Set<String>();

        for (Schema.PicklistEntry entry :
            Case.Status.getDescribe().getPicklistValues()) {

            if (entry.isActive()) {
                validStatuses.add(entry.getValue());
            }
        }

        if (!validStatuses.contains(newStatus)) {
            throw new AuraHandledException(
                'The specified Case status is invalid.'
            );
        }

        if (!Case.SObjectType.getDescribe().isAccessible() ||
            !Case.SObjectType.getDescribe().isUpdateable() ||
            !Case.Status.getDescribe().isAccessible() ||
            !Case.Status.getDescribe().isUpdateable()) {

            throw new AuraHandledException(
                'You do not have permission to update Case status.'
            );
        }

        List<Case> matchingCases = [
            SELECT Id, Status
            FROM Case
            WHERE Id = :caseId
            WITH USER_MODE
            LIMIT 1
        ];

        if (matchingCases.isEmpty()) {
            throw new AuraHandledException(
                'The Case was not found or is not accessible.'
            );
        }

        Case caseToUpdate = matchingCases[0];
        caseToUpdate.Status = newStatus;

        Database.update(
            caseToUpdate,
            AccessLevel.USER_MODE
        );
    }

    // =====================================================
    // DELETE: DELETE A CASE
    // =====================================================

    @AuraEnabled
    public static void deleteCase(Id caseId) {

        if (caseId == null) {
            throw new AuraHandledException(
                'Case ID is required.'
            );
        }

        Case caseToDelete = new Case(
            Id = caseId
        );

        try {
            Database.delete(
                caseToDelete,
                AccessLevel.USER_MODE
            );

        } catch (DmlException e) {
            throw new AuraHandledException(
                'Unable to delete Case: ' +
                e.getDmlMessage(0)
            );
        }
    }
}
