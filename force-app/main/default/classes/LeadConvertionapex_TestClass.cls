@IsTest(SeeAllData=true)
public class LeadConvertionapex_TestClass {

  static testMethod void testClass(){

        Profile profile = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@fingertip.com',
            Username = 'testuser' + System.currentTimeMillis() + '@fingertip.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;

        Customer_Group__c gp = new Customer_Group__c(Name='TestGroup');
        insert gp;

        Account distributor = new Account(
            Name = 'DistributorAcc',
            Customer_Preference__c = 'Ice Cream',
            Price_Group__c='Dealer',
            Customer_Type__c='Distributor',
            Customer_Group__c=gp.id,
            Customer_Code__c = '1112345678910',
            OwnerId = testUser.Id
        );
        insert distributor;

        // Create Lead
        Lead__c ld = new Lead__c(
            Name= 'Test Lead',
            Lead_Type__c='Dealer',
            Distributor__c=distributor.id,
            Lead_Preference__c='Ice Cream',
            Price_Group__c='Dealer',
            Approval_Status__c='Admin Approved'
        );
        insert ld;

        // Create Freezer linked to Lead
        Freezer_Master__c freezer = new Freezer_Master__c(
          
            Status__c = 'Available',
            Assigned_To_Lead__c = ld.Id
        );
        insert freezer;

        // Create Freezer Assignment History
        Freezer_Assignment_History__c hist = new Freezer_Assignment_History__c(
            Lead__c = ld.Id,
            Freezer_Master__c = freezer.Id
        );
        insert hist;

        // Attach file to Lead (ContentDocumentLink automatically created after ContentVersion insert)
        Blob testImage = Blob.valueOf('Test Image');
        ContentVersion cv = new ContentVersion(
            Title = 'Test Image',
            PathOnClient = 'testimage.png',
            VersionData = testImage,
            FirstPublishLocationId = ld.Id
        );
        insert cv;

        // Now create AccountData for ConvertLead
        Account acc1 = new Account(
            Name = 'Converted Acc',
            Customer_Preference__c = 'Ice Cream',
            Price_Group__c='Dealer',
            Distributor__c=distributor.id,
            Customer_Type__c='Dealer',
            Customer_Code__c = '1234567910',
            Customer_Group__c=gp.id,
            OwnerId = testUser.Id,
            Lead__c=ld.Id
        );

        Test.startTest();
        // Call methods
        LeadConvertionapex.getLeadDetails(ld.Id);
        String resultId = LeadConvertionapex.ConvertLead(acc1);
       
        System.assertNotEquals(null, resultId, 'Account should be created and returned');
        Test.stopTest();
    }
}