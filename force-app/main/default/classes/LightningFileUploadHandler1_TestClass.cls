@IsTest(SeeAllData=true)
public class LightningFileUploadHandler1_TestClass {
    static testMethod void testClass(){
        
        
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
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        Lead__c ld = new Lead__c();
        ld.OwnerId = testUser.Id;
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        insert ld;
        
        Lead__c ld1 = new Lead__c();
        ld1.OwnerId = testUser.Id;
        ld1.Price_Group__c='Distributer';
        insert ld1;
        
        Blob testImage = Blob.valueOf('Test Image');
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Image';
        cv.PathOnClient = 'testimage.png';
        cv.VersionData = testImage;
        cv.FirstPublishLocationId = ld.Id;
        insert cv;
        LightningFileUploadHandler1.getFiles(ld.Id,'Test Image','Test Image');
        LightningFileUploadHandler1.getFiles(ld1.Id,'Test Image1','Test Image1');
        LightningFileUploadHandler1.deleteFile(ld.Id);
    }
}