trigger CaseTrigger on Case (before insert, before update) {
    for (Case caseRecord : Trigger.new) {

        // Set Status to Working for new High-priority Cases
        if (Trigger.isInsert &&
            caseRecord.Priority == 'High' &&
            caseRecord.Status != 'Closed') {

            caseRecord.Status = 'Working';
        }

        if (Trigger.isUpdate) {
            Case oldCase = Trigger.oldMap.get(caseRecord.Id);

            // Set Status to Working when Priority changes to High
            if (caseRecord.Priority == 'High' &&
                oldCase.Priority != caseRecord.Priority &&
                caseRecord.Status != 'Closed') {

                caseRecord.Status = 'Working';
            }

            // Update Description when Case moves from New to Closed
            if (oldCase.Status == 'New' &&
                caseRecord.Status == 'Closed') {

                caseRecord.Description = 'Case Closed Successfully';
            }
        }
    }
}