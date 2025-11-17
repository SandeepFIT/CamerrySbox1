trigger DailyLog_Trigger on Daily_Log__c (after update) {
    if(label.DailyLog_Trigger_Isactive == 'true'){
        if (Trigger.isUpdate && Trigger.isafter) {
            for (Daily_Log__c dl : Trigger.new) {
                //For system Calculated distance Calculation
                /*if(!CalculateTotalKmTravelled.is_classCalled && dl.Day_ended_time__c != trigger.oldmap.get(dl.Id).Day_ended_time__c && dl.Day_ended_time__c !=null ){
                    //CalculateTotalKmTravelled.StartMethod(dl.Id);
                }*/
            }
        }
    }
}