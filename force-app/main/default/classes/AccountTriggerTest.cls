@isTest
public class AccountTriggerTest 
{
    @isTest
    public static void TestAccountTrigger()
    {
        
        
        Profile profile = [SELECT Id FROM Profile WHERE Name='Area Sales Manager'];
        User testUser = new User(
            FirstName = 'Test123',
            LastName = 'User',
            Email = 'testuser@fingertip23.com',
            Username = 'testuse2r@fingertip23.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        Route__c Ru = new Route__c();
        Ru.Name='Test';
        Ru.Sales_Manager__c=testUser.id;
        insert Ru;
        Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;
        
               
        Account acc122 = new Account();
        acc122.Name = 'TEST CLASS22';
        acc122.Customer_Type__c='Distributor';
        acc122.Price_Group__c='Distributer';
        acc122.Customer_Group__c=gp.id;
        acc122.Customer_Preference__c='Ice Cream';
        acc122.Customer_Code__c='9908022';
        insert acc122;
        acc122.OwnerId = testUser.Id;
        Update acc122;
        
        Lead__c ld = new Lead__c();
        ld.Name= 'Test';
        ld.Lead_Type__c='Distributor';
        ld.Lead_Preference__c='Ice Cream';
        ld.Distributor__c=acc122.id;
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        ld.Route__c=Ru.id;
        insert ld;
        
        Lead__c ld11 = new Lead__c();
        ld11.Name= 'sasas';
        ld11.Lead_Type__c='Modern Trade';
        ld11.Lead_Preference__c='Ice Cream';
        ld11.Price_Group__c='Distributer';
        ld11.Approval_Status__c='Admin Approved';
        ld11.Route__c=Ru.id;
        insert ld11;
        
        Freezer__c fz = new Freezer__c();
        fz.Name='Test';
        fz.Lead__c=ld.id;
        insert fz;
        
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS';
        acc.Lead__c=ld.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c=gp.id;
        insert acc;
        acc.OwnerId = testUser.Id;
        acc.Modern_Trade_Sharing__c='Yes';
        //   Update acc;
     
        
        Account acc1 = new Account();
        acc1.Name = 'adde';
        acc1.Lead__c=ld11.id;
        acc1.Customer_Type__c='Modern Trade';
        acc1.Price_Group__c='Distributer';
        acc1.Customer_Group__c=gp.id;
        acc1.Customer_Preference__c='Ice Cream';
        acc1.Customer_Code__c='fff';
        insert acc1; 
        acc1.OwnerId = testUser.Id;
        acc1.Modern_Trade_Sharing__c='Yes';
        Update acc;
        Account acc12 = new Account();
        acc12.Name = 'adde';
        acc12.Distributor__c=acc.id;
        acc12.Route__c=Ru.id;
        acc12.Customer_Type__c='Dealer';
        acc12.Price_Group__c='Distributer';
        acc12.Customer_Group__c=gp.id;
        acc12.Customer_Preference__c='Ice Cream';
        acc12.Customer_Code__c='fff';
        insert acc12; 
        
        
        
    }
    
}