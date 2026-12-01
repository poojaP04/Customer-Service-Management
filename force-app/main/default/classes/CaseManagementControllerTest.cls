
@IsTest
private class CaseManagementControllerTest {

    // =====================================================
    // TEST DATA
    // =====================================================

    @TestSetup
    static void setupTestData() {

        Account testAccount = new Account(
            Name = 'Test Support Account'
        );
        insert testAccount;

        List<Case> casesToInsert = new List<Case>();

        for (Integer i = 1; i <= 60; i++) {

            casesToInsert.add(new Case(
                Subject = 'Support Case ' + i,
                Status = (i == 1) ? 'New' : 'Working',
                Origin = 'Web',
                Priority = (i == 1) ? 'High' : 'Medium',
                AccountId = testAccount.Id
            ));
        }

        casesToInsert[0].Subject = 'Billing inquiry';
        casesToInsert[1].Subject = 'Technical issue';

        insert casesToInsert;
    }

    // =====================================================
    // READ TESTS
    // =====================================================

    @IsTest
    static void testGetCasesWithoutFilters() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCases('', 'All', 'All');

        Test.stopTest();

        System.assertEquals(60, results.size());
    }

    @IsTest
    static void testSearchBySubject() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCases(
                'Billing inquiry', 'All', 'All'
            );

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Billing inquiry', results[0].Subject);
    }

    @IsTest
    static void testSearchByCaseNumber() {

        Case testCase = [
            SELECT CaseNumber
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCases(
                testCase.CaseNumber, 'All', 'All'
            );

        Test.stopTest();

        System.assertEquals(1, results.size());
    }

    @IsTest
    static void testStatusAndPriorityFilters() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCases(
                '', 'Working', 'High'
            );

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Working', results[0].Status);
        System.assertEquals('High', results[0].Priority);
    }

    // =====================================================
    // PAGINATION TESTS
    // =====================================================

    @IsTest
    static void testGetCasesPage() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCasesPage(
                '', 'All', 'All', 10, 0
            );

        Test.stopTest();

        System.assertEquals(10, results.size());
    }

    @IsTest
    static void testDefaultPageSize() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCasesPage(
                '', 'All', 'All', null, null
            );

        Test.stopTest();

        System.assertEquals(50, results.size());
    }

    @IsTest
    static void testMaximumPageSize() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCasesPage(
                '', 'All', 'All', 150, 0
            );

        Test.stopTest();

        System.assertEquals(60, results.size());
    }

    @IsTest
    static void testNegativeOffset() {

        Test.startTest();

        List<Case> results =
            CaseManagementController.getCasesPage(
                '', 'All', 'All', 10, -1
            );

        Test.stopTest();

        System.assertEquals(10, results.size());
    }

    @IsTest
    static void testMaximumOffsetExceeded() {

        Test.startTest();

        try {

            CaseManagementController.getCasesPage(
                '', 'All', 'All', 10, 2001
            );

            System.assert(
                false,
                'Expected exception for offset above 2000.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    // =====================================================
    // CREATE CASE TESTS
    // =====================================================

    @IsTest
    static void testCreateCaseSuccessfully() {

        Account testAccount = [
            SELECT Id
            FROM Account
            WHERE Name = 'Test Support Account'
            LIMIT 1
        ];

        Test.startTest();

        Id createdCaseId =
            CaseManagementController.createCase('New API Case',
                'Created through Apex controller',
                'Notes for test',
                'Medium',
                'Web',
                'New',
                testAccount.Id,
                null);

        Test.stopTest();

        Case createdCase = [
            SELECT Id, Subject, Description, Priority,
                   Origin, Status, AccountId, Resolution_Notes__c
            FROM Case
            WHERE Id = :createdCaseId
        ];

        System.assertEquals('New API Case', createdCase.Subject);
        System.assertEquals(
            'Created through Apex controller',
            createdCase.Description
        );
        System.assertEquals('Medium', createdCase.Priority);
        System.assertEquals('Web', createdCase.Origin);
        System.assertEquals(testAccount.Id, createdCase.AccountId);
        System.assertEquals('Notes for test', createdCase.Resolution_Notes__c);
    }

    @IsTest
    static void testCreateCaseDefaultValues() {

        Test.startTest();

        Id createdCaseId =
            CaseManagementController.createCase('Default Value Case',
                'Testing default values',
                'Notes for test',
                null,
                'Web',
                null,
                null,
                null);

        Test.stopTest();

        Case createdCase = [
            SELECT Id, Priority, Status
            FROM Case
            WHERE Id = :createdCaseId
        ];

        System.assertEquals('Medium', createdCase.Priority);
        System.assertEquals('New', createdCase.Status);
    }

    @IsTest
    static void testCreateCaseRequiresSubject() {

        Test.startTest();

        try {

            CaseManagementController.createCase('',
                'Test Description',
                'Notes for test',
                'Medium',
                'Web',
                'New',
                null,
                null);

            System.assert(
                false,
                'Expected exception for missing Subject.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    @IsTest
    static void testCreateCaseRequiresOrigin() {

        Test.startTest();

        try {

            CaseManagementController.createCase('Test Case',
                'Test Description',
                'Notes for test',
                'Medium',
                '',
                'New',
                null,
                null);

            System.assert(
                false,
                'Expected exception for missing Origin.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    // =====================================================
    // UPDATE CASE TESTS
    // =====================================================

    @IsTest
    static void testUpdateCaseSuccessfully() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        CaseManagementController.updateCase(testCase.Id,
            'Updated Billing Inquiry',
            'Updated case description',
            'Notes for test',
            'Medium',
            'Working',
            'Web');

        Test.stopTest();

        Case updatedCase = [
            SELECT Subject, Description, Priority,
                   Status, Origin, Resolution_Notes__c
            FROM Case
            WHERE Id = :testCase.Id
        ];

        System.assertEquals(
            'Updated Billing Inquiry',
            updatedCase.Subject
        );
        System.assertEquals(
            'Updated case description',
            updatedCase.Description
        );
        System.assertEquals('Medium', updatedCase.Priority);
        System.assertEquals('Working', updatedCase.Status);
        System.assertEquals('Web', updatedCase.Origin);
        System.assertEquals('Notes for test', updatedCase.Resolution_Notes__c);
    }

    @IsTest
    static void testUpdateCaseRequiresId() {

        Test.startTest();

        try {

            CaseManagementController.updateCase(null,
                'Updated Subject',
                'Description',
                'Notes for test',
                'Medium',
                'Working',
                'Web');

            System.assert(
                false,
                'Expected exception for missing Case ID.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    @IsTest
    static void testUpdateCaseRequiresSubject() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        try {

            CaseManagementController.updateCase(testCase.Id,
                '',
                'Description',
                'Notes for test',
                'Medium',
                'Working',
                'Web');

            System.assert(
                false,
                'Expected exception for missing Subject.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    @IsTest
    static void testUpdateCaseRequiresOtherFields() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        try {

            CaseManagementController.updateCase(testCase.Id,
                'Updated Subject',
                'Description',
                'Notes for test',
                '',
                'Working',
                'Web');

            System.assert(
                false,
                'Expected exception for missing required fields.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    // =====================================================
    // UPDATE CASE STATUS TESTS
    // =====================================================

    @IsTest
    static void testUpdateCaseStatus() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        CaseManagementController.updateCaseStatus(
            testCase.Id, 'Working'
        );

        Test.stopTest();

        Case updatedCase = [
            SELECT Status
            FROM Case
            WHERE Id = :testCase.Id
        ];

        System.assertEquals('Working', updatedCase.Status);
    }

    @IsTest
    static void testUpdateCaseStatusRequiresInputs() {

        Test.startTest();

        try {

            CaseManagementController.updateCaseStatus(
                null, 'Working'
            );

            System.assert(
                false,
                'Expected exception for missing Case ID.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    @IsTest
    static void testUpdateCaseStatusInvalidValue() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        try {

            CaseManagementController.updateCaseStatus(
                testCase.Id, 'InvalidStatus'
            );

            System.assert(
                false,
                'Expected exception for invalid status.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }

    // =====================================================
    // DELETE CASE TESTS
    // =====================================================

    @IsTest
    static void testDeleteCaseSuccessfully() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Technical issue'
            LIMIT 1
        ];

        Test.startTest();

        CaseManagementController.deleteCase(testCase.Id);

        Test.stopTest();

        Integer remainingCases = [
            SELECT COUNT()
            FROM Case
            WHERE Id = :testCase.Id
        ];

        System.assertEquals(0, remainingCases);
    }

    @IsTest
    static void testDeleteCaseRequiresId() {

        Test.startTest();

        try {

            CaseManagementController.deleteCase(null);

            System.assert(
                false,
                'Expected exception for missing Case ID.'
            );

        } catch (AuraHandledException expectedException) {

            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }
    // =====================================================
    // RESOLUTION NOTES / CLOSED CASE TESTS
    // =====================================================

    @IsTest
    static void testCreateClosedCaseWithResolutionNotes() {
        Test.startTest();
        Id caseId = CaseManagementController.createCase(
            'Resolved during intake',
            'Customer issue resolved',
            'Confirmed resolution with customer',
            'Medium',
            'Web',
            'Closed',
            null,
            null
        );
        Test.stopTest();

        Case result = [
            SELECT Status, Resolution_Notes__c
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];
        System.assertEquals('Closed', result.Status);
        System.assertEquals(
            'Confirmed resolution with customer',
            result.Resolution_Notes__c
        );
    }

    @IsTest
    static void testUpdateCaseToClosedWithResolutionNotes() {
        Case existing = [
            SELECT Id FROM Case WHERE Subject = 'Technical issue' LIMIT 1
        ];
        Test.startTest();
        CaseManagementController.updateCase(
            existing.Id,
            'Technical issue resolved',
            'Fixed configuration',
            'Customer confirmed the fix',
            'Medium',
            'Closed',
            'Web'
        );
        Test.stopTest();

        Case result = [
            SELECT Status, Resolution_Notes__c
            FROM Case WHERE Id = :existing.Id LIMIT 1
        ];
        System.assertEquals('Closed', result.Status);
        System.assertEquals('Customer confirmed the fix', result.Resolution_Notes__c);
    }

    @IsTest
    static void testCannotCloseCaseWithoutResolutionNotes() {
        Case existing = [
            SELECT Id FROM Case WHERE Subject = 'Technical issue' LIMIT 1
        ];
        Boolean rejected = false;
        Test.startTest();
        try {
            CaseManagementController.updateCase(
                existing.Id,
                'Technical issue',
                'Attempting to close without notes',
                null,
                'Medium',
                'Closed',
                'Web'
            );
        } catch (Exception expectedException) {
            rejected = true;
        }
        Test.stopTest();
        System.assert(rejected, 'Closing without resolution notes must fail.');
    }

}
