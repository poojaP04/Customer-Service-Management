
@IsTest
private class CaseManagementControllerTest {

    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'Test Support Account');
        insert testAccount;

        List<Case> casesToInsert = new List<Case>{
            new Case(
                Subject = 'Billing inquiry',
                Status = 'New',
                Origin = 'Phone',
                Priority = 'High',
                AccountId = testAccount.Id
            ),
            new Case(
                Subject = 'Technical issue',
                Status = 'Working',
                Origin = 'Web',
                Priority = 'Medium',
                AccountId = testAccount.Id
            )
        };

        insert casesToInsert;
    }

    @IsTest
    static void testGetCasesWithoutFilters() {
        Test.startTest();
        List<Case> results =
            CaseManagementController.getCases('', 'All', 'All');
        Test.stopTest();

        System.assertEquals(2, results.size());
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
    static void testStatusAndPriorityFilters() {
        Test.startTest();
        List<Case> results =
            CaseManagementController.getCases(
                '', 'New', 'High'
            );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('New', results[0].Status);
        System.assertEquals('High', results[0].Priority);
    }

    @IsTest
    static void testUpdateCaseStatus() {
        Case testCase = [
            SELECT Id, Status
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
            CaseManagementController.updateCaseStatus(null, 'Working');
            System.assert(false, 'Expected an exception for a missing Case ID.');
        } catch (AuraHandledException expectedException) {
            System.assertNotEquals(null, expectedException);
        }

        Test.stopTest();
    }
}
