trigger Invoice_Trigger on Invoice__c (before insert, before update) {
   if(Trigger.isbefore){
        Map<string,Id> userMap = new Map<string,Id> ();
        Map<string,Id> accMap = new Map<string,Id> ();
       Map<string,Id> ordMap = new Map<string,Id> ();
        
        for(user u : [SELECT Id,Employee_Code__c FROM User WHERE isActive=TRUE AND Employee_Code__c!=null]){
            userMap.put(u.Employee_Code__c,u.Id);
        }   
        for(account a: [SELECT Id,Customer_Code__c FROM account]){
            accMap.put(a.Customer_Code__c,a.Id);
        } 
       list<string> ordNoList= new list<string>();
        list<Invoice__c> inTodsUpdate= new list<Invoice__c>();
        list<Invoice__c> inToUpdate= new list<Invoice__c>();
        if(Trigger.isInsert){
            for(Invoice__c inv : Trigger.new){
                 ordNoList.add(inv.Order_Number__c);                 
            } 
            
            for(order__c a: [SELECT Id,name FROM order__c]){
                ordMap.put(a.name,a.Id);
            }
            
            for(Invoice__c inv : Trigger.new){
                if(inv.Owner_Code__c !=null && userMap.containskey(inv.Owner_Code__c)){
                    inv.OwnerId =  userMap.get(inv.Owner_Code__c);
                }
                if(inv.customer_code__c !=null && accMap.containskey(inv.customer_code__c)){
                    inv.store__c =  accMap.get(inv.customer_code__c);
                }
              if(inv.Order_Number__c !=null && ordMap.containskey(inv.Order_Number__c)){
                    inv.order_request__c =  ordMap.get(inv.Order_Number__c);
                }  
             }
            
        }
        if(Trigger.isUpdate){
            for(Invoice__c inv : Trigger.new){
                if(inv.Owner_Code__c!= Trigger.oldmap.get(inv.Id).Owner_Code__c && inv.Owner_Code__c !=null && userMap.containskey(inv.Owner_Code__c)){
                    inv.OwnerId =  userMap.get(inv.Owner_Code__c);
                }
                 if(inv.customer_code__c!= Trigger.oldmap.get(inv.Id).customer_code__c && inv.customer_code__c !=null && accMap.containskey(inv.customer_code__c)){
                     inv.store__c =  accMap.get(inv.customer_code__c);
                }
    
            } 
        }

    }
   
}