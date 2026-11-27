
List<Case> casesToUpdate = new List<Case>();

// Retrieve all open Cases
List<Case> caseRecords = [
    SELECT Id,
           Priority,
           CreatedDate,
           IsClosed,
           SLA_Status__c,
           SLA_Target__c
    FROM Case
    WHERE IsClosed = false
];

Datetime currentDateTime = System.now();

Integer skippedCount = 0;

for (Case caseRecord : caseRecords) {

    Boolean needsUpdate = false;

    // 1. Calculate SLA Target only when missing
    if (caseRecord.SLA_Target__c == null) {

        if (caseRecord.Priority == 'High') {
            caseRecord.SLA_Target__c =
                caseRecord.CreatedDate.addHours(4);
        }
        else if (caseRecord.Priority == 'Medium') {
            caseRecord.SLA_Target__c =
                caseRecord.CreatedDate.addHours(24);
        }
        else if (caseRecord.Priority == 'Low') {
            caseRecord.SLA_Target__c =
                caseRecord.CreatedDate.addHours(72);
        }

        if (caseRecord.SLA_Target__c != null) {
            needsUpdate = true;
        }
    }

    // 2. Calculate SLA Status using SLA Target
    if (caseRecord.SLA_Target__c != null) {

        String expectedStatus =
            caseRecord.SLA_Target__c < currentDateTime
            ? 'Breached'
            : 'Within SLA';

        if (caseRecord.SLA_Status__c != expectedStatus) {
            caseRecord.SLA_Status__c = expectedStatus;
            needsUpdate = true;
        }
    }

    // 3. Add only modified Cases
    if (needsUpdate) {
        casesToUpdate.add(caseRecord);
    } else {
        skippedCount++;
    }
}

// 4. Update records with partial success
if (!casesToUpdate.isEmpty()) {

    Database.SaveResult[] results =
        Database.update(
            casesToUpdate,
            false,
            AccessLevel.USER_MODE
        );

    Integer successCount = 0;
    Integer failureCount = 0;

    for (Integer i = 0; i < results.size(); i++) {

        if (results[i].isSuccess()) {

            successCount++;

            System.debug(
                'SUCCESS | Case ID: ' +
                casesToUpdate[i].Id
            );

        } else {

            failureCount++;

            for (Database.Error err : results[i].getErrors()) {

                System.debug(
                    'FAILED | Case ID: ' +
                    casesToUpdate[i].Id +
                    ' | Error: ' +
                    err.getMessage()
                );
            }
        }
    }

    System.debug('===== SLA BACKFILL SUMMARY =====');
    System.debug('Total Cases retrieved: ' + caseRecords.size());
    System.debug('Cases updated successfully: ' + successCount);
    System.debug('Cases failed: ' + failureCount);
    System.debug('Cases skipped: ' + skippedCount);

} else {

    System.debug('No Cases require SLA backfill.');
}
