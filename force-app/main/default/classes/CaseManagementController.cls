
public with sharing class CaseManagementController {

    private static final Integer DEFAULT_PAGE_SIZE = 50;
    private static final Integer MAX_PAGE_SIZE = 100;
    private static final Integer MAX_OFFSET = 2000;

    // Existing method: preserves current search and Browse Cases behavior.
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

    // New method: retrieves one page of Cases.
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

    // Shared query logic for normal and paginated retrieval.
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
}
