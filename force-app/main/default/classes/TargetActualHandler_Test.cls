@IsTest(SeeAllData=true)
public class TargetActualHandler_Test {
    @isTest
    public static void testmeth(){
        Profile existingProfile = [SELECT Id, Name FROM Profile WHERE Name = 'Regional Sales Manager' LIMIT 1];
        String manProId=[Select Id,Name from Profile where Name='Area Sales Officer'].Id;
        String ExeProId=[Select Id,Name from Profile where Name='Area Sales Manager'].Id;
        
        user us=new user();
        us.Lastname='samp test user';
        us.Alias='tuser';
        us.Email='sample@acssd.com';
        us.Username='sampletsasuser05@aasasssdf.com';
        us.CommunityNickname='testuusersa';
        us.TimeZoneSidKey = 'America/Los_Angeles';
        us.LocaleSidKey = 'en_US';
        us.EmailEncodingKey = 'UTF-8';
        us.ProfileId = existingProfile.id; 
        us.LanguageLocaleKey = 'en_US';
        us.Employee_Code__c='343';
        insert us;
        
        user us1=new user();
        us1.Lastname='t usedder';
        us1.Alias='tuseder';
        us1.Email='samplete786ssadr05@ascassd.com';
        us1.Username='sampletesas64dr05@ahsasssadf.com';
        us1.CommunityNickname='testwesa';
        us1.TimeZoneSidKey = 'America/Los_Angeles';
        us1.LocaleSidKey = 'en_US';
        us1.EmailEncodingKey = 'UTF-8';
        us1.ProfileId = manProId; 
        us1.Employee_Code__c='3432';
        us1.ManagerId=us.id;
        us1.LanguageLocaleKey = 'en_US';
        insert us1;
        
        user us2=new user();
        us2.Lastname='t usedsder';
        us2.Alias='tusedser';
        us2.Email='sampdw864dr05@dfessd.com';
        us2.Username='sampletcscs5@adwwdf.com';
        us2.CommunityNickname='tessatwesa';
        us2.TimeZoneSidKey = 'America/Los_Angeles';
        us2.LocaleSidKey = 'en_US';
        us2.EmailEncodingKey = 'UTF-8';
        us2.ProfileId = ExeProId; 
        us2.Employee_Code__c='3sa432';
        us2.ManagerId=us.id;
        us2.LanguageLocaleKey = 'en_US';
        insert us2;
        
        date dt=system.today();     
        period__c pe= new period__c();
        pe.section__c='Monthly';
        pe.Start_Date__c=Date.newInstance(2024,08, 1);  
        pe.end_Date__c=Date.newInstance(2024,08, 31);  
        insert pe;
        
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
        tr.Executive__c=us2.id;
        tr.Period__c=pe.id;
        insert tr;
        
      
        Target_Item__c item12 = new Target_Item__c();
        item12.Target__c=tr.id;
        item12.Target_Logic__c = tag.id;
        item12.Target_Value__c = 1000;
        item12.ownerid=us2.id;
        insert  item12;    
        
        
        
        list<Target_Item__c >tList= new list<Target_Item__c>();     
        Target_Item__c item1 = new Target_Item__c();
        item1.Target__c=tr.id;
        item1.Parent__c=item12.id;
        item1.Target_Logic__c = tag.id;
        item1.Target_Value__c = 1000;
        item1.ownerid=us1.id;
        insert  item1;            
        
        
        
        Product__c prd=new Product__c();
        prd.Name='sample Product';
        prd.Product_Code__c='test1';
        //prd.ProductCode__c='test1';
        prd.Tax_Class__c = '18';
        prd.CGST_Code__c = '18';
        prd.SGST_Code__c='18';
        prd.Product_Category1__c=pdc.id;
        prd.IGST_Code__c='18';
        insert prd;
   
        
        invoice_item__c ss=new invoice_item__c();
        ss.Quantity__c=1000;
        ss.ownerid=us2.id;
        insert ss;
        TargetActualHandler.calculate();
        
        // Schedule the job to run 1 minute in the future
        String cronExp = '0 0 12 1 1 ? 2099'; // 12 PM on Jan 1, 2099 (just a dummy future date)
        String jobId = System.schedule('Test TargetActualScheduler', cronExp, new TargetActualScheduler());
        
        
    }
}