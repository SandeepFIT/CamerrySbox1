trigger InvoiceItem_Trigger on Invoice_item__c (before insert, before Update) {
  if(trigger.isBefore){
      map<string,id>prMap= new map<string,id>();
      for(product__c pp:[select id,Product_Code__c from product__c ]){
          prMap.put(pp.Product_Code__c,pp.id);
      }
      if(trigger.isInsert){
          list<string> INCodeList= new  list<string>();
          for(Invoice_item__c so:trigger.new){
              INCodeList.add(so.Invoice_No__c);
          }
          map<string,Invoice__c>SoMap= new map<string,Invoice__c>();
        
          for(Invoice__c ss:[select id,Invoice_No__c,Store__c,ownerId from Invoice__c where Invoice_No__c IN:INCodeList]){
              SoMap.put(ss.Invoice_No__c,ss);
          }
          
          for(Invoice_item__c so:trigger.new){
              if(SoMap.containskey(so.Invoice_No__c) ){
                  so.Invoice__c=  SoMap.get(so.Invoice_No__c).id;
                  so.OwnerId= SoMap.get(so.Invoice_No__c).ownerId;
                  so.store__c= SoMap.get(so.Invoice_No__c).Store__c;
              }
              if(prMap.containskey(so.Item_Code__c) ){
                  so.Product__c=  prMap.get(so.Item_Code__c);
              }
          }
      }
      if(trigger.isUpdate)
      {
          for(Invoice_item__c so:trigger.new){
              if(trigger.oldMap.get(so.id).Item_Code__c == null && trigger.oldMap.get(so.id).Item_Code__c != so.Item_Code__c && so.Item_Code__c != null)
              {
                  if(prMap.containskey(so.Item_Code__c) ){
                      so.Product__c=  prMap.get(so.Item_Code__c);
                  }
              }
          }
      }
  }  
}