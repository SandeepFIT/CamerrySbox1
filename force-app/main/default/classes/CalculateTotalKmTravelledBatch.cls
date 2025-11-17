global class CalculateTotalKmTravelledBatch implements Database.Batchable<SObject>,Schedulable,Database.Stateful, Database.AllowsCallouts {
     global Database.QueryLocator start(Database.BatchableContext BC) {        
        return Database.getQueryLocator([
            SELECT Id, OwnerId FROM Daily_Log__c WHERE CreatedDate = TODAY AND Clock_In_Location__Latitude__s != null AND Clock_In_Location__Latitude__s != 0 AND Day_ended_time__c = null]);
            //SELECT Id, OwnerId, Day_ended_time__c FROM Daily_Log__c WHERE CreatedDate = TODAY and Day_ended_time__c = null]);
    }

    global void execute(Database.BatchableContext BC, List<Daily_Log__c> scope){
        CalculateTotalKmTravelled.StartMethod1(scope[0].Id);
        
        /*List<Daily_Log__c> logsToUpdate = new List<Daily_Log__c>();
        Datetime now = Datetime.now();
        
        for (Daily_Log__c log : scope) {
            log.Day_ended_time__c = now;
            log.Is_System_Ended__c = true;
            logsToUpdate.add(log);
        }
        
        try {
            update logsToUpdate;
        } catch (DmlException e) {
            System.debug('Error updating Daily_Log__c records: ' + e.getMessage());
        }*/

    }

    global void finish(Database.BatchableContext BC){
    }
    
    //Calling Batch for Scheduled Class
    global void execute(SchedulableContext context){
        CalculateTotalKmTravelledBatch batchJob = new CalculateTotalKmTravelledBatch();
        Database.executeBatch(batchJob,1);
        //Database.executeBatch(batchJob,100);
    }
}