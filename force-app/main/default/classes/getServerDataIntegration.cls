@RestResource(urlMapping='/serverdata/*')
global class getServerDataIntegration {
    @HttpPost
    global static  List<responseData>  doPost(){
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String databox = req.requestBody.toString();
        String objectName = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        system.debug(objectName);
        Map<String, Object> cObjMap = (Map<String,  Object>) JSON.deserializeUntyped(databox);
        system.debug(cObjMap);
        
        
      //  Map<String, Object> cObjMap2 = (Map<String,  Object>) cObjMap.get('Outstanding');
        //system.debug(cObjMap2);
        List<Database.upsertResult> results = new  List<Database.upsertResult>();
        List<responseData> response = new List<responseData>();
        if(objectName=='Outstanding'){
            
            List<OutData> AccWrap = (List<OutData>)JSON.deserialize(JSON.serialize(cObjMap.get('Outstanding')), List<OutData>.class);
            List<Account> AccList= new  List<Account>();
            for(OutData obj : AccWrap){
                Account Ao = new Account();
                Ao.Customer_Code__c=obj.partyCode;
                Ao.Outstanding__c = obj.outstandingAmount;
                AccList.add(Ao);
            }
            
            system.debug('Account'+AccList);
            try {
                Schema.SObjectField externalId = Account.Fields.Customer_Code__c;
                results= Database.upsert(AccList,externalId, false);
                // iterate over the list of returned results
                for(Integer index = 0, size = results.size(); index < size; index++) {
                    responseData rs = new responseData();
                    rs.ServerId = string.valueof(AccList[index].Customer_Code__c);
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
                   
        }    
         return response;    
    }
    global class responseData{
        string salesforceId;
        string ServerId;
        string status;
        string errorMessage;
    }
    global class OutData{              
        Public string partyCode;
        Public decimal outstandingAmount;
    }
}