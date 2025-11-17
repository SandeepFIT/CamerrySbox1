public class OutstandingBulkBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {
    private List<string> AccIds;
    
    public OutstandingBulkBatch(List<string> AccIds) { 
        this.AccIds = AccIds;
    }
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        return Database.getQueryLocator([
            SELECT Id,Outstanding__c,Customer_Code__c
            FROM account 
            WHERE id IN :AccIds and Active__c=true and Customer_Type__c='Distributor'
        ]);
    }
    
    
    // Execute method for the API callout and update logic
    public void execute(Database.BatchableContext bc, List<account> scope) {
        List<account> accList= new  List<account>();  
        
        Boolean isError = false;
        String errorMsg = '';
        
        string accessToken=TCSIntegrationController.generateAccessToken();
        System.debug('accessToken ' + accessToken);
        if(accessToken!=null){  
            accessToken = EncodingUtil.urlEncode(accessToken, 'UTF-8');
            
            //  prtycode='50249';
            string endpoint = label.endPoint; 
            string apiKey =label.Outstanding_apiKey;
            string servicekey=label.Outstanding_servicekey;
            integer OverdueDays=2;
            
            for (account account : scope) { 
                string prtycode=account.Customer_Code__c;
                
                string resource = '/iONBizServices/iONWebService?servicekey='+servicekey+'&apiKey='+apiKey+'&u='+accessToken+'&OverdueDays='+OverdueDays+'&prtycode='+prtycode;
                
                string method = 'POST';
                if (Limits.getCallouts() >= Limits.getLimitCallouts()) {
                    isError=true;
                    errorMsg = 'Maximum number of callouts has been reached.';
                } 
                else {
                    
                    String endpointUrl =endpoint + resource;
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(endpointUrl);
                    req.setMethod(method);
                    System.debug('getotList req '+req);
                    Http http = new Http();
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
                       /*     
                            decimal tot=0;
                            for(ApiResponseWrapper rs : responseList){
                                system.debug(' value '+rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency);
                                tot=tot+ rs.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency;
                            }
                            system.debug(' size '+tot);
                            if(account.Outstanding__c!=tot){
                                account.Outstanding__c=tot;
                                accList.add(account);    
                            }*/
                            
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
                            isError = true; 
                            errorMsg += 'Outstanding Callout failed for Account : ' + account.Customer_Code__c + ' with status: ' + res.getStatusCode() + '\n';
                        } 
                        
                    } 
                    catch (exception e) {
                        isError = true; 
                        errorMsg = 'Error: An exception has been encountered while calling out to Integration:  ' + e.getMessage();
                    }
                } 
            }
        }
        if (!accList.isEmpty()) {
            system.debug('accList'+accList);
            update accList;
        }
        
        if (isError) {
            sendErrorNotification(errorMsg);
        }
    } 
    public void finish(Database.BatchableContext bc) {  
    }
    public void sendErrorNotification(String errorMsg) {
        String adminUserId = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1].Id;
        
        CustomNotificationType notificationType = [SELECT Id, DeveloperName
                                                   FROM CustomNotificationType
                                                   WHERE DeveloperName='API_Notification'];
        Messaging.CustomNotification notification = new Messaging.CustomNotification();  
        notification.setTitle('Outstanding Batch Processing Error');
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

    
}