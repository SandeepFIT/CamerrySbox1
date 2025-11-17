@isTest
public class ExpenseTriggerTest 
{
    @isTest
    public static void testClass(){
        
           
        Profile profile1 = [SELECT Id FROM Profile WHERE Name='Regional Sales Manager'];
        User testUser2 = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuserdp@fingertip.com',
            Username = 'testuserdp@fingertip.com',
            ProfileId = profile1.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser2;
         
        Profile profile = [SELECT Id FROM Profile WHERE Name='Area Sales Manager'];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@fingertip.com',
            Username = 'testuse2r@fingertip.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US', 
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            	ManagerId=testUser2.id
        );
        insert testUser;
        
     
        Test.startTest();  
        set<id> ids = new set<id>();
        expense__c exp = new expense__c();
        exp.OwnerId=testUser.id;
        insert exp;
        ids.add(exp.id);
        expense__c exp2 = new expense__c();
        exp2.OwnerId=testUser2.id;
        insert exp2;
        ids.add(exp2.id);
        list<expense__c> ex = [select id,Marketing_Manager_formula__c,RSM_Formula__c from expense__c where id in : ids];
     
        Test.stopTest();
      
    }
}