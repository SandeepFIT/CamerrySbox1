@isTest
public class userGuide_TestClass {
    
    static  testMethod void setupTestData() {
        
        Profile platformProfile = [SELECT Id FROM Profile WHERE Name = 'Admin' LIMIT 1];
        User testUser1 = new User(
            FirstName = 'Test',
            LastName = 'User1',
            Email = 'testuser1@example.com',
            Username = 'testuser1@example.com' + System.currentTimeMillis(),
            Alias = 'test1',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = platformProfile.Id,
            IsActive = true
        );
        insert testUser1;
        
        userGuide.isAdminUser();
        userGuide.resetPasswords(new List<user> {testUser1});
        userGuide.isActivateDeactivate(new List<user> {testUser1});
    }
}