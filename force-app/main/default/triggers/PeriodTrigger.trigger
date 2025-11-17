trigger PeriodTrigger on Period__c (before insert,Before Update) {
    // Create a map to store existing Period__c records' start and end dates as a concatenated string
    Map<String, String> periodMap = new Map<String, String>();
    List<Period__c> prList = [SELECT Id, Name, Start_Date__c, End_Date__c FROM Period__c];
    
    for (Period__c per : prList) {
        String periodVal = per.Start_Date__c.format() + per.End_Date__c.format();
        periodMap.put(periodVal, per.Name);
    }

    for (Period__c pr : trigger.new) {
        //system.debug('StartDay: ' + pr.Start_Date__c.day());
        if(trigger.isInsert)
        {
            // Validate Start_Date__c is the first of the month
            if (pr.Start_Date__c.day() != 1) {
                pr.Start_Date__c.addError('Please select the Start Date as the 1st of the month.');
            }
            else {
                // Set End_Date__c to the last day of the month of Start_Date__c
                Date endDate = pr.Start_Date__c.toStartOfMonth().addMonths(1).addDays(-1);
                if (pr.End_Date__c != endDate) {
                    pr.End_Date__c.addError('End Date must be the last day of the month.');
                } else {
                    // Create a key for the current record
                    String periodVal = pr.Start_Date__c.format() + pr.End_Date__c.format();
                    if (periodMap.containsKey(periodVal)) {
                        pr.addError('A record with the same Start and End dates already exists.');
                    }
                }
            }
            
        }
        if(trigger.isUpdate && (trigger.oldmap.get(pr.id).Start_Date__c !=pr.Start_Date__c ||  trigger.oldmap.get(pr.id).End_Date__c !=pr.End_Date__c))
        {
            // Validate Start_Date__c is the first of the month
            if (pr.Start_Date__c.day() != 1) {
                pr.Start_Date__c.addError('Please select the Start Date as the 1st of the month.');
            }
            else {
                // Set End_Date__c to the last day of the month of Start_Date__c
                Date endDate = pr.Start_Date__c.toStartOfMonth().addMonths(1).addDays(-1);
                if (pr.End_Date__c != endDate) {
                    pr.End_Date__c.addError('End Date must be the last day of the month.');
                } else {
                    // Create a key for the current record
                    String periodVal = pr.Start_Date__c.format() + pr.End_Date__c.format();
                    if (periodMap.containsKey(periodVal)) {
                        pr.addError('A record with the same Start and End dates already exists.');
                    }
                }
            }
            
        }
    }
}