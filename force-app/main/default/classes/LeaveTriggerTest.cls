@isTest
public class LeaveTriggerTest {
    @isTest
    public static void TestMech()
    {
        
        Profile profile2 = [SELECT Id FROM Profile WHERE Name='Regional Sales Manager'];
        
        Profile profile = [SELECT Id FROM Profile WHERE Name='Area Sales Manager'];
        
        User testUser2 = new User(
            FirstName = 'Test',
            LastName = 'User', 
            Email = 'testuser@1111Camerry.com',
            Username = 'testusss11er11@11Camerry.com',
            ProfileId = profile2.Id,
            Department__c='Whipping Cream',
            //UserRoleId = adminRole.Id,
            Alias = 'tuserB',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser2;
        
        // Create the test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User', 
            Email = 'testuser@11Camerry.com',
            Username = 'testus11er11@11Camerry.com',
            ProfileId = profile.Id,
         
            //UserRoleId = adminRole.Id,
            Alias = 'tuserB',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        Leave__c lc = new Leave__c();
        lc.From_Date__c=system.today();
        lc.To_Date__c=system.today();
        lc.Leave_Type__c='Earned Leave';
        lc.Approval_Status__c ='Leave Approved';
        lc.OwnerId=testUser2.id;
        lc.User__c=testUser2.id;
        lc.Approver__c=testUser2.id;
        insert lc;
        try {
            Leave__c lc4 = new Leave__c();
            lc4.From_Date__c=system.today()+2;
            lc4.To_Date__c=system.today();
            lc4.Leave_Type__c='Earned Leave';
            lc4.OwnerId=testUser.id;
            lc4.Approver__c=testUser.id;
            
            insert lc4;
        } catch (Exception e) {
          
        }
        
      
        lc.To_Date__c=system.today()+1;
        update lc;
        
        Leave__c lc2 = new Leave__c();
        lc2.From_Date__c=system.today()+4;
        lc2.To_Date__c=system.today()+5;
        lc2.Leave_Type__c='Earned Leave';
        lc2.User__c=testUser2.id;
        lc2.Approval_Status__c ='Leave Approved';
        insert lc2;
        

        
        
      /*  
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(lc.Id);
        req.setNextApproverIds(new Id[] { testUser.id });
        Approval.ProcessResult submitResult = Approval.process(req);
        
        
        
        (String result;
        try {
            System.runAs(testUser) {
                LeaveCancellatoncmpCtrl.cancelLeave(lc.id,'Test');
                LeaveCancellatoncmpCtrl.cancelLeave(lc2.id,'Test');
                LeaveCancellatoncmpCtrl.LeaveChecking(lc2.id);
            }
            
        } catch (Exception e) {
            result = 'Error: ' + e.getMessage();
        }*/
    }

}