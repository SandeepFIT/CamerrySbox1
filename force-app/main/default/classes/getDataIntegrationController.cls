@RestResource(urlMapping='/api/*')
global class getDataIntegrationController {
    @HttpPost
    global static  List<responseData>  doPost(){
        system.debug('objectName');
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String databox = req.requestBody.toString();
        String objectName = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        system.debug(objectName);
        Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(databox);
        system.debug(cObjMap);
        Map<String, Object> cObjMap2 = (Map<String,  Object>) cObjMap.get('Data');
        system.debug(cObjMap2);
        List<Database.upsertResult> results = new  List<Database.upsertResult>();
        List<responseData> response = new List<responseData>();
        if(objectName=='Account'){
            
            List<AccountData> AccWrap = (List<AccountData>)JSON.deserialize(JSON.serialize(cObjMap2.get('Accounts')), List<AccountData>.class);
            
            List<Account> AccList= new  List<Account>();
            for(AccountData obj : AccWrap){
                Account Ao = new Account();
                Ao.EId__c =obj.CUSTOMER_ID;
                Ao.Name = obj.CUSTOMER_NAME;
                Ao.GST_number__c = obj.GST;
                Ao.Email__c = obj.EMAIL;
                
                Ao.Lead__c = obj.LEAD_ID;
                Ao.Contact_Person__c = obj.CONTACT_PERSON;
                Ao.Contact_Number__c = obj.CONTACT_NUMBER;
                Ao.Distributor_Code__c =  obj.DISTRIBUTOR_CODE;
                Ao.Customer_Type__c = obj.CUSTOMER_TYPE;
                Ao.Customer_Category__c = obj.CUSTOMER_CATEGORY;
                
                Ao.Udyog_Aadhar_Number__c =  obj.UDYOG_AADHAR;
                Ao.Fssai_Certificate__c = obj.FSSAI_CERTIFICATE;
                Ao.PAN__c =  obj.PAN;
                Ao.TAN__c =  obj.TAN;
                Ao.Credit_Days__c =  obj.CREDIT_DAYS;
                Ao.Credit_limit__c =  obj.CREDIT_LIMIT;
                Ao.Price_Class__c =  obj.PRICE_CLASS;
                Ao.Owner_Code__c	 =  obj.OWNER_CODE;
                // Ao.Email__c =  obj.ROUTE_NAME;
                Ao.State__c =  obj.STATE;
               Ao.District1__c =  obj.DISTRICT;
                Ao.City__c =  obj.CITY;
                Ao.Pincode__c =  obj.PINCODE;
                Ao.Address_Line_1__c =  obj.ADDRESS_LINE1;
                Ao.Address_Line_2__c =  obj.ADDRESS_LINE2;
                Ao.Freezer_brand__c =  obj.FREEZER_BRAND;
                Ao.Freezer_capacity__c =   obj.FREEZER_CAPACITY;
                Ao.Freezer_Serial_Number__c =  obj.FREEZER_SERIAL_NUMBER;
                
                
                AccList.add(Ao);
                
                
            }
            
            system.debug('Account'+AccList);
            try {
                Schema.SObjectField externalId = Account.Fields.EId__c;
                results= Database.upsert(AccList,externalId, false);
                // iterate over the list of returned results
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    responseData rs = new responseData();
                    rs.ERPId = string.valueof(AccList[index].EId__c);
                    if(results[index].isSuccess()) {
                        system.debug(results[index].isCreated());
                        rs.salesforceId = results[index].getId();
                        rs.status = 'Success';
                    }else {
                        rs.status = 'Failed';
                        List<string> erList = new List<string>();
                        // iterate over the failed ones
                        for(Database.Error error : results[index].getErrors()) {
                            erList.add(error.getMessage());
                            System.debug('Error Status : ' + error.getStatusCode() + ' : ' + 'Error Fields : ' + error.getFields());
                        }
                        rs.errorMessage =string.join(erList,',');
                    }
                    response.add(rs);
                }
            } catch(DMLException e) {
                throw new DMLException('Unable to Perform the DML Operation on Account : ' +e.getMessage());
            }
            return response;
        }   
        else if(objectName=='Products'){
            
            List<ProductData> ProWrap = (List<ProductData>)JSON.deserialize(JSON.serialize(cObjMap2.get('Products')), List<ProductData>.class);
            
            List<Product__c> ProList= new  List<Product__c>();
            for(ProductData obj : ProWrap){
                Product__c po = new Product__c();
                po.Product_Code__c =obj.PRODUCT_CODE;
                po.Name = obj.NAME;
                po.Category_Name__c = obj.ITEM_CATEGORY;
                po.Category_Code__c=obj.CATEGORY_CODE;
                po.Price__c = obj.LIST_PRICE;
                po.HSN_code__c = obj.HSN_CODE;
                po.Base_UOM__c = obj.BASE_UOM;
                po.CGST__c = obj.CGST;
                po.SGST__c = obj.SGST;	
                ProList.add(po);
                
                
            }
            
            try {
                Schema.SObjectField externalId = Product__c.Fields.Product_Code__c;
                results= Database.upsert(ProList,externalId, false);
                // iterate over the list of returned results
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    responseData rs = new responseData();
                    rs.ERPId = string.valueof(ProList[index].Product_Code__c);
                    if(results[index].isSuccess()) {
                        system.debug(results[index].isCreated());
                        rs.salesforceId = results[index].getId();
                        rs.status = 'Success';
                    }else {
                        rs.status = 'Failed';
                        List<string> erList = new List<string>();
                        // iterate over the failed ones
                        for(Database.Error error : results[index].getErrors()) {
                            erList.add(error.getMessage());
                            System.debug('Error Status : ' + error.getStatusCode() + ' : ' + 'Error Fields : ' + error.getFields());
                        }
                        rs.errorMessage =string.join(erList,',');
                    }
                    response.add(rs);
                }
            } catch(DMLException e) {
                throw new DMLException('Unable to Perform the DML Operation on Product : ' +e.getMessage());
            }
            return response;
        }   
        else if(objectName=='Pricebooks'){
            
            List<PricebookData> PBWrap = (List<PricebookData>)JSON.deserialize(JSON.serialize(cObjMap2.get('Pricebook')), List<PricebookData>.class);
            
            List<PriceBook__c> PrList= new  List<PriceBook__c>();
            List<Pricebook_item__c> PrItemList= new  List<Pricebook_item__c>();
            for(PricebookData obj : PBWrap){
                PriceBook__c po = new PriceBook__c();
                po.PriceBook_Code__c =obj.PRICEBOOK_CODE;
                po.Name = obj.PRICEBOOK_NAME;
                
              if(obj.PRICEBOOK_lIST.size()>0){     
                for(PricebookItem pitem : obj.PRICEBOOK_lIST){
                    Pricebook_item__c   Pi= new Pricebook_item__c();
                    Pi.PriceBook_Item_Code__c = pitem.PRICEBOOK_ITEM_CODE;
                     Pi.PriceBook_Code__c = obj.PRICEBOOK_CODE;
                    Pi.Product_Code__c = pitem.PRODUCT_CODE;
                    Pi.PRICE__C = pitem.PRICE;
                    PrItemList.add(Pi);
                }
              }
                PrList.add(po);
                
            }
            
            try {
                Schema.SObjectField externalId = PriceBook__c.Fields.PriceBook_Code__c;
                results= Database.upsert(PrList,externalId, false);
                  Schema.SObjectField externalLineId = Pricebook_item__c.Fields.PriceBook_Item_Code__c;
                List<Database.upsertResult> results2 = new  List<Database.upsertResult>();              
                results2= Database.upsert(PrItemList,externalLineId, false);
                // iterate over the list of returned results
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    responseData rs = new responseData();
                    rs.ERPId = string.valueof(PrList[index].PriceBook_Code__c);
                    if(results[index].isSuccess()) {
                        system.debug(results[index].isCreated());
                        rs.salesforceId = results[index].getId();
                        rs.status = 'Success';
                    }else {
                        rs.status = 'Failed';
                        List<string> erList = new List<string>();
                        // iterate over the failed ones
                        for(Database.Error error : results[index].getErrors()) {
                            erList.add(error.getMessage());
                            System.debug('Error Status : ' + error.getStatusCode() + ' : ' + 'Error Fields : ' + error.getFields());
                        }
                        rs.errorMessage =string.join(erList,',');
                    }
                    response.add(rs);
                }
            } catch(DMLException e) {
                throw new DMLException('Unable to Perform the DML Operation on PriceBook : ' +e.getMessage());
            }
            return response;
        }   
      
        
        return response;
    }
    global class responseData{
        string salesforceId;
        string ERPId;
        string status;
        string errorMessage;
    }	
    global class AccountData{              
        Public string CUSTOMER_ID;
        Public string LEAD_ID;
        Public string CUSTOMER_NAME;
        Public string CONTACT_PERSON;
        Public string CONTACT_NUMBER;
        Public string EMAIL;
        Public string DISTRIBUTOR_CODE;
        Public string CUSTOMER_TYPE;
        Public string CUSTOMER_CATEGORY;
        Public string GST;
        Public string UDYOG_AADHAR;
        Public string FSSAI_CERTIFICATE;
        Public string PAN;
        Public string TAN;
        Public decimal CREDIT_DAYS;
        Public decimal CREDIT_LIMIT;       
        Public string PRICE_CLASS;
        Public string OWNER_CODE;
        Public string ROUTE_NAME;
        Public string STATE;
        Public string DISTRICT;
        Public string CITY;
        Public string PINCODE;
        Public string ADDRESS_LINE1;
        Public string ADDRESS_LINE2;
        Public string FREEZER_BRAND;
        Public string FREEZER_CAPACITY;      
        Public string FREEZER_SERIAL_NUMBER;
        
        
    }
    
    global class ProductData{              
        Public string PRODUCT_CODE;
        Public string NAME;
        Public string ITEM_CATEGORY;
        Public string CATEGORY_CODE;
        Public DECIMAL LIST_PRICE;
        Public string HSN_CODE;
        Public string BASE_UOM;
        Public DECIMAL CGST;
        Public DECIMAL SGST;
    }
    global class PricebookData{  
        Public string PRICEBOOK_CODE;
        Public string PRICEBOOK_NAME;
        
        Public list<PricebookItem>PRICEBOOK_lIST;
    }
    global class PricebookItem{  
        Public string PRICEBOOK_ITEM_CODE;
        Public string PRODUCT_CODE;
        Public Decimal PRICE;
    }
    
}