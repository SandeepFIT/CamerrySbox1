global class OutstandingQueueableScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        List<Outstanding_Item__c> oldRecords = [SELECT Id FROM Outstanding_Item__c];
        if (!oldRecords.isEmpty()) {
            delete oldRecords;
        }
        
        map<id,account>accMap=new map<id,account>([select id from account]);
        List<id> accIds = new List<id>(accMap.keyset());
        System.enqueueJob(new OutstandingQueueable(accIds));
    }
}