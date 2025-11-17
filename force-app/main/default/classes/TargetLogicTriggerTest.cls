@IsTest(SeeAllData=true)
public class TargetLogicTriggerTest {
    static testMethod void testClass(){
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
        
        
        
        Target_Logic__c tag1=new Target_Logic__c();  
        tag1.Name='tag1';
        tag1.Target_Type__c='Category Sales Quantity';
        tag1.Object__c='Invoice_item__c';
        tag1.Field__c='Quantity__c';
        tag1.Formula__c='SUM';
        tag1.Product_Category__c=pdc.id;
        tag1.isActive__c=true;
        insert tag1; 
        
        
        
        Target_Logic__c tag12=new Target_Logic__c();  
        tag12.Name='tag1';
        tag12.Target_Type__c='Number of Accounts Created';
        tag12.Object__c='Account';
        tag12.Field__c='Id';
        tag12.Formula__c='COUNT';
        tag12.Account_Type__c='Dealer';
        tag12.isActive__c=true;
        insert tag12; 
    }

}