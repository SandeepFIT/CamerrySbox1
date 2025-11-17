public class CallInvoiceQueueableCallout implements Queueable, Database.AllowsCallouts {
    private List<String> filterValues;
    private string formattedDate;

    public CallInvoiceQueueableCallout(List<String> filterValues,string formattedDate) {
        this.filterValues = filterValues;
         this.formattedDate = formattedDate;
    }

    public void execute(QueueableContext context) {
       string formattedsDate =formattedDate +'T00:00:00Z';
       string formattedEndDate=formattedDate +'T24:00:00Z';
        system.debug(formattedEndDate);
            Database.executeBatch(new CallInvoiceBatchClass(filterValues,formattedsDate,formattedEndDate), 10);
      
    }
     public static void getInvoiceMaster(string site,string formattedDate,string formattedEndDate){
             system.debug('getInvoiceMaster ' +site +' '+formattedDate+' '+formattedEndDate);
            //  site='NTPL Chlm';
            //  formattedDate='2025-01-31T00:00:00Z';
            //  formattedEndDate='2025-01-31T24:00:00Z';
            //	filter  Party_Category_Code!=Drs_Direct, Drs_others, RP_Related,  Party_Type=Customer/Debtors
            // 	System.debug('accessToken ' + site+' '+formattedDate+' '+ formattedEndDate+' '+status);
            Boolean isError = false;
            String errorMsg = '';
            List<Apex_Log__c> logList = new List<Apex_Log__c>();
            Apex_Log__c log = new Apex_Log__c();
            log.Request_Type__c ='Invoice';
            //  string endpoint = 'https://g21m29.tcsion.com:443/iONBizServices/iONWebService?isContentBody=1&servicekey=L38GbC9i7vQXGzcG0rs6NA%3D%3D&u='+accessToken+'&site=NTPL Vakm&fromDate=20-05-2024&toDate=20-05-2024&salesInvoiceCategory=Sales ( Commercial )&Invoice_Status=Exported To GL';
            string fromDate=EncodingUtil.urlEncode(formattedDate, 'UTF-8');
            string endDate=EncodingUtil.urlEncode(formattedEndDate, 'UTF-8');
            String baseUrl = 'http://88.222.241.78:3001/api/get_by_site_and_dateTime';
            string params = '?site=' + EncodingUtil.urlEncode(site, 'UTF-8')
                + '&fromDate=' + fromDate
                + '&toDate=' + endDate;
            
            String fullUrl = baseUrl + params;
      string method = 'GET';
            String outcomeMsg;
            if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                outcomeMsg = 'Maximum number of callouts has been reached.';
                log.Status__c = 'FAILED';
                log.Error_Message__c = 'Maximum number of callouts has been reached.';
            }else {
                
                HttpRequest req = new HttpRequest();
                req.setEndpoint(fullUrl);
                req.setMethod(method);
                req.setTimeout(120000);
                
                //   system.debug(req);
                
                Http http = new Http();
                
                log.Request__c =fullUrl; 
                
                HttpResponse res = http.send(req);
                system.debug(res);
                // system.debug(res.getStatusCode());
                //   system.debug(res.getBody());
                if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                    log.status__c='SUCCESS';
                    system.debug(res.getBody().length());
                    
                    List<Invoice__c> invList= new  List<Invoice__c>();
                    List<Invoice_item__c> invLineList= new  List<Invoice_item__c>();
                    
                    //   system.debug(res.getBody());
                    if (res.getBody() != null && res.getBody().startsWith('{')) {   
                        Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(res.getBody());
                        List<InvoiceData> result = (List<InvoiceData>)JSON.deserialize(JSON.serialize(cObjMap.get('data')), List<InvoiceData>.class);                               
                        system.debug('result.size()>>'+result.size());
                        cObjMap.clear(); 
                        //create invoice set              
                        Set<String> uniqueInvNo = new Set<String>();
                        for (InvoiceData inData : result) {
                            String invNo = inData.Invoice_No; 								//partya/cdescription ='sundryDebtors'
                            if( inData.Party_Group_Code!='Nutri_Creams' && (inData.Invoice_Status=='Exported To GL' || inData.Invoice_Status=='Reverted')
                               && (inData.Party_Category_Code!='RP_Related') && (inData.Party_Category_Code!='Drs_Direct') && (inData.Party_Category_Code!='Drs_Others')){
                                   //  
                                   if (!uniqueInvNo.contains(invNo)) {
                                       system.debug('invNo.size()>>'+invNo);
                                       uniqueInvNo.add(invNo);
                                       invoice__c inv= new invoice__c();
                                       inv.status__c= inData.Invoice_Status;
                                       if(inData.Invoice_Date!=null){
                                           list<String> lstSplitDate = inData.Invoice_Date.split('/');
                                           inv.Invoice_Date__c= date.newinstance(Integer.valueOf(lstSplitDate[2]), Integer.valueOf(lstSplitDate[1]), Integer.valueOf(lstSplitDate[0]));
                                       }
                                       inv.Invoice_No__c= inData.Invoice_No;
                                       inv.Invoice_Type__c= inData.Invoice_Type;
                                       inv.Site__c= inData.Site_Address;
                                       //   inv.NetAmount__c= inData.Rounded_Base_Final_Net_Amount;
                                       inv.source_Location__c= inData.Source_Location;
                                       inv.Site_Code__c= inData.Site;
                                       // inv.VehicleNo__c= inData.Vehicle_No;
                                       inv.Category__c= inData.Invoice_Category;
                                       inv.Grand_total__c= inData.Invoice_Amount;
                                       inv.Transaction_Category__c= inData.Transaction_Category;
                                       inv.Shipment_No__c= inData.Shipment_No;
                                       inv.Owner_Code__c= inData.Employee_Code;
                                       inv.Ship_To_District__c= inData.Ship_To_Address_District;
                                       inv.customer_code__c= inData.Customer_Code;
                                       
                                       //   inv.store__r =  new account(Customer_Code__c=inData.Customer_Code);
                                       
                                       inv.Ship_To_state__c= inData.Ship_To_Address_State;
                                       inv.order_number__c= inData.Header_Comments;
                                       
                                       //     inv.order_request__c =  new order__c( inData.Header_Comments);
                                       
                                       inv.Ship_to_Address__c= inData.Ship_To_Address+' '+inData.Ship_To_Address_Line_1+' '+inData.Ship_To_Address_Line_2+' '+inData.Ship_To_Address_Line_3+' '+inData.Ship_To_Address_Pincode;
                                       inv.Party_Category_Code__c= inData.Party_Category_Code;
                                       inv.Party_Type__c= inData.Party_Type;
                                       //   inv.order_number__c= inData.Ship_To_Address_Line_1;
                                       
                                       invList.add(inv);
                                   }
                                   //invoice Items
                                   invoice_item__c invIt= new invoice_item__c();
                                   invIt.EID__c=inData.Invoice_No+ inData.Item_Code;
                                   invIt.Item_Code__c= inData.Item_Code;
                                   
                                   // invIt.Product__r= new product__c(Product_Code__c=inData.Item_Code);
                                   
                                   invIt.uom__c= inData.Item_Base_UOM;
                                   invIt.HSN_Code__c= inData.HSN_Code;
                                   if(inData.Invoice_Date!=null){
                                       list<String> lstSplitDate = inData.Invoice_Date.split('/');
                                       invIt.Invoice_Date__c= date.newinstance(Integer.valueOf(lstSplitDate[2]), Integer.valueOf(lstSplitDate[1]), Integer.valueOf(lstSplitDate[0]));
                                   }
                                   invIt.Item_Group__c= inData.Item_Group;
                                   invIt.Invoice_No__c= inData.Invoice_No;
                                   
                                   //invIt.Invoice__r= new Invoice__c (Invoice_No__c=inData.Invoice_No);
                                   
                                   invIt.Item_Description__c= inData.Item_Description;
                                   invIt.Item_Category__c= inData.Item_Category;
                                   invIt.Total_Amount__c= inData.Item_Net_Amount;
                                   invIt.Site__c= inData.Site;	
                                   invIt.CurrencyFC__c= inData.CurrencyFC;                  
                                   invIt.Delivery_Mode__c= inData.Delivery_Mode;
                                   invIt.Item_Rate__c= inData.Item_Rate;
                                   invIt.Quantity__c= inData.Item_Sales_Qty;
                                   invIt.Total_Amount_Without_GST__c= inData.Item_Amount;
                                   invIt.Item_Type_Name__c= inData.Item_Name;
                                   invIt.Owner_Code__c= inData.Employee_Code;
                                   invIt.Ship_To_District__c= inData.Ship_To_Address_District;
                                   invIt.customer_code__c= inData.Customer_Code;
                                   invIt.Ship_To_state__c= inData.Ship_To_Address_State;
                                   invLineList.add(invIt);
                                   
                               }
                            
                            else{
                                system.debug(inData.Invoice_No+' '+ inData.Party_Group_Code +' '+inData.Invoice_Status+' '+inData.Party_Category_Code);
                            } 
                        }
                        system.debug(invLineList.size());
                        result.clear(); 
                        List<Database.upsertResult> results = new  List<Database.upsertResult>();
                        Schema.SObjectField externalId =invoice__c.Fields.Invoice_No__c;
                        results= Database.upsert(invList,externalId, false);
                        List<Database.upsertResult> results1 = new  List<Database.upsertResult>();
                        Schema.SObjectField externalId1 =invoice_item__c.Fields.EID__c;
                        results1= Database.upsert(invLineList,externalId1, false);
                        system.debug(results.size());
                        for(Integer index = 0, size = results.size(); index < size; index++) {
                            if(results[index].isSuccess()) {
                            }else {
                                for(Database.Error error : results[index].getErrors()) {
                                    System.debug('Invoice Error Status : ' + error.getStatusCode() + ' : ' + 'Invoice Error Fields : ' + error.getFields());
                                    logList.add(log);
                                }
                            }
                        }
                    }
                    else{
                        system.debug('invalid JSON');
                        logList.add(log);
                    }
                    // system.debug(result);
                    
                    //system.debug(invList);
                    //     system.debug('invList size '+invList.size());
                } 
                else {
                    // callout failed
                    outcomeMsg = 'Error: Callout failed. Please review the debug log for additional details.';
                    log.status__c='FAILED';
                    log.response__c= 'Status code : '+res.getStatusCode() +' Response body: '+ res.getBody();
                    log.Error_Message__c = 'Status code : '+res.getStatusCode()+ ' Error: Callout failed. Please review the response for additional details.';
                    logList.add(log);
                    errorMsg += 'DateValue: Callout failed for Invoice Master :  with status: ' + res.getStatusCode() + '\n';
                    
                } 
                
            }
                    //    logList.add(log);
            //            insert logList;
            
            
             insert logList;
            if (isError) {
                TCSIntegrationController.sendErrorNotification(errorMsg,'getInvoiceMaster ',site,formattedDate,formattedEndDate);
            }
        }
    public class InvoiceData{
        Public string Invoice_Status;
        Public string Invoice_Date;
        Public string Invoice_No;
        Public string Invoice_Type;
        Public string Site_Address;
        Public decimal Rounded_Base_Final_Net_Amount;
        Public string Source_Location;
        Public string Site;
        Public string Vehicle_No;
        Public string Invoice_Category;
        Public decimal Invoice_Amount;
        Public string Transaction_Category;
        Public string Shipment_No;
        Public string Employee_Code;
        Public string  Delivery_Mode;
        Public string Ship_To_Address_District; 
        Public string Customer_Code;
        Public string  Ship_To_Address_State;
        Public string Header_Comments;
        Public string Party_Type;
        Public string Party_Category_Code;
        Public string Party_Group_Code;
        Public string Item_Code;
        Public string Item_Base_UOM;
        Public string HSN_Code;
        public string Item_Group;
        Public string Item_Description;
        Public string Item_Category;
        Public decimal Item_Net_Amount;
        Public string CurrencyFC;                  
        Public decimal  Item_Rate;
        Public decimal  Item_Sales_Qty;
        Public decimal  Item_Amount;
        Public string  Item_Name;
        Public string  Ship_To_Address;
        Public string  Ship_To_Address_Line_1;
        Public string  Ship_To_Address_Line_2;
        Public string  Ship_To_Address_Line_3;
        Public string  Ship_To_Address_Pincode;
    }
   
}