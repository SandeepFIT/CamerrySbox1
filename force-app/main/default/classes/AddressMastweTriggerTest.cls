@isTest
public class AddressMastweTriggerTest 
{
 
    
    @isTest
    public static void testAddressMasterTrigger() {
        Account acc = new Account();
        acc.Name = 'TEST CLASS1';
        //acc.Lead__c=ld.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c='test__001';
        insert acc;
        Account acc2 = new Account();
        acc2.Name = 'TEST CLASS1';
        //acc.Lead__c=ld.id;
        acc2.Customer_Type__c='Distributor';
        acc2.Price_Group__c='Distributer';
        acc2.Customer_Preference__c='Whipping';
        acc2.Customer_Code__c='test__0021';
        insert acc2;
        
        Account acc3 = new Account();
        acc3.Name = 'TEST CLASS1';
        //acc.Lead__c=ld.id;
        acc3.Customer_Type__c='Distributor';
        acc3.Price_Group__c='Distributer';
        acc3.Customer_Preference__c='Freezer';
        acc3.Customer_Code__c='test__0031';
        insert acc3;
        
        
        
        Address_Master__c ad = new Address_Master__c();
        ad.Name= 'test__001';
        ad.Ice_Cream_Customer__c= acc.id;
        ad.State__c='Kerala';     
        ad.Name='test';
        insert ad;
        
        Address_Master__c ad1 = new Address_Master__c();
        ad1.Name= 'test__0021';
        ad1.Whipping_Cream_Customer__c= acc2.id;
        ad1.State__c='Kerala';     
        ad1.Name='test11';
        insert ad1;
          ad1.Whipping_Cream_Customer__c= null;
        update ad1;
        
        Address_Master__c ad2 = new Address_Master__c();
        ad2.Name= 'test__0031';
        ad2.Freezer_Customer__c= acc3.id;
        ad2.State__c='Kerala';     
        ad2.Name='test11';
        insert ad2;
    }

}