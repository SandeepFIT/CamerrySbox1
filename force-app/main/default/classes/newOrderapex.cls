public class newOrderapex 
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
        public List<String> customerPref {get; set;} 
        @AuraEnabled
        public String listId {get; set;} 
        @AuraEnabled
        public String InventoryLocationCode {get; set;} 
        @AuraEnabled
        public  List<Pricebook_item__c> priceBookItems {get; set;}
        @AuraEnabled
        public Order__c Order {get; set;}
        @AuraEnabled
        public list<Order_Item__c> OrderItems {get; set;}
        
        
    }
    private static List<String> getPicklistValuesForField(String objectName, String fieldName) {
        List<String> picklistValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
    
     @AuraEnabled(cacheable=true)  
    public static dataBox1 AllRecords()
    {
        dataBox1 db = new dataBox1();
        
        List<ListView> listviews = [SELECT Id, Name FROM ListView WHERE SobjectType = 'Order__c' and Name='All'];
        db.listId = listviews[0].Id;
        db.AllProducts = [SELECT Id,Name,Group_Name__c,Tax_Class__c,Product_Code__c,Product_Image_Url__c,Item_Description__c,Product_Category_Name__c,List_Price__c,Product_category__c,TaxRate__c,Chapter_ID1__c,Product_Category1__c from Product__c  where Is_Active__c = true];
        
        db.Dealer = [SELECT Id,Name,Customer_Type__c,State__c,Price_Group__c,Customer_Preference__c,City__c from account WHERE Customer_Type__c = 'Dealer'];
        db.Distributor = [SELECT Id,Credit_limit__c,Name,Customer_Type__c,State__c,Price_Group__c,Customer_Preference__c,City__c from account WHERE  Customer_Type__c = 'Distributor' and State__c != '']; 
        db.ModrenTrade= [SELECT Id,Credit_limit__c,Name,Customer_Type__c,Price_Group__c,State__c,Customer_Preference__c,City__c from account WHERE  Customer_Type__c = 'Modern Trade' and State__c != '']; 
        db.lead = [SELECT Id,Name,Price_Group__c,Lead_Preference__c,State__c,City__c FROM LEAD__c WHERE  Lead_Status__c != 'Converted' and  Lead_Status__c != 'Submitted'];
        list<PriceBook__c> pricebookforSite = [select Master_Site__c from PriceBook__c];
        set<string> Sites = new set<string>();
        for(PriceBook__c pr:pricebookforSite )
        {
            Sites.add(pr.Master_Site__c);
        }
        db.Sites = [select id,Name from Site__c where id in:Sites];
        db.customerPref =getPicklistValuesForField('Order__c','Customer_Preference__c'); 
        
        db.Schemes = [select id,Name,Product__c,Discount_Percentage__c,State__c,State_1__c,Minimum_Eligible_Quantity__c,Customer_Type__c from Scheme__c  where 	Start_Date__c <= TODAY and 	End_Date__c >= TODAY and 	Is_Active__c= true];
        
        return db;
        
    }
    @auraEnabled
    public static dataBox1 getpriceBook(string siteName, string PriceGroup){
        dataBox1 db = new dataBox1();
        db.priceBookItems = [select id,Name,PRICE__c,Product__c,Price_Group__c,PriceBook__r.Master_Site__c from Pricebook_item__c where Price_Group__c =:PriceGroup
                             and PriceBook__r.Master_Site__c =:siteName 	and Is_Active__c= true and PriceBook__r.Is_Active__c = true];
        return db;
    }
    
    @auraEnabled
    public static list<Address_Master__c> getaddress(string AccountId){
        
        
        list<Address_Master__c> addlist = [select Name,Id,Address_Type__c,Address_Line_2__c,Address_Line_1__c,Address_Line_3__c from Address_Master__c where 
                                           Ice_Cream_Customer__c =:AccountId or Whipping_Cream_Customer__c=:AccountId or 	Freezer_Customer__c=:AccountId ];
        system.debug('Address===>'+addlist);
        return addlist;
    }
    @auraEnabled
    public static string getpriceInventoryLocation(string siteName,string Category){
        string InventoryLocationCode = [select Name from Inventory_Location__c where Master_Site__c=:siteName And Category__c=: Category limit 1].Id;
        return InventoryLocationCode;
    }
    //=============getEditOrder=========================================================
      
     @AuraEnabled(cacheable=true)  
    public static dataBox1 AllExtingRecords(string recordId)
    {
        dataBox1 db = new dataBox1();
        db.Order = [select Id,Name,	Total_Quantity__c,Site__c,Site__r.Name,Shipping_Address__c,Billing_Address__c,Customer_Preference__c,Account__c,Account__r.Price_Group__c,Account__r.Credit_limit__c,Account__r.State__c,lead__r.Price_Group__c,Account__r.Name,lead__r.Name,lead__r.State__c,Grand_total__c,Visit_for__c,lead__c from Order__c where id=:recordId ];
        db.OrderItems=[select Id,Product_Name__c,Product__c,Product_TCS_Code__c,Product_Code__c,Discount_for_minimum_qant__c,Minmum_eligibe_Quantity__c,Quantity__c,Unit_price__c,Scheme__c,Available_Stock__c,Tax_Amount__c,Tax__c,
                       Total_Amount__c,Discount__c from Order_Item__c where Order__c =:recordId];
        
        
        return db;
        
    }
    
    @AuraEnabled
    public static string  upsertOrderItem(List<Order_Item__c> orderItemList, string storeId, string Site, string OrderFor, string CustomerPref,string ShippingAddress,string BillingAddress,string InventoryLocation,string recordId, List<Id> DeleteOrderItems){ 
   
        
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
        
        
        Order__c ord = new Order__c();
        ord.Visit_for__c = OrderFor;    
        if(recordId != null)
        {
              ord.id=recordId;
        }
      
        if(OrderFor=='Lead')
        {
            ord.Lead__c = storeId;
        }
        else
        {
            ord.Account__c = storeId;
        }

        ord.Customer_Preference__c = CustomerPref;
        if( BillingAddress !=null && BillingAddress !=''){
            ord.Billing_Address__c=BillingAddress;  
        }
        if(ShippingAddress !=null && ShippingAddress !=''){
            ord.Shipping_Address__c=ShippingAddress;
        }
        if(InventoryLocation != null && InventoryLocation != '')
        {
            ord.Inventory_Location__c=InventoryLocation;
        }
        ord.Order_Date__c = date.today();
        ord.Site__c=Site;
        upsert ord;
        
        List<Order_Item__c> orList = new List<Order_Item__c>();
   
        
        for (Order_Item__c ol : orderItemList) {
            // Assign the OrderId to new Order_Item__c records
            if (String.isEmpty(ol.Id) ) {
                ol.Order__c = ord.id;
            }
            orList.add(ol); 
        }
        upsert orList;
        return ord.id;
    
    }
     @AuraEnabled
    public static list<TCSIntegrationController.stock1Wrapper> getItemStock(string itemCategoryId,string siteId){
        string itemCategoryCode=[select id, name,Product_Category_Name__c from Product_Category__c where Product_Category_Name__c=:itemCategoryId].name;
        string site=[select id,name from Site__c where id=:siteId].name;
        return  TCSIntegrationController.getStock(itemCategoryCode,site);
    }
}