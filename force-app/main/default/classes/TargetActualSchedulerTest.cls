@IsTest(SeeAllData=true)
public class TargetActualSchedulerTest {

    @isTest
    static void testSchedulerExecution() {
        // Schedule the job to run 1 minute in the future
        String cronExp = '0 0 12 1 1 ? 2099'; // 12 PM on Jan 1, 2099 (just a dummy future date)
        String jobId = System.schedule('Test TargetActualScheduler', cronExp, new TargetActualScheduler());
    }
}