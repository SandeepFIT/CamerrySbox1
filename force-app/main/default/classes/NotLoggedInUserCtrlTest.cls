@isTest
public class NotLoggedInUserCtrlTest {
    
    @isTest
    static void setupTestData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Regional Sales Manager' LIMIT 1];
        
        User u1 = new User(
            LastName = 'User1',
            Email = 'user1@example.com',
            Username = 'user1@example.com' + System.currentTimeMillis(),
            Alias = 'u1',
            TimeZoneSidKey = 'America/New_York',
            IsActive=true,
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = p.Id,
            LanguageLocaleKey = 'en_US'
        );
        insert u1;
        
        User u2 = new User(
            LastName = 'User2',
            Email = 'user2@example.com',
            Username = 'user2@example.com' + System.currentTimeMillis(),
            Alias = 'u2',
            IsActive=true,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = p.Id,
            LanguageLocaleKey = 'en_US'
        );
        insert u2;
        
        // Simulate Leave records for u1
        Leave__c leave = new Leave__c(
            OwnerId = u1.Id,
            From_Date__c = Date.today().addDays(-1),
            To_Date__c = Date.today().addDays(1)
        );
        insert leave;
        
        // Simulate Daily Log record for u2
        Daily_Log__c dailyLog = new Daily_Log__c(
            OwnerId = u1.id
      
        );
        insert dailyLog;
        
        
        
        visit__c vs = new visit__c();
        vs.Daily_Log__c=dailyLog.id;
        vs.Actual_Start_Time__c = DateTime.now();
        vs.OwnerId=u1.id;
        insert vs;
        
        // Ensure user in Role hierarchy
        System.runAs(u1) {
          
            Test.startTest();
            NotLoggedInUserCtrl.data result = NotLoggedInUserCtrl.getUserData(null);
            Test.stopTest();
        }
        
       
        
      
    }
    

}