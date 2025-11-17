@istest
public class CalculateTotalKmTravelledBatchTest {
    public static testmethod void method1(){
        Daily_Log__c dailyLog = new Daily_Log__c();
        dailyLog.Clock_In_Location__Latitude__s = 11.2344;
        dailyLog.Clock_In_Location__Longitude__s = 77.2552;
        insert dailyLog;
        
        Test.startTest();
        // Start the batch
        CalculateTotalKmTravelledBatch batchJob = new CalculateTotalKmTravelledBatch();
        Database.executeBatch(batchJob);

        CalculateTotalKmTravelledBatch batchClassInstance = new CalculateTotalKmTravelledBatch();
        batchClassInstance.execute(null);
        
        Test.stopTest();
    }
}