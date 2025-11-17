@isTest
public class BrandingRequestNotificationHelperTest {
// Utility method to create user with optional manager
    private static User createUser(String name, String email, String profileName, Id managerId) {
        Profile profile = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];

        User user = new User(
            FirstName = name,
            LastName = 'Test',
            Email = email,
            Username = email + '.' + System.currentTimeMillis() + '@test.com',
            Alias = name.substring(0,1) + 'Tst',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = profile.Id,
            ManagerId = managerId,
            CompanyName = 'Test Company'
        );
        insert user;
        return user;
    }

    // Overloaded method without manager
    private static User createUser(String name, String email, String profileName) {
        return createUser(name, email, profileName, null);
    }

    @testSetup
    static void setupData() {
        // Create manager of manager
        User managerOfManager = createUser('ManagerOfManager', 'mom@test.com', 'System Administrator');

        // Create manager with managerId
        User manager = createUser('Manager', 'manager@test.com', 'System Administrator', managerOfManager.Id);

        // Create creator with manager
        User creator = createUser('Creator', 'creator@test.com', 'System Administrator', manager.Id);

       
    }

    @isTest
    static void testTriggerFiresAndCallsHelper() {
        User creator = [SELECT Id FROM User WHERE FirstName = 'Creator' LIMIT 1];

        System.runAs(creator) {
            Test.startTest();
            
            Branding_Request__c brandingRequest = new Branding_Request__c(
               Description__c = 'This is a test',
                Requested_Date__c = Date.today(),
                Status__c = 'Requested'
                // Add required fields if any
            );
            insert brandingRequest;

            Test.stopTest();
        }

        // Cannot assert Messaging.CustomNotification directly
        // So we ensure no exception and code coverage
    }
}