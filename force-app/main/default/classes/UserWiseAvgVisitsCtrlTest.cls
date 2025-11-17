@isTest
public class UserWiseAvgVisitsCtrlTest {
    @isTest
    static void testGetUserData() {
        // Create test data
        
        // Create test users
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User testUser1 = new User(
            FirstName = 'Test',
            LastName = 'User1',
            Alias = 'testu1',
            Email = 'testuser1@example.com',
            Username = 'testus2211er1@example.com',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser1;

        User testUser2 = new User(
            FirstName = 'Test',
            LastName = 'User2',
            Alias = 'testu2',
            Email = 'testuser2@example.com',
            Username = 'testuser22211@example.com',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser2;

        // Create Daily Log records
        Daily_Log__c dailyLog1 = new Daily_Log__c(OwnerId = testUser1.Id);
        Daily_Log__c dailyLog2 = new Daily_Log__c(OwnerId = testUser2.Id);
        insert new List<Daily_Log__c>{ dailyLog1, dailyLog2 };

        // Create Visit records
        Visit__c visit1 = new Visit__c(OwnerId = testUser1.Id, Actual_Start_Time__c = DateTime.now().addHours(-2));
 
        insert new List<Visit__c>{ visit1 };

        // Set up the test method
        Test.startTest();
        List<UserWiseAvgVisitsCtrl.VisitWrapper> results = UserWiseAvgVisitsCtrl.getUserData('THIS_MONTH');
        Test.stopTest();

      
    }
}