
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
            CaseManagementController.createCase(
                'New API Case',
                'Created through Apex controller',
                'Medium',
                'Web',
                'New',
                testAccount.Id,
                null
            );

        Test.stopTest();

        Case createdCase = [
            SELECT Id, Subject, Description, Priority,
                   Origin, Status, AccountId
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
    }

    @IsTest
    static void testCreateCaseDefaultValues() {

        Test.startTest();

        Id createdCaseId =
            CaseManagementController.createCase(
                'Default Value Case',
                'Testing default values',
                null,
                'Web',
                null,
                null,
                null
            );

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

            CaseManagementController.createCase(
                '',
                'Test Description',
                'Medium',
                'Web',
                'New',
                null,
                null
            );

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

            CaseManagementController.createCase(
                'Test Case',
                'Test Description',
                'Medium',
                '',
                'New',
                null,
                null
            );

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

        CaseManagementController.updateCase(
            testCase.Id,
            'Updated Billing Inquiry',
            'Updated case description',
            'Medium',
            'Working',
            'Web'
        );

        Test.stopTest();

        Case updatedCase = [
            SELECT Subject, Description, Priority,
                   Status, Origin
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
    }

    @IsTest
    static void testUpdateCaseRequiresId() {

        Test.startTest();

        try {

            CaseManagementController.updateCase(
                null,
                'Updated Subject',
                'Description',
                'Medium',
                'Working',
                'Web'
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
    static void testUpdateCaseRequiresSubject() {

        Case testCase = [
            SELECT Id
            FROM Case
            WHERE Subject = 'Billing inquiry'
            LIMIT 1
        ];

        Test.startTest();

        try {

            CaseManagementController.updateCase(
                testCase.Id,
                '',
                'Description',
                'Medium',
                'Working',
                'Web'
            );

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

            CaseManagementController.updateCase(
                testCase.Id,
                'Updated Subject',
                'Description',
                '',
                'Working',
                'Web'
            );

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
}
