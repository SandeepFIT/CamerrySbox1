trigger AddressMasterTrigger on Address_Master__c ( after insert,after Update) {
    if (Trigger.isAfter) 
    {
        Set<String> customerCodes = new Set<String>();
        map<string,string> StateWihCustomerId = new  map<string,string>();
        if(trigger.isInsert){
            /* Ice Cream */
            for(Address_Master__c admster2 :trigger.new)
            {
                if(admster2.Ice_Cream_Customer__c != null )
                {
                    customerCodes.add(admster2.Ice_Cream_Customer__c);
                    StateWihCustomerId.put(admster2.Ice_Cream_Customer__c,admster2.State__c);
                }
                if(admster2.Whipping_Cream_Customer__c != null)
                {
                    customerCodes.add(admster2.Whipping_Cream_Customer__c);
                    StateWihCustomerId.put(admster2.Whipping_Cream_Customer__c,admster2.State__c);
                }
                if(admster2.Freezer_Customer__c != null)
                {
                    customerCodes.add(admster2.Freezer_Customer__c);
                    StateWihCustomerId.put(admster2.Freezer_Customer__c,admster2.State__c);
                }
                
                
            }
        }
        if(trigger.isUpdate)
        {
            /* Ice Cream */
            for(Address_Master__c admster2 :trigger.new)
            {
                if(admster2.Ice_Cream_Customer__c != null && (trigger.oldmap.get(admster2.id).Ice_Cream_Customer__c != admster2.Ice_Cream_Customer__c))
                {
                    customerCodes.add(admster2.Ice_Cream_Customer__c);
                    StateWihCustomerId.put(admster2.Ice_Cream_Customer__c,admster2.State__c);
                }
                if(admster2.Whipping_Cream_Customer__c != null && (trigger.oldmap.get(admster2.id).Whipping_Cream_Customer__c != admster2.Whipping_Cream_Customer__c))
                {
                    customerCodes.add(admster2.Whipping_Cream_Customer__c);
                    StateWihCustomerId.put(admster2.Whipping_Cream_Customer__c,admster2.State__c);
                }
                if(admster2.Freezer_Customer__c != null && (trigger.oldmap.get(admster2.id).Freezer_Customer__c != admster2.Freezer_Customer__c))
                {
                    customerCodes.add(admster2.Freezer_Customer__c);
                    StateWihCustomerId.put(admster2.Freezer_Customer__c,admster2.State__c);
                }
                
                
            }
        }
        
   
        list<Account> Acclist = new list<Account>();
        for(Account acc: [select id,Customer_Code__c,State__c from Account where Id in :customerCodes])
        {
            if( StateWihCustomerId.get(acc.id) != null)
            {
                acc.State__c = StateWihCustomerId.get(acc.id);
            }
            
            Acclist.add(acc);
        }
        
        
        update Acclist;
    }

}