@IsTest(SeeAllData=true)
public class newOrderapex_TestClass {
    static testMethod void testClass(){
        
        Site__c site = new Site__c();
        insert site; 
        
        PriceBook__c price = new PriceBook__c();
        price.Is_Active__c = true;
        price.Master_Site__c = site.id;
        insert price;
        Product_Category__c pr = new Product_Category__c();
        pr.name='testcat';
        pr.Product_Category_Name__c='test';
        insert pr;
             
        
        Product__c prd=new Product__c();
        prd.Name='sample Product';
        prd.Product_Code__c='test1';
        //prd.ProductCode__c='test1';
        prd.Tax_Class__c = '18';
        prd.CGST_Code__c = '18';
        prd.SGST_Code__c='18';
        prd.Product_Category1__c=pr.id;
        prd.IGST_Code__c='18';
        insert prd;
        
        Pricebook_item__c priceItem = new Pricebook_item__c();
        priceItem.PriceBook__c = price.Id;
        priceItem.Is_Active__c = true;
        priceItem.Price_Group__c = 'Counter Sales';
        priceItem.PRICE__c=123;
        priceItem.Product__c=prd.id;
        insert priceItem;
        
        
        
        
        Inventory_Location__c inv = new Inventory_Location__c();
        inv.Master_Site__c = site.id;
        inv.Category__c = 'Freezer';  
        insert inv;
        
        order__c ord = new order__c();
        insert ord;
        list<id> oedItem1 = new  list<id>();
        Order_Item__c ordItm = new Order_Item__c();
        ordItm.Order__c = ord.Id;
        insert ordItm;
        
        Order_Item__c ordItm1 = new Order_Item__c();
        ordItm1.Order__c = ord.Id;
        insert ordItm1;
        oedItem1.add(ordItm1.id);
        
        List<Order_Item__c> ordItemList = new list<Order_Item__c>();
        ordItemList.add(ordItm);
         
        Lead__c ld = new Lead__c();
        insert ld;
        Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_123121';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS11';
        
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c='test1111122';
        insert acc;
        
        
        Site__c site1 = new Site__c();
        site1.Name='NTPL Vakm';
        insert site1;
        
        Inventory_Location__c lc = new Inventory_Location__c();
        lc.Name='test';
        lc.Category__c='Finished Good';
        lc.Is_Active__c=true;
        lc.Master_Site__c=site1.id;
        insert lc;
        
        
        Address_Master__c ad = new Address_Master__c();
        ad.Name='test';
        ad.State__c='Andhra Pradesh';
        ad.District__c='Anantapur';
        ad.City__c='Test';
        ad.Country__c = 'India';
        ad.Pincode__c='544345';
        ad.Address_Type__c='Billing';
        insert ad;
        
        newOrderapex.AllRecords();
        newOrderapex.getpriceBook(site.Id,'Counter Sales');
        newOrderapex.upsertOrderItem(ordItemList,ld.Id,site.Id,'Lead','Ice Cream',null,null,null,null,oedItem1);
        newOrderapex.getpriceInventoryLocation(site1.id,'Finished Good');
        newOrderapex.getaddress(acc.id);
                
    }
}