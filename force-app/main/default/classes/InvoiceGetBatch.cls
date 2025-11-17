global class InvoiceGetBatch implements Database.Batchable<sObject>,   Database.AllowsCallouts {
    
   // private List<Invoice__c> invList;
    private List<Invoice_item__c> invLineList;
    public Boolean isProcessingListB = false; 
    
    
    Public string response;
    global Iterable<SObject> start(Database.BatchableContext BC) {
        if (!isProcessingListB) {
            Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(response);
          //  system.debug(cObjMap);
            List<TCSIntegrationController.InvoiceData> result = (List<TCSIntegrationController.InvoiceData>)JSON.deserialize(JSON.serialize(cObjMap.get('detail')), List<TCSIntegrationController.InvoiceData>.class);           
            
            //        List<TCSIntegrationController.InvoiceData> result = (List<TCSIntegrationController.InvoiceData>) JSON.deserialize(response,List<TCSIntegrationController.InvoiceData>.class);
            
            system.debug('result size '+result.size());
            Set<String> uniqueInvNo = new Set<String>();
              List<Invoice__c> invList= new List<Invoice__c>();
            for (TCSIntegrationController.InvoiceData inData : result) {
                String invNo = inData.Invoice_No;
                if(inData.Invoice_Type=='Sales ( Commercial )' && (inData.Invoice_Status=='Exported To GL' || inData.Invoice_Status=='Reverted')){
                    //  
                    if (!uniqueInvNo.contains(invNo)) {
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
                        inv.Ship_To_state__c= inData.Ship_To_Address_State;
                        inv.order_number__c= inData.Header_Comments;
                        inv.Ship_to_Address__c= inData.Ship_To_Address+' '+inData.Ship_To_Address_Line_1+' '+inData.Ship_To_Address_Line_2+' '+inData.Ship_To_Address_Line_3+' '+inData.Ship_To_Address_Pincode;
                        //   inv.order_number__c= inData.Ship_To_Address_Line_1;
                        
                        invList.add(inv);
                    }
                    
                    //invoice Items
                    invoice_item__c invIt= new invoice_item__c();
                    invIt.EID__c=inData.Invoice_No+ inData.Item_Code;
                    invIt.Item_Code__c= inData.Item_Code;
                    invIt.uom__c= inData.Item_Base_UOM;
                    invIt.HSN_Code__c= inData.HSN_Code;
                    if(inData.Invoice_Date!=null){
                        list<String> lstSplitDate = inData.Invoice_Date.split('/');
                        invIt.Invoice_Date__c= date.newinstance(Integer.valueOf(lstSplitDate[2]), Integer.valueOf(lstSplitDate[1]), Integer.valueOf(lstSplitDate[0]));
                    }
                    invIt.Item_Group__c= inData.Item_Group;
                    invIt.Invoice_No__c= inData.Invoice_No;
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
                
                
            } 
            
            
            return invList;
        } else {
            return invLineList;
        }
        
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> records) { 
         system.debug('records size before the itr '+records.size());
        if (!isProcessingListB) {
            List<invoice__c> currentBatch = (List<invoice__c>)records;
            for (invoice__c objA : currentBatch) {
                system.debug('records size false '+records.size());
                List<Apex_Log__c> logList = new List<Apex_Log__c>();
                List<Database.upsertResult> results = new  List<Database.upsertResult>();
                Schema.SObjectField externalId = invoice__c.Fields.Invoice_No__c;
                List<invoice__c> prdList = new List<invoice__c>();
                results= Database.upsert(records,externalId, false);
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    if(results[index].isSuccess()) {
                        
                    }else {
                        for(Database.Error error : results[index].getErrors()) {
                            Apex_Log__c erlog = new Apex_Log__c();
                            erlog.status__c='FAILED';
                            erlog.request_type__c='UPSERT:Invoice upsert from Invoice master api';
                            erlog.response__c='Invoice Error Status : ' + error.getStatusCode() + ' : ' + 'Invoice Error Fields : ' + error.getFields();
                            erlog.error_message__c='Invoice Error Status : ' + error.getStatusCode();
                            logList.add(erlog); 
                            System.debug('Invoice Error Status : ' + error.getStatusCode() + ' : ' + 'Invoice Error Fields : ' + error.getFields());
                        }
                    }
                }
                
                system.debug(logList.size()) ;
                insert logList;
            }
        } else {
            List<invoice_item__c> currentBatch = (List<invoice_item__c>)records;
            for (invoice_item__c objB : currentBatch) {
                system.debug('records size '+records.size());
                List<Apex_Log__c> logList = new List<Apex_Log__c>();
                List<Database.upsertResult> results = new  List<Database.upsertResult>();
                Schema.SObjectField externalId1 = invoice_item__c.Fields.EID__c;
                List<invoice_item__c> InItList = new List<invoice_item__c>();
                results= Database.upsert(records,externalId1, false);
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    if(results[index].isSuccess()) {
                        
                    }else {
                        for(Database.Error error : results[index].getErrors()) {
                            Apex_Log__c erlog = new Apex_Log__c();
                            erlog.status__c='FAILED';
                            erlog.request_type__c='UPSERT:Invoice invoice_item from Invoice master api';
                            erlog.response__c='invoice_item Error Status : ' + error.getStatusCode() + ' : ' + 'invoice_item Error Fields : ' + error.getFields();
                            erlog.error_message__c='invoice_item Error Status : ' + error.getStatusCode();
                            logList.add(erlog); 
                            System.debug('invoice_item Error Status : ' + error.getStatusCode() + ' : ' + 'invoice_item Error Fields : ' + error.getFields());
                        }
                    }
                }
                
                system.debug(logList.size()) ;
                insert logList;
            }
        }
        
        if (records.size() == 0 && isProcessingListB==false) {
            isProcessingListB = true;
        }
        
        
    }
    
    
    global void finish(Database.BatchableContext BC){  
        if (isProcessingListB) {
            isProcessingListB = true;
            Database.executeBatch(this,2000);
        } else {
            // Both lists have been processed
            
            
            AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,
                              TotalJobItems, CreatedBy.Email
                              FROM AsyncApexJob WHERE Id =
                              :BC.getJobId()];
            // Send an email to the Apex job's submitter notifying of job completion.
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {a.CreatedBy.Email};
                mail.setToAddresses(toAddresses);
            mail.setSubject('Invoice Batch' + a.Status);
            mail.setPlainTextBody
                ('The batch Apex job processed ' + a.TotalJobItems +
                 ' batches with '+ a.NumberOfErrors + ' failures.');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }  
    }
}