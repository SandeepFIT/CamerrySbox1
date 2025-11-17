global class postHandler {
 //using send to erp cmp, myvisitcontroller   
    @AuraEnabled
    global static void sendOrder( string recId){
        order__c ord=[select id from order__c where id=:recId ];
          ord.ERP_Check__c=true;
        update ord;
        postHandler.orderPost(ord);
        
       // return true;              
    }
   global static void orderPost( Order__c ordds){
        list<string>odId= new list<string>();
        list< map<string,string>>hd=new list< map<string,string>>();   
        list< postHandler.Item> pItem=new  list<postHandler.Item>();     
             
         Order__c ordd = [SELECT Id,Name,Account_Code__c,SiteName__c,Account_TCS_Code__c,ownercode__c,Inter_State_Order__c,Account__r.Payment_term__c
                          ,Account__r.name,AccCode__c,Order_Date__c,Billing_Address__r.name,Shipping_Address__r.name,owner_code__c,
                          (select id,product__r.TaxRate__c,IGST_TCSCode__c,SGST_TCSCode__c,CGST_TCSCode__c,Inv_Location__c,product__r.UOM__c,
                           Name,Product_TCS_Code__c,Product_Code__c,	product__r.Tax_Class2__c,Order__c,Quantity__c,Unit_price__c,Scheme__r.Tcs_Scheme_Code__c,Scheme__c
                           ,Discount__c,Total_Amount__c from  Order_Items__r) FROM Order__c WHERE Id=:ordds.id];
     
          postHandler salesOrder = new postHandler();
        salesOrder.entityName = 'salesOrder';
        salesOrder.action = 'SAVE';
        
        // Populate header
        postHandler.Header header = new postHandler.Header();
        header.transactionStatus = 'Open';
        header.directShipmentDescription = 'SO API';
        header.transactionType = 'Domestic';
        header.site = ordd.SiteName__c;
       if(ordd.SiteName__c=='NTPL Clt'){
           header.siteAddress='NTPL Clt';
       }
       else{
           header.siteAddress='';
       }
        header.customerCode = ordd.Account_Code__c;
      	header.accountCode=ordd.AccCode__c;
        header.creditTerms = ordd.Account__r.Payment_term__c;
        header.deliveryTerm = 'Blank';
        header.deliveryMode = '';
        header.transactionCategory = label.Order_Transaction_Category;
     //   header.remarks=ordd.name;
       header.employeeCode=ordd.ownercode__c;
     //  header.directShipmentcomments=ordd.name;
       header.salesOrderComments=ordd.name;
        salesOrder.header = new List<postHandler.Header>{header};
        
            
            for(Order_Item__c itm:ordd.Order_Items__r ){
                postHandler.Item item1 = new postHandler.Item();
                item1.sourceLocation = itm.Inv_Location__c;
                item1.itemCode = itm.Product_TCS_Code__c;
                item1.salesOrderQuantity = string.valueof(itm.Quantity__c);
                item1.salesUOM = itm.product__r.UOM__c;
                item1.rate = string.valueof(itm.Unit_price__c);
                item1.packSize = '';
                item1.packQuantity = '';
                item1.remarks = '';
                
                if(itm.Scheme__c != null && itm.Scheme__r.Tcs_Scheme_Code__c != null)
                {
                    list<string> disList= new list<string>{itm.Scheme__r.Tcs_Scheme_Code__c};
                        item1.discounts =disList;                   
                }
                else{
                    item1.discounts =new list<string>();
                }
                
                if(ordd.Inter_State_Order__c){
                    list<string> taList= new list<string>{itm.IGST_TCSCode__c};
                        item1.taxes =taList;
                }
                else{
                     list<string> taList1= new list<string>{itm.SGST_TCSCode__c,itm.CGST_TCSCode__c};
                    item1.taxes =taList1;
                }
                if(ordd.Account_TCS_Code__c!=null){
                    item1.taxes.add(ordd.Account_TCS_Code__c);
                }
                    pItem.add(item1);  
            }   
            
           salesOrder.items = pItem;
  
        // Populate addresses
        postHandler.Address address1 = new postHandler.Address();
        if(ordd.Billing_Address__r.name!=null){
        address1.addressCode = ordd.Billing_Address__r.name;
        address1.addressType = 'Bill To Address';
        }
        postHandler.Address address2 = new postHandler.Address();
       if(ordd.Shipping_Address__r.name!=null){
        address2.addressCode = ordd.Shipping_Address__r.name;
        address2.addressType = 'Ship To Address';
       } 
        salesOrder.addresses = new List<postHandler.Address>{address1, address2};
        
        // Serialize the object to JSON
        String jsonStr = JSON.serialize(salesOrder);
       // return jsonStr;
       
       system.debug(JSON.serializePretty(salesOrder));
       
       
       Apex_Log__c d= new Apex_Log__c();
       d.name='ap1i';
       d.Request__c=jsonStr;
     //  insert d;
       
    TCSIntegrationController.sendOrderMaster(jsonStr,ordd.id);  
       
       
   }
    
 
    
    
    public String entityName;
    public String action;
    public List<Header> header;
    public List<Item> items;
    public List<Address> addresses;
    
    public class Header {
        public String transactionStatus;
        public String directShipmentDescription;
        public String transactionType;
        public String site;
        public String siteAddress;
        public String customerCode;
        public String accountCode;
        public String creditTerms;
        public String deliveryTerm;
        public String deliveryMode;
        public String transactionCategory;
        public String employeeCode;
        public String reference;
        public String remarks;
        public String directShipmentcomments;
        public String salesOrderComments;
        //directShipmentremarks
    }
    
    public class Item {
        public String sourceLocation;
        public String itemCode;
        public String salesOrderQuantity;
        public String salesUOM;
        public String rate;
        public String packSize;
        public String packQuantity;
        public String remarks;
        public List<String> taxes;
        public List<String> discounts;
    }
    
    public class Address {
        public String addressCode;
        public String addressType;
    }


    
    
}