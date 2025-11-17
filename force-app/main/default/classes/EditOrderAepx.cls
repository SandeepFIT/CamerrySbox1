public class EditOrderAepx 
{
    public class dataBox1{ 
        
      
        @AuraEnabled
        public  List<Account> Dealer {get; set;}
        @AuraEnabled
        public  List<Account> Distributor {get; set;}
        @AuraEnabled
        public  List<Account> ModrenTrade {get; set;}
        @AuraEnabled
        public  List<Lead__c> lead {get; set;}
        @AuraEnabled
        public List<Product__c> AllProducts{get; set;}
        @AuraEnabled
        public List<Site__c> Sites {get; set;}
        @AuraEnabled
        public List<Scheme__c> Schemes {get; set;}
        @AuraEnabled
        public Order__c Order {get; set;}
        @AuraEnabled
        public list<Order_Item__c> OrderItems {get; set;}
        
       
        @AuraEnabled
        public List<String> customerPref {get; set;} 
        @AuraEnabled
        public String listId {get; set;} 
        @AuraEnabled
        public  List<Pricebook_item__c> priceBookItems {get; set;}

        
    }
    
     @AuraEnabled(cacheable=true)  
    public static dataBox1 AllRecords(string recordId)
    {
        dataBox1 db = new dataBox1();
        db.Order = [select Id,Name,	Total_Quantity__c,Site__c,Site__r.Name,Customer_Preference__c,Account__c,Account__r.Price_Group__c,lead__r.Price_Group__c,Account__r.Name,lead__r.Name,Grand_total__c,Visit_for__c,lead__c from Order__c where id=:recordId ];
        db.OrderItems=[select Id,Product_Name__c,Product__c,Discount_for_minimum_qant__c,Minmum_eligibe_Quantity__c,Quantity__c,Unit_price__c,Scheme__c,Available_Stock__c,Tax_Amount__c,Tax__c,
                       Total_Amount__c,Discount__c from Order_Item__c where Order__c =:recordId];
        
        
        
        
        List<ListView> listviews = [SELECT Id, Name FROM ListView WHERE SobjectType = 'Order__c' and Name='All'];
        db.listId = listviews[0].Id;
        db.AllProducts = [SELECT Id,Name,Group_Name__c,Tax_Class__c,Product_Image_Url__c,Item_Description__c,Product_Category_Name__c,List_Price__c,Product_category__c,ProductCode__c,TaxRate__c,Chapter_ID1__c,Product_Category1__c from Product__c ];
        
        db.Dealer = [SELECT Id,Name,Customer_Type__c,Price_Group__c,Customer_Preference__c from account WHERE Customer_Type__c = 'Dealer'];
        db.Distributor = [SELECT Id,Name,Customer_Type__c,Price_Group__c,Customer_Preference__c from account WHERE  Customer_Type__c = 'Distributor']; 
        db.ModrenTrade= [SELECT Id,Name,Customer_Type__c,Price_Group__c,Customer_Preference__c from account WHERE  Customer_Type__c = 'Modern Trade']; 
        db.lead = [SELECT Id,Name,Price_Group__c,Lead_Preference__c FROM LEAD__c WHERE Lead_Status__c != 'Converted'];
        list<PriceBook__c> pricebookforSite = [select Master_Site__c from PriceBook__c];
        set<string> Sites = new set<string>();
        for(PriceBook__c pr:pricebookforSite )
        {
            Sites.add(pr.Master_Site__c);
        }
        db.Sites = [select id,Name from Site__c where id in:Sites];
        
        db.Schemes = [select id,Name,Product__c,Discount_Percentage__c,Minimum_Eligible_Quantity__c,Customer_Type__c from Scheme__c  where 	Start_Date__c <= TODAY and 	End_Date__c >= TODAY and 	Is_Active__c= true];
        
        return db;
        
    }
    @AuraEnabled
    public static List<Pricebook_item__c> getpriceBook(string siteName, string PriceGroup){
        
        return [select id,Name,PRICE__c,Product__c,Price_Group__c,PriceBook__r.Master_Site__c from Pricebook_item__c where Price_Group__c =:PriceGroup
                and PriceBook__r.Master_Site__c =:siteName 	and Is_Active__c= true and PriceBook__r.Is_Active__c = true];
    }
    @AuraEnabled
    public static void upsertOrderItem(List<Order_Item__c> orderItemList, String storeId, String Site, String OrderFor, String CustomerPref, List<Id> DeleteOrderItems, String OrderId) { 
        // Debug to check the list of records to delete
        system.debug('to delete-->>>' + DeleteOrderItems);
        
        // Delete the specified Order_Item__c records
        if (!DeleteOrderItems.isEmpty()) {
            List<Order_Item__c> delItems = [SELECT Id FROM Order_Item__c WHERE Id IN :DeleteOrderItems];
            system.debug(delItems);
            try {
                delete delItems;
            } catch (DmlException e) {
                // Handle DML exceptions
                system.debug('An error occurred while deleting records: ' + e.getMessage());
            }
        }
        
        // List to hold Order_Item__c records to upsert
        List<Order_Item__c> orList = new List<Order_Item__c>();
        system.debug('Number of records to upsert: ' + orderItemList.size());
        
        // Populate the list with Order_Item__c records
        for (Order_Item__c ol : orderItemList) {
            // Assign the OrderId to new Order_Item__c records
            if (String.isEmpty(ol.Id) ) {
                ol.Order__c = OrderId;
                orList.add(ol);
            }
            else if( !String.isEmpty(ol.Id) )
            {
                 orList.add(ol);
            }
           
        }
        system.debug('Number of records in the upsert list: ' + orList.size());
        
        // Upsert the list of Order_Item__c records
        upsert orList;
   
      
    
    }

}