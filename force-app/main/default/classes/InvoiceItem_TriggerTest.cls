@IsTest(SeeAllData=true)
public class InvoiceItem_TriggerTest {
    @isTest
    public static void Testmech()
    {
        
        
  
        
        invoice__c inv=new invoice__c();
        inv.Invoice_No__c='1';
        insert inv;
        inv.Invoice_No__c='2';
        update inv;
        Invoice_item__c ini= new Invoice_item__c();
        ini.customer_code__c='1382';
        insert ini;
        ini.Item_Code__c = 'CM 4LTR AM1';
        
        update ini;
  
    }
    
}