@IsTest(SeeAllData=true)
public class EditOrderAepx_TestClass {
	static testMethod void testClass(){
        
        Order__c ord = new Order__c();
        insert ord;
        
        Order_Item__c ordItm = new Order_Item__c();
        ordItm.Order__c = ord.id;
        insert ordItm;
        
        Pricebook_item__c price = new Pricebook_item__c();
        EditOrderAepx.AllRecords(ord.id);
        //EditOrderAepx.getpriceBook(ord.id);
    }
}