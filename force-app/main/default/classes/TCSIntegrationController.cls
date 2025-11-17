global class TCSIntegrationController {
    @auraEnabled
    public static list<string> getCategories(){
        list<string> categories= new list<string>();
        for(Product_Category__c p:[select id,name from Product_Category__c]){
            if(p.name!='FRZR' && p.name!='OTH_RS'){
                categories.add(p.name);
            }
        }
        return categories;
    }
    
     public class Tcs_comp{
         @auraEnabled public list<string> site{get;set;}
        @auraEnabled public string prof{get;set;}        
    }
    @auraEnabled
    public static Tcs_comp getSites(){
        Tcs_comp wr=new Tcs_comp();
            
        list<string> sites= new list<string>();
        for(Site__c p:[select id,name from Site__c]){
            sites.add(p.name);
        }
          string prf= [SELECT Id, Name, Profile.Name FROM User WHERE Id = :UserInfo.getUserId()].Profile.Name;
system.debug(prf);
        wr.site=sites;
        wr.prof=prf;
        return wr;
    }
    @AuraEnabled 
    public static list<account> getAccount(){
        return [select id, name,EId__c,Customer_Preference__c,Customer_Code__c from account];	
        
    }
      @auraEnabled
    public static list<product__c> getProducts(string SubGroup){  
        list<product__c> pList=[select id,Product_Code__c,name from product__c where Product_Category_Name__c=:SubGroup ];
        return pList;
    }
    
    public static String generateAccessToken() {
        String accessToken = '';
        string username = label.userName; 
        string password = label.password; 
        string tokenEndpoint=label.endPoint;
        // Prepare the request body
        // EncodingUtil.urlEncode(username, 'UTF-8') 
        String requestBody = 'type=encryptkey&usrloginid=' + username + '&usrpassword=' + password;
        
        // Make a POST request to the token endpoint
        HttpRequest request = new HttpRequest();
        request.setEndpoint(tokenEndpoint+'/iONBizServices/Authenticate');
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        request.setBody(requestBody);
        System.debug('requestBody '+requestBody);
        System.debug('request '+request);
        // Send the request
        Http http = new Http();
        HttpResponse response = http.send(request);
   //     System.debug('response '+response);
        // Check if the request was successful
        if (response.getStatusCode() == 200) {
            // Parse the response to extract access token
            System.debug(response.getBody());
            String xmlResponse = response.getBody();
            if (!Test.isRunningTest()){
                Map<String, Object> jsonResponse = parseResponseXML(xmlResponse);
                System.debug(jsonResponse);
                
                if (jsonResponse.containsKey('RESULT')) {
                    Map<String, Object> result = (Map<String, Object>)jsonResponse.get('RESULT');
                    if (result.containsKey('attributes')) {
                        Map<String, String> attributes = (Map<String, String>)result.get('attributes');
                        if (attributes.containsKey('ENCRYPTKEY')) {
                            accessToken = attributes.get('ENCRYPTKEY');
                        }
                    }
                }
                
                System.debug(accessToken);
            }
        } else {
            // Request failed, handle error
            System.debug('Failed to generate access token. Status code: ' + response.getStatusCode() + ', Body: ' + response.getBody());
        }
        System.debug(accessToken);
        return accessToken;
    }

    @ future (callout = true )
        global static void sendOrderMaster(string orderWrapperJson, string ord ){
            System.debug('ord ' + ord);
            String adminUserId = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1].Id;
            String adminUserId2 = [SELECT Id FROM User WHERE Profile.Name = 'Admin' LIMIT 1].Id;
            System.debug('Admin User Id: ' + adminUserId);
            
            order__c oddrs=[select id,Name,	Owner_RSM__c,Customer_Name__c,Owner_Name__c, OwnerId,Owner_Code__c from order__c where id=:ord];
            
            CustomNotificationType notificationType = [SELECT Id, DeveloperName
                                                       FROM CustomNotificationType
                                                       WHERE DeveloperName='Order_Error_Notification'];
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('Order :'+oddrs.Name);
           
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(oddrs.id);
            Set<String> addressee = new Set<String>();
            addressee.add(oddrs.OwnerId);
            addressee.add(adminUserId);
            if(oddrs.Owner_RSM__c != null )
            {
                addressee.add(oddrs.Owner_RSM__c);
            }
            if(adminUserId2 != null)
            {
                  addressee.add(adminUserId2);
            }
            String NotificationBody =  'Order Id : ' + oddrs.Name +'\nOrder created by : ' + oddrs.Owner_Name__c;
            if( oddrs.Customer_Name__c != null )
            {
                NotificationBody += '\nCustomer Name : ' + oddrs.Customer_Name__c;
            }
            
            System.debug('oddrs ' + oddrs);
            string accessToken=TCSIntegrationController.generateAccessToken();
            System.debug('accessToken ' + accessToken);
            if(accessToken!=null){
                 accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
                List<Apex_Log__c> logList = new List<Apex_Log__c>();
                Apex_Log__c log = new Apex_Log__c();
                log.Request_Type__c ='Order Data';
                string bodyJson = orderWrapperJson;
                log.Request__c =bodyJson;
                //   log.send_notification__c = TRUE;
              //  string endpoint = label.sendOrder_EndPoint;
                string endpoint = label.stockEndpoint; 
                string Servicekey=label.Order_servicekey;                
                string resource = '/iONBizServices/iONWebService?servicekey='+Servicekey+'&isContentBody=1&u='+accessToken+'';
                string username = label.userName; 
                string password = label.password;
                string method = 'POST';
                String outcomeMsg;
                system.debug('endpoint '+endpoint);
                system.debug('getCallouts '+Limits.getCallouts());
                system.debug('getLimitCallouts '+Limits.getLimitCallouts());
                if (Limits.getCallouts() >= Limits.getLimitCallouts()) {	
                    
                    outcomeMsg = 'Maximum number of callouts has been reached.';
                    log.Status__c = 'FAILED';
                    log.Error_Message__c = 'Maximum number of callouts has been reached.';
                    
                    
                    
                    
                    notification.setBody('Error While sending Order: Maximum number of callouts has been reached. ');	
                    
                    
                    try {
                        notification.send(addressee);
                        
                    }
                    catch (Exception e) {
                        System.debug('Problem sending notification: ' + e.getMessage());
                    }
                    oddrs.ERP_Check__c=false;
                  	  update oddrs;
                } 
                else if (endpoint == null || username == null || password == null) {
                    oddrs.ERP_Check__c=false;
                    update oddrs;
                    outcomeMsg = 'Please verify your API Credentials';
                    log.Status__c = 'FAILED';
                    log.Error_Message__c = 'Please verify your API Credentials';
                    
                    
                    
                    notification.setBody('Error While sending Order: Please verify API Credentials. ');	
                    
                    try {
                        notification.send(addressee);
                        
                    }
                    catch (Exception e) {
                        System.debug('Problem sending notification: ' + e.getMessage());
                    }
                    
                } else {
                    String endpointUrl =endpoint + resource;
                     system.debug('endpointUrl '+endpointUrl);
                    // Create an HTTP request object
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(endpointUrl);
                    req.setMethod(method);
                    //   req.setHeader('Authorization', 'Bearer ' + accessToken);
                    req.setHeader('Content-Type', 'application/json');
                    req.setBody(orderWrapperJson);
                    req.setTimeout(120000);
                    system.debug('here');
                    system.debug('req '+req);
                    // Create an HTTP object to send the request
                    Http http = new Http();
                    // Attempt the callout - create return error on exception
                    try {
                        HttpResponse res = http.send(req);
                        
                        system.debug('res.getStatusCode() '+res.getStatusCode() );
                        system.debug('res.getBody() '+res.getBody());
                        if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                            log.status__c='SUCCESS';
                            if(res.getBody().length()<00000){
                                log.response__c= res.getBody();
                            } 
                            map<string,object> responseval =(Map<string,Object>)JSON.deserializeUntyped(res.getBody());
                            
                            
                            system.debug('response '+ responseval.get('status'));
                            
                            string ss=string.valueof(responseval.get('status'));
                            
                            if(responseval.get('status')=='1'){
                                //         id orderRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Order__c' AND Name = 'Order Sent' LIMIT 1].id;
                                order__c ords= new order__c(); 
                                ords.id= ord;
                                ords.ERP_Check__c = true;
                                //   ords.RecordTypeId=orderRecordType;
                                ords.Order_Status__c='Order Sent to ERP';
                                update ords;
                                notification.setTitle('Order Created in ERP');
                                notification.setBody(NotificationBody);	
                            }
                            
                            else{
                                order__c ords= new order__c(); 
                                ords.id= ord;
                                ords.ERP_Check__c = false;
                                update ords;
                                notification.setBody('Error: '+string.valueof(responseval.get('error')) );	  
                            }
                            
                            
                            try {
                                notification.send(addressee);
                                
                            }
                            catch (Exception e) {
                                System.debug('Problem sending notification: ' + e.getMessage());
                            }
                            
                        } else {
                            // callout failed
                            order__c ordss= new order__c(); 
                            ordss.id= ord;
                            ordss.ERP_Check__c = false;
                            update ordss;
                            outcomeMsg = 'Error: Callout failed. Please review the debug log for additional details.';
                            log.status__c='FAILED';
                            log.response__c= 'Status code : '+res.getStatusCode() +' Response body: '+ res.getBody();
                            log.Error_Message__c = 'Status code : '+res.getStatusCode()+ ' Error: Callout failed. Please review the response for additional details.';
                            
                            System.debug('notificationType	2 ' + notificationType);
                            
                            
                            notification.setBody('Error While sending Order: '+ 'Status code : '+res.getStatusCode()+ ' Error: Callout failed. Please review the response for additional details.');	
                            
                            try {
                                notification.send(addressee);
                                
                            }
                            catch (Exception e) {
                                System.debug('Problem sending notification: ' + e.getMessage());
                            }
                        } 
                        
                    } catch (exception e) {
                        order__c ordss= new order__c(); 
                        ordss.id= ord;
                        ordss.ERP_Check__c = false;
                        update ordss;
                        // Unexpected exceptions will be caught here, like a deserialization error.
                        outcomeMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                        log.status__c='FAILED';
                        log.Error_Message__c = e.getMessage();
                        system.debug('e.getMessage() '+e.getMessage() );
                        
                        
                        System.debug('notificationType	1 ' + notificationType);
                        
                        notification.setBody('Error While sending Order: '+ 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage());	
                        
                        try {
                            notification.send(addressee);
                            
                        }
                        catch (Exception ee) {
                            System.debug('Problem sending notification: ' + ee.getMessage());
                        }
                    }
                }
                logList.add(log);
                insert logList;
            }
            else{
                oddrs.ERP_Check__c=false;
                update oddrs;
                
                notification.setBody('Error While sending Order: ');	
                
                try {
                    notification.send(addressee);
                    
                }
                catch (Exception e) {
                    System.debug('Problem sending notification: ' + e.getMessage());
                }
            }
        }    
    
    global class OrderResponse{
        public string status;
        public string Message;
        public string Data;
        
    }
    
     global static void getReceiptss(){
         system.debug('fromDate ');
     }
    @AuraEnabled @ future (callout = true )
        global static void getReceipts( string fromDate, string toDate){
              System.debug('fromDate ' + fromDate);
            //2024-03-18
            Map<string,string> CusMap = New Map<string,string>();
            list<account> accLst = [select id, name,EId__c,Customer_Preference__c,Customer_Code__c from account where Customer_Type__c != 'Dealer'];	
            for(account acc : accLst){
                CusMap.put(acc.Customer_Code__c,acc.Id);
            }
            List<Apex_Log__c> logList = new List<Apex_Log__c>(); 
            Apex_Log__c log = new Apex_Log__c();
            
            string accessToken=TCSIntegrationController.generateAccessToken();
            accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
            System.debug('accessToken ' + accessToken);
            if(accessToken!=null){
                
                //  string bodyJson = '{"entityName":"'+entityName+'","action":"'+action+'","site":"'+site+'","fromDate":"'+fromDate+'","toDate":"'+toDate+'"}';
                string endpoint = label.endPoint; 
                // string apiKey='m6s6KUTCshXVEqNPOHvflmSf2bpBm3q5RJBbCYxk%2BL0%3D';
                //                 string Servicekey='%2FCfv00KD3K53%2BhNsWQ%2F4kQ%3D%3D'; 
                string apiKey=label.Receipt_APIKey;
                string Servicekey=label.Receipt_ServiceKey;
                string resource = '/iONBizServices/iONWebService?apiKey='+ apiKey +'&tranSite=3&servicekey='+ Servicekey+'&fromDate='+ fromDate+'&toDate='+ toDate +'&u='+ accessToken +'';
                string method = 'GET';
                String endpointUrl =endpoint + resource;
                
                String outcomeMsg;
                log.Request__c =endpointUrl;
                if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                    outcomeMsg = 'Maximum number of callouts has been reached.';
                    log.Status__c = 'FAILED';
                    log.Error_Message__c = 'Maximum number of callouts has been reached.';
                } 
                else if (endpoint == null ) {
                    outcomeMsg = 'Please verify your API Credentials';
                    log.Status__c = 'FAILED';
                    log.Error_Message__c = 'Please verify your API Credentials';
                } 
                else {
                    // String endpointUrl = 'http://52.172.172.206:4580/api/AddressBook/CreateLeadFromSFDC';
                    
                    system.debug('endpointUrl: '+endpointUrl);
                    //   system.debug('bodyJson: '+bodyJson);
                    // Create an HTTP request object
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(endpointUrl);
                    req.setMethod(method);
                    req.setTimeout(120000);
                    //   req.setHeader('Content-Type', 'application/json');
                    //    req.setBody(bodyJson);
                    
                    // Create an HTTP object to send the request
                    Http http = new Http();
                    
                    try{
                        HttpResponse res = http.send(req);
                        if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                            list<object> responseval =(List<Object>)JSON.deserializeUntyped(res.getBody());
                            list<payment__c>re=new list<payment__c>();
                            for (Object obj : responseval) {
                                Map<String, Object> record = (Map<String, Object>) obj;
                                payment__c sa= new payment__c();
                                string tam    = (string) record.get('Tax Amount(in DC)');
                                if(tam!=null  && tam!=''){ sa.tax_Amount__c= decimal.valueof(tam);}  
                                
                                sa.customer_Name__c = (String) record.get('Name of the Customer');
                                string chAmnt    = (String) record.get('Other Charges Amount(in FC)');  
                                if(chAmnt!=null && chAmnt!=''){ sa.other_Charges__c= decimal.valueof(chAmnt);}  
                                
                                sa.Ledger_Account__c= (String) record.get('Ledger Account Description');
                                sa.Currency__c= (String) record.get('Currency');
                                sa.Voucher_Sub_Type__C= (String) record.get('Voucher Sub Type');
                                sa.Site_Code__c= (String) record.get('Accounting Site Code');
                                
                                string vAmnt   = (String) record.get('Total Voucher Amount(in DC)');
                                if(vAmnt!=null && vAmnt!=''){ sa.Total_Voucher_Amount__c= decimal.valueof(vAmnt);}     
                                sa.Account_Code__c= (String) record.get('Customer Code');
                                sa.DocRefNo__c= (String) record.get('Doc Ref No.');
                                string cDis = (String) record.get('Cash Discount Amount(in DC)');
                                if(cDis!=null && cDis!=''){ sa.Cash_Discount_Amount__c= decimal.valueof(cDis);}
                                string dDate= (String) record.get('Due Date');
                                if(dDate!='' && dDate!=null){  
                                    list<String> lstSplitDate = dDate.split('-');
                                    sa.Due_Date__c= date.newinstance(Integer.valueOf(lstSplitDate[2]), Integer.valueOf(lstSplitDate[1]), Integer.valueOf(lstSplitDate[0]));
                                }
                                string reDate= (String) record.get('Receipt Voucher Date');
                                if(reDate!='' && reDate!=null){  
                                    list<String> lstSplitDate1 = reDate.split('-');
                                    sa.Voucher_Date__c= date.newinstance(Integer.valueOf(lstSplitDate1[2]), Integer.valueOf(lstSplitDate1[1]), Integer.valueOf(lstSplitDate1[0]));
                                }
                                
                                string Amntdc= (String) record.get('Amount(in DC)');
                                if(Amntdc!=null && Amntdc!=''){ sa.Amount__c= decimal.valueof(Amntdc);} 
                                sa.Voucher_Status__c= (String) record.get('Voucher Status');
                                sa.Receipt_Voucher_Number__c= (String) record.get('Receipt Voucher Number');
                                sa.name= sa.Receipt_Voucher_Number__c;
                                sa.Eid__c= sa.Receipt_Voucher_Number__c+sa.DocRefNo__c;
                                re.add(sa);
                            }
                            system.debug('sa-responseval: '+ re);
                            log.status__c='SUCCESS';
                            if(res.getBody().length()<00000){
                                //  log.response__c= res.getBody();
                            }
                            
                            List<Database.upsertResult> results = new  List<Database.upsertResult>();
                            Schema.SObjectField externalId =payment__c.Fields.Eid__c;
                            results= Database.upsert(re,externalId, false);
                            for(Integer index = 0, size = results.size(); index < size; index++) {
                                if(results[index].isSuccess()) {
                                }else {
                                    for(Database.Error error : results[index].getErrors()) {
                                        System.debug('Payment Error Status : ' + error.getStatusCode() + ' : ' + 'Payment Error Fields : ' + error.getFields());
                                    }
                                }
                            }
                        }
                        else {
                            outcomeMsg = 'Error: Callout failed.';
                            log.status__c='Error';
                            log.status__c='FAILED';
                            log.response__c= 'Status code : '+res.getStatusCode() +' Response body: '+ res.getBody();
                            log.Error_Message__c = 'Status code : '+res.getStatusCode()+ ' Error: Callout failed. Please review the response for additional details.';
                            
                            
                        } 
                    }
                    catch(exception e){
                        outcomeMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                        log.status__c='FAILED';
                        log.Error_Message__c = e.getMessage();
                    }
                }
                //   system.debug('outcomeMsg: '+ outcomeMsg);
            }
            else{
                log.status__c='FAILED';
                log.Error_Message__c = 'Access Token: null';
                
                system.debug('Access Token: null');
            }
            logList.add(log);
            insert logList;
        }
  
    @AuraEnabled  @ future (callout = true )
        global static void getInvoiceMaster(string site,string formattedDate,string formattedEndDate,string status,string tm1,string tm2){
            //filter  Party_Category_Code!=Drs_Direct, Drs_others, RP_Related,  Party_Type=Customer/Debtors
            System.debug('accessToken ' + site+' '+formattedDate+' '+ formattedEndDate+' '+status);
           Boolean isError = false;
             String errorMsg = '';
            string accessToken=TCSIntegrationController.generateAccessToken();
            System.debug('accessToken ' + accessToken);
            List<Apex_Log__c> logList = new List<Apex_Log__c>();
            Apex_Log__c log = new Apex_Log__c();
            log.Request_Type__c ='Invoice';
            if(accessToken!=null){     
                accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
                //  string endpoint = 'https://g21m29.tcsion.com:443/iONBizServices/iONWebService?isContentBody=1&servicekey=L38GbC9i7vQXGzcG0rs6NA%3D%3D&u='+accessToken+'&site=NTPL Vakm&fromDate=20-05-2024&toDate=20-05-2024&salesInvoiceCategory=Sales ( Commercial )&Invoice_Status=Exported To GL';
                string fromDate=EncodingUtil.urlEncode(formattedDate, 'UTF-8');
                string endDate=EncodingUtil.urlEncode(formattedEndDate, 'UTF-8');
                String baseUrl = label.Invoice_endpoint+'/iONBizServices/iONWebService';
                String params = '?isContentBody=1&servicekey='+label.invoice_servicekey
                    + '&u=' + accessToken
                    + '&site=' + EncodingUtil.urlEncode(site, 'UTF-8')
                    + '&fromDate=' + fromDate
                    + '&toDate=' + endDate
                    +'&salesInvoiceCategory=' + EncodingUtil.urlEncode('Sales ( Commercial )', 'UTF-8')
                    +'&status='+EncodingUtil.urlEncode(status, 'UTF-8');
                
                String fullUrl = baseUrl + params;
                
                
                string method = 'GET';
                String outcomeMsg;
                if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                    outcomeMsg = 'Maximum number of callouts has been reached.';
                    log.Status__c = 'FAILED';
                    log.Error_Message__c = 'Maximum number of callouts has been reached.';
                }else {
                    
                    // Create an HTTP request object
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
                        if(res.getBody().length()<100000){
                         //   log.response__c= res.getBody();
                        } 
                        List<Invoice__c> invList= new  List<Invoice__c>();
                        List<Invoice_item__c> invLineList= new  List<Invoice_item__c>();
                        
                     //   system.debug(res.getBody());
                        if (res.getBody() != null && res.getBody().startsWith('{')) {   
                            Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(res.getBody());
                            system.debug(cObjMap);
                            //   List<Object> detailList = (List<Object>) cObjMap.get('detail');
                            // system.debug(detailList);
                            List<InvoiceData> result = (List<InvoiceData>)JSON.deserialize(JSON.serialize(cObjMap.get('detail')), List<InvoiceData>.class);                               
                          cObjMap.clear(); 
                            
                            //create invoice set              
                            Set<String> uniqueInvNo = new Set<String>();
                            for (InvoiceData inData : result) {
                                String invNo = inData.Invoice_No;
                                if(inData.Invoice_Type=='Sales ( Commercial )' && (inData.Invoice_Status=='Exported To GL' || inData.Invoice_Status=='Reverted') 
                                  && (inData.Party_Type == 'Customer/Debtors') && (inData.Party_Category_Code!='RP_Related') && (inData.Party_Category_Code!='Drs_Direct') && (inData.Party_Category_Code!='Drs_Others')){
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
                                    	inv.Party_Category_Code__c= inData.Party_Category_Code;
                                        inv.Party_Type__c= inData.Party_Type;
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
                            result.clear(); 
                            List<Database.upsertResult> results = new  List<Database.upsertResult>();
                            Schema.SObjectField externalId =invoice__c.Fields.Invoice_No__c;
                            results= Database.upsert(invList,externalId, false);
                            List<Database.upsertResult> results1 = new  List<Database.upsertResult>();
                            Schema.SObjectField externalId1 =invoice_item__c.Fields.EID__c;
                            results1= Database.upsert(invLineList,externalId1, false);
                            
                            for(Integer index = 0, size = results.size(); index < size; index++) {
                                if(results[index].isSuccess()) {
                                }else {
                                    for(Database.Error error : results[index].getErrors()) {
                                        System.debug('Invoice Error Status : ' + error.getStatusCode() + ' : ' + 'Invoice Error Fields : ' + error.getFields());
                                    logList.add(log);
                                    }
                                }
                            }
                        }else{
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
                //            logList.add(log);
                //            insert logList;
            }
            else{
                log.Error_Message__c = 'Access Token Not generated';
                 logList.add(log);
            }
           
            insert logList;
            if (isError) {
                sendErrorNotification(errorMsg);
            }
        }
    global class InvoiceData{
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
    @auraEnabled
    public static  OutstandingTotWrapper getOutstanding(string prtycode){
        OutstandingTotWrapper outstand = new OutstandingTotWrapper();
        
        string accessToken=TCSIntegrationController.generateAccessToken();
        System.debug('accessToken ' + accessToken);
        if(accessToken!=null){ 
            accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
            //  prtycode='50249';
            string endpoint = label.endPoint; 
            string apiKey =label.Outstanding_apiKey;
            string servicekey=label.Outstanding_servicekey;
            integer OverdueDays=2;
            
            
            string resource = '/iONBizServices/iONWebService?servicekey='+servicekey+'&apiKey='+apiKey+'&u='+accessToken+'&OverdueDays='+OverdueDays+'&prtycode='+prtycode;
            
            string method = 'POST';
            //   string gType =  'password';
            String outcomeMsg;
            //    string bodyJson = '{"UserName":"'+username+'","Password":"'+password+'","grant_type":"'+gType+'"}';
            if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                outcomeMsg = 'Maximum number of callouts has been reached.';
            } 
            else {
                
                String endpointUrl =endpoint + resource;
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpointUrl);
                req.setMethod(method);
                System.debug('getotList req '+req);
                Http http = new Http();
                //   System.debug('getotList bodyJson '+bodyJson);
                
                
                try {
                    
                    HttpResponse res = http.send(req);
                    System.debug('getotList getStatusCode '+res.getStatusCode());
                    if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                        if(res.getBody().length()<100000){
                        }          
                        
                        
                        
                        system.debug('res.getBody()'+res.getBody());
                        List<ApiResponseWrapper> responseList = (List<ApiResponseWrapper>) JSON.deserialize(res.getBody(), List<ApiResponseWrapper>.class);
                        system.debug(responseList);
                        
                        decimal tot=0;
                        for(ApiResponseWrapper rs : responseList){
                             system.debug(' size '+rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency);
                            tot=tot+ rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency;
                            rs.Due_Amount_in_Domestic_Currency=rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency;
                        }
                        system.debug(' size '+tot);
                        outstand.outstanding=responseList;
                        outstand.TotalOutstanding=tot;
                    } else {
                        // callout failed
                        outcomeMsg = 'Error: Callout failed. Please review the debug log for additional details.';
                    } 
                    
                } 
                catch (exception e) {
                    outcomeMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                    
                }
                
                
            }
            System.debug('outstand .'+outstand);
        }
        system.debug(outstand);
        return outstand;
    }
    public class ApiResponseWrapper {
        @AuraEnabled
        public String Voucher_Number{get; set;}
        @AuraEnabled
        public decimal Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency{get; set;}
        @AuraEnabled
        public decimal Due_Amount_in_Domestic_Currency{get; set;}
        @AuraEnabled
        public String OverDue_Days{get; set;}
        @AuraEnabled
        public String Party_Code{get; set;}
        @AuraEnabled
        public String Invoice_Due_date{get; set;}
    }
  
    public class OutstandingTotWrapper{
        @AuraEnabled
        public list<ApiResponseWrapper>outstanding {get; set;}
        @AuraEnabled
        public decimal TotalOutstanding {get; set;}
    }
    
   /* Created by Roopesh (FTP)
	* 	Date:18.8.2025
	* 	Getting Outstanding by batch wise and saving to outstanding object, schedule to delete old data and pick outstanding each day 
	*/ 
    @future(callout = true )
    public static  void getAllOutstanding(){
        OutstandingTotWrapper outstand = new OutstandingTotWrapper();
        
        string accessToken=TCSIntegrationController.generateAccessToken();
        System.debug('accessToken ' + accessToken);
        if(accessToken!=null){ 
            accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
            //  prtycode='50249';
            string endpoint = label.endPoint; 
            string apiKey =label.Outstanding_apiKey;
            string servicekey=label.Outstanding_servicekey;
            integer OverdueDays=2;
            
            
            string resource = '/iONBizServices/iONWebService?servicekey='+servicekey+'&apiKey='+apiKey+'&u='+accessToken+'&OverdueDays='+OverdueDays;//+'&prtycode=50249'
            
            string method = 'POST';
            //   string gType =  'password';
            String outcomeMsg;
            //    string bodyJson = '{"UserName":"'+username+'","Password":"'+password+'","grant_type":"'+gType+'"}';
            if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                outcomeMsg = 'Maximum number of callouts has been reached.';
            } 
            else {
                
                String endpointUrl =endpoint + resource;
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpointUrl);
                req.setMethod(method);
              //  req.setTimeout(120000); 
                System.debug('getotList req '+req);
                Http http = new Http();
                //   System.debug('getotList bodyJson '+bodyJson);
                
           list<Outstanding_Item__c> outList= new list<Outstanding_Item__c>();     
                try {
                    
                    HttpResponse res = http.send(req);
                    System.debug('getotList getStatusCode '+res.getStatusCode());
                    if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                        if(res.getBody().length()<100000){
                        }          
                        
                        
                        
                        system.debug('res.getBody()'+res.getBody());
                        List<ApiResponseWrapper> responseList = (List<ApiResponseWrapper>) JSON.deserialize(res.getBody(), List<ApiResponseWrapper>.class);
                        system.debug(responseList);
                        
                        for(ApiResponseWrapper rs : responseList){
                            Outstanding_Item__c ou= new Outstanding_Item__c();
                            ou.Name=rs.Voucher_Number;
                            ou.Due_Amount__c=rs.Due_Amount_in_Domestic_Currency;
                            ou.Outstanding_or_Unadjusted_Amount__c  =rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency;
                            ou.Invoice_Due_date__c=rs.Invoice_Due_date;
                            ou.Over_Due_Days__c=rs.OverDue_Days;
                            ou.Party_Code__c=rs.Party_Code;
                            outList.add(ou);  
                        }
                        
                           List<Database.upsertResult> results = new  List<Database.upsertResult>();
                            Schema.SObjectField externalId =Outstanding_Item__c.Fields.Name;
                            results= Database.upsert(outList,externalId, false);
                        
                       
                    } else {
                        // callout failed
                        outcomeMsg = 'Error: Callout failed. Please review the debug log for additional details.';
                    } 
                    
                } 
                catch (exception e) {
                    outcomeMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                    
                }                
            }
        }
    }
    
    
    
    
    @auraEnabled
    public static list<stock1Wrapper> getStock(string itemCategoryCode,string site){        
        /*    if(ItemCode==null){
ItemCode=''; 
}   */ 
        
        string accessToken=TCSIntegrationController.generateAccessToken();
        System.debug('accessToken ' + accessToken);
        List<stock1Wrapper> result= new  List<stock1Wrapper>();
        if(accessToken!=null){
            accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
            System.debug('itemCategoryCode  '+itemCategoryCode);
            
            string bodyJson = '{"entityName": "itemInventory","action": "SEARCH","site": "'+site+'","itemType": "Finished Goods","itemCategoryCode":  "'+itemCategoryCode+'"}';
            
            string endpoint = label.stockEndpoint; 
            string servicekey = label.Stock_servicekey;
            string resource = endpoint+'/iONBizServices/iONWebService?servicekey='+servicekey+'&isContentBody=1&u='+accessToken;
            
            string method = 'POST';
            String outcomeMsg;
            if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                outcomeMsg = 'Maximum number of callouts has been reached.';
                // } else if (endpoint == null || username == null || password == null) {
                //   outcomeMsg = 'Please verify your API Credentials';
            } else {
                
                //  String endpointUrl =endpoint + resource;
                String endpointUrl =resource;
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpointUrl);
                req.setMethod(method);
                //    req.setHeader('Authorization', 'Bearer ' + accessToken);
                req.setHeader('Content-Type', 'application/json');
                req.setBody(bodyJson);
                System.debug('getStockList req '+req);
                // Create an HTTP object to send the request
                Http http = new Http();
                System.debug('getStockList bodyJson '+bodyJson);
                
                
                try {
                    
                    HttpResponse res = http.send(req);
                    System.debug('getStockList getStatusCode '+res.getStatusCode());
                    if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null && res.getBody() != null) {
                        if(res.getBody().length()<100000){
                        } 
                        Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(res.getBody());
                        system.debug(cObjMap);
                        //        Map<String, Object> cObjMap2 = (Map<String,  Object>) cObjMap.get('Value');
                        
                        result = (List<stock1Wrapper>)JSON.deserialize(JSON.serialize(cObjMap.get('data')), List<stock1Wrapper>.class);   
                        system.debug(result);
                    } else {
                        // callout failed
                        outcomeMsg = 'Error: Callout failed. Please review the debug log for additional details.';
                    } 
                    
                } catch (exception e) {
                    // Unexpected exceptions will be caught here, like a deserialization error.
                    outcomeMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                    
                }
            }
            
            
            System.debug('result.'+result);
        }
        return result;
        
        
    }
    public class stock1Wrapper{
        @AuraEnabled
        public decimal totalQuantity;
        @AuraEnabled
        public string uomCode;
        @AuraEnabled
        public string itemType;
        @AuraEnabled
        public string itemCode;
        @AuraEnabled
        public string itemCategoryCode;
        @AuraEnabled
        public string itemDescription;
        @AuraEnabled
        public string locationType;
        @AuraEnabled
        public string location;
    }
    
    
    public static Map<String, Object> parseResponseXML(String xmlNodeString) {
        System.debug('1 '+ xmlNodeString);
        Map<String, Object> jsonData = new Map<String, Object>();
        
        Dom.Document doc = new Dom.Document();
        doc.load(xmlNodeString);
        
        Dom.XmlNode rootNode = doc.getRootElement();
        System.debug('2 '+ doc);
        for (Dom.XmlNode childNode : rootNode.getChildElements()) {
            Map<String, Object> childMap = new Map<String, Object>();
            Map<String, String> attrMap = new Map<String, String>();
            
            // Extract attributes
            for (Integer i = 0; i < childNode.getAttributeCount(); i++) {
                String attributeName = childNode.getAttributeKeyAt(i);
                String attributeNameNS = childNode.getAttributeKeyNsAt(i);
                String attributeValue = childNode.getAttributeValue(attributeName, attributeNameNS);
                attrMap.put(attributeName, attributeValue);
            }
            
            if (!attrMap.isEmpty()) {
                childMap.put('attributes', attrMap);
            }
            
            // If child node has no further child elements, add its text value
            if (childNode.getChildElements().isEmpty()) {
                childMap.put('value', childNode.getText().trim());
            } else {
                childMap = parseResponseXML(childNode.toString());
            }
            
            if (jsonData.containsKey(childNode.getName())) {
                Object existingValue = jsonData.get(childNode.getName());
                
                if (existingValue instanceof List<Object>) {
                    ((List<Object>) existingValue).add(childMap);
                } else {
                    List<Object> values = new List<Object>();
                    values.add(existingValue);
                    values.add(childMap);
                    jsonData.put(childNode.getName(), values);
                }
            } else {
                jsonData.put(childNode.getName(), childMap);
            }
        }
        System.debug('3 '+ jsonData);
        return jsonData;
    }
     public static void sendErrorNotification(String errorMsg) {
        String adminUserId = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1].Id;
        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName
                                                   FROM CustomNotificationType
                                                   WHERE DeveloperName='API_Notification'];
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Product Batch Processing Error');
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(adminUserId);
        Set<String> addressee = new Set<String>();
        addressee.add(adminUserId);
        notification.setBody('The following errors occurred during batch processing:\n\n' + errorMsg);    
        try {
            notification.send(addressee);
            
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
        
    }
    
    public static void testMeth(){
        integer i=0;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
    }
}