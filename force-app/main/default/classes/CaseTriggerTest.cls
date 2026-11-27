
@IsTest
private class CaseTriggerTest {

    @IsTest
    static void testHighPriorityCaseCreation() {

        Case testCase = new Case(
            Subject = 'Test High Priority Case',
            Status = 'New',
            Priority = 'High',
            Origin = 'Web'
        );

        insert testCase;

        Case result = [
            SELECT Status, Priority
            FROM Case
            WHERE Id = :testCase.Id
        ];

        System.assertEquals('Working', result.Status);
        System.assertEquals('High', result.Priority);
    }

    @IsTest
    static void testPriorityChangeToHigh() {

        Case testCase = new Case(
            Subject = 'Test Priority Change',
            Status = 'New',
            Priority = 'Medium',
            Origin = 'Web'
        );

        insert testCase;

        testCase.Priority = 'High';
        update testCase;

        Case result = [
            SELECT Status, Priority
            FROM Case
            WHERE Id = :testCase.Id
        ];

        System.assertEquals('Working', result.Status);
    }

    
@IsTest
static void testCaseClosure() {

    Case testCase = new Case(
        Subject = 'Test Case Closure',
        Status = 'New',
        Priority = 'Medium',
        Origin = 'Web'
    );

    insert testCase;

    // First update: Save Resolution Notes
    Case notesUpdate = new Case(
        Id = testCase.Id,
        Resolution_Notes__c = 'Resolved successfully'
    );

    update notesUpdate;

    // Verify Resolution Notes were saved
    Case savedCase = [
        SELECT Id, Resolution_Notes__c, Status
        FROM Case
        WHERE Id = :testCase.Id
    ];

    System.assertEquals(
        'Resolved successfully',
        savedCase.Resolution_Notes__c,
        'Resolution Notes should be saved before closure'
    );

    // Second update: Close the Case
    savedCase.Status = 'Closed';
    update savedCase;

    Case result = [
        SELECT Status, Description, Resolution_Notes__c
        FROM Case
        WHERE Id = :testCase.Id
    ];

    System.assertEquals('Closed', result.Status);

    System.assertEquals(
        'Resolved successfully',
        result.Resolution_Notes__c
    );

    System.assertEquals(
        'Case Closed Successfully',
        result.Description
    );
}

    
}
