trigger payment_Trigger on Payment__c (before insert) {
    Map<string,Id> accMap = new Map<string,Id> ();
    Map<string,Id> InMap = new Map<string,Id> ();
    list<string> InList = new list<string>  ();
    list<string> acList = new list<string>  ();
    
    for(Payment__c pay : Trigger.new){
        InList.add(pay.DocRefNo__c);
        acList.add(pay.Account_Code__c);
    }
    
    for(account a: [SELECT Id,Customer_Code__c FROM account where Customer_Code__c IN:acList]){
        accMap.put(a.Customer_Code__c,a.Id);
    } 
     for(Invoice__c a: [SELECT Id,Invoice_No__c FROM Invoice__c where Invoice_No__c IN:InList]){
        InMap.put(a.Invoice_No__c,a.Id);
    } 
    
    for(Payment__c pay : Trigger.new){
        if(pay.Account_Code__c !=null && accMap.containskey(pay.Account_Code__c)){
            pay.customer__c =  accMap.get(pay.Account_Code__c);
        }
        if(pay.DocRefNo__c !=null && InMap.containskey(pay.DocRefNo__c)){
            pay.Invoice__c =  InMap.get(pay.DocRefNo__c);
        }
    }
    
}