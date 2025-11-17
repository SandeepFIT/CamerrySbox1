trigger TargetLogicTrigger on Target_Logic__c (before insert,before update) {

    for(Target_Logic__c tl:trigger.new){
        
        String query = '';
        query = 'SELECT ' + tl.Formula__c + '('+ tl.Field__c + ') FROM ' + tl.Object__c;
     
      
        if((tl.Target_Type__c == 'Category Sales' || tl.Target_Type__c == 'Category Sales Quantity') && tl.Product_Category__c != null){
            query += ' WHERE Product__r.Product_Category1__c = \'' + tl.Product_Category__c + '\'';
        }
        if(tl.Target_Type__c == 'Number of Accounts Created'){
            if(tl.Account_Type__c != null){
                query += ' WHERE Customer_Type__c = \'' + tl.Account_Type__c + '\'';
            }
        }


      
        tl.SOQL_Query__c = query;
    }
}