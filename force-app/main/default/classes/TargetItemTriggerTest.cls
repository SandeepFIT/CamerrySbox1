@IsTest(SeeAllData=true)
public class TargetItemTriggerTest {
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
        
        
        Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS';
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c=gp.id;
        insert acc;
        
        date dt=system.today();     
        period__c pe= new period__c();
        pe.section__c='Monthly';
        pe.Start_Date__c=Date.newInstance(2024,07, 1);  
        pe.end_Date__c=Date.newInstance(2024,07, 31);  
        insert pe;
        
        string targetloic =[select id,OwnerId from Target_Logic__c where Name=: label.TargetLogicName].id;  
        
        Product_Category__c pdc=new Product_Category__c();
        pdc.Name='TMT001';
        pdc.Product_Category_Name__c='TMT001';
        insert pdc;        
        
        Target_Logic__c tag=new Target_Logic__c();  
        tag.Name='tag1';
        tag.Target_Type__c='Category Sales Quantity';
        tag.Object__c='Invoice_item__c';
        tag.Field__c='Quantity__c';
        tag.Formula__c='SUM';
        tag.Product_Category__c=pdc.id;
        tag.isActive__c=true;
        insert tag;    
        
        
        Target__c tr= new Target__c();
        tr.Executive__c=testUser.id;
        tr.Period__c=pe.id;
        insert tr;
        
        
        Target_Item__c item1 = new Target_Item__c();
        item1.Target__c=tr.id;
        item1.Account__c=acc.id;
        item1.Period_Id__c=pe.id;
        item1.Target_Logic__c = targetloic;
        item1.Target_Value__c = 1000;
        
        item1.OwnerId = testUser.id;
        insert  item1;
        
        
        Target_Item__c item2 = new Target_Item__c();
        item2.Target__c=tr.id;
        item2.Target_Logic__c = tag.id;
        item2.Target_Value__c = 1000;
        item2.OwnerId = testUser.id;
        insert  item2;        
        
        list<Target_Item__c >tList= new list<Target_Item__c>();   
        
        tList = [select Target__c,Target_Logic__c,Target_Value__c,Executive_Id__c from Target_Item__c];
        string selctdperiod=pe.id;  
        
        item1.Actual_Value__c=10000;
        update item1;
        
        
        DistributorTargetVSActualCtl.getData();
        DistributorTargetVSActualCtl.getTargetActuals(pe.id);
        // DistributorTargetVSActualCtl.SaveTarget();
        
        
    }
}