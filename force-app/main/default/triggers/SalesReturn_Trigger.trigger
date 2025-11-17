trigger SalesReturn_Trigger on Sales_Return__c (before insert, before update) {
   if(Trigger.isbefore){   
 
        if(Trigger.isInsert){
            Map<string,Invoice__c> invMap = new Map<string,Invoice__c> ();
            list<string> invNoList= new list<string>();
            
            for(Sales_Return__c sr : Trigger.new){
                invNoList.add(sr.INvoice_No__c);                 
            } 
            for(Invoice__c a: [SELECT Id,Invoice_No__c,ownerId FROM Invoice__c where id IN:invNoList]){
                invMap.put(a.Invoice_No__c,a);
            }  
            
            for(Sales_Return__c sr : Trigger.new){
                if(sr.Invoice_No__c !=null && invMap.containskey(sr.Invoice_No__c)){
                    sr.Invoice__c =  invMap.get(sr.Invoice_No__c).Id;
                    sr.ownerId =  invMap.get(sr.Invoice_No__c).ownerId;
                } 
             }
            
        }
        if(Trigger.isUpdate){
            Map<string,Id> invMap = new Map<string,Id> ();
            list<string> invNoList= new list<string>();
            for(Sales_Return__c sr : Trigger.new){
                if(sr.INvoice_No__c!= Trigger.oldmap.get(sr.Id).INvoice_No__c && sr.INvoice_No__c !=null){
                    invNoList.add(sr.INvoice_No__c);       
                }
            } 
            for(Invoice__c a: [SELECT Id,Invoice_No__c FROM Invoice__c where id IN:invNoList]){
                invMap.put(a.Invoice_No__c,a.Id);
            } 
            
            
            for(Sales_Return__c sr : Trigger.new){
                 if(sr.INvoice_No__c!= Trigger.oldmap.get(sr.Id).INvoice_No__c && sr.INvoice_No__c !=null && invMap.containskey(sr.INvoice_No__c)){
                     sr.Invoice__c = invMap.get(sr.INvoice_No__c);
                }
    
            } 
        }

    }
   
}