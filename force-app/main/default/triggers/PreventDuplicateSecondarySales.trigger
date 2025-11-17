trigger PreventDuplicateSecondarySales on Secondary_Sales__c (before insert, before update) {
    Set<String> keysToCheck = new Set<String>();

    for (Secondary_Sales__c s : Trigger.new) {
        if (s.Month__c != null && s.Year__c != null && s.Customer__c != null) {
            String key = s.Month__c + '-' + s.Year__c + '-' + s.Customer__c;
            keysToCheck.add(key);
        }
    }

    List<Secondary_Sales__c> existingRecords = [
        SELECT Id, Month__c, Year__c, Customer__c
        FROM Secondary_Sales__c
        WHERE Month__c != null AND Year__c != null AND Customer__c != null
    ];

    for (Secondary_Sales__c newRecord : Trigger.new) {
        for (Secondary_Sales__c existing : existingRecords) {
            if (Trigger.isUpdate && newRecord.Id == existing.Id) {
                continue;
            }

            if (
                newRecord.Month__c == existing.Month__c &&
                newRecord.Year__c == existing.Year__c &&
                newRecord.Customer__c == existing.Customer__c
            ) {
                newRecord.addError('Duplicate record: A sales record already exists for this Customer, Month, and Year.');
            }
        }
    }
}