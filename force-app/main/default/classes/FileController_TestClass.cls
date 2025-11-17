@IsTest(SeeAllData=true)
public class FileController_TestClass {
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
        ld.Name= 'Test';
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        insert ld;
        
        String fileName = 'Test File';
        String base64Data = 'VGhpcyBpcyBhIHRlc3QgZmlsZSBkYXRhIHRvIGJlIHNhdmUgdG8gdGVzdCBhcHAgY29kZQ=='; // Sample base64 encoded data

        
        FileController.saveFile(ld.id,fileName,base64Data);
    }
}