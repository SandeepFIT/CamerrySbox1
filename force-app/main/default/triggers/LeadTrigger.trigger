trigger LeadTrigger on Lead__c (before Update,After Update,before insert) 
{
    // To get the RSM to send Lead Approval
    if(Trigger.isbefore)
    {
            
        set<id> userids = new set<id>();
        for (Lead__c ex : trigger.new) 
        {
            userids.add(ex.OwnerId); 
        } 
        
        list<user> uslist = [select id, Name, RSM_ZSM__c,MM__c from user where id in :userids];
        map<string,user> usermap = new map<string,user>();
        for(user us :uslist)
        {
            usermap.put(us.id,us);
        }
    
        if(trigger.isInsert)
        {
            for (Lead__c ld : Trigger.new) {
                user us = usermap.get(ld.OwnerId);
                if ((ld.Owner_Profile_Name__c  == 'Area Sales Officer' || ld.Owner_Profile_Name__c  == 'Area Sales Manager' ) && us != null) {  
                    
                    ld.RSM__c =us.RSM_ZSM__c;
                }
                else
                {
                     ld.RSM__c =null;
                }
            }
        }
        if(Trigger.isUpdate)
        {
            for (Lead__c ld : Trigger.new) {
                user us = usermap.get(ld.OwnerId);
                if (trigger.oldmap.get(ld.id).OwnerId != ld.OwnerId && (ld.Owner_Profile_Name__c  == 'Area Sales Officer' || ld.Owner_Profile_Name__c  == 'Area Sales Manager' ) && us != null) {      
                    ld.RSM__c =us.RSM_ZSM__c;
                }
                else if(trigger.oldmap.get(ld.id).OwnerId != ld.OwnerId && (ld.Owner_Profile_Name__c  != 'Area Sales Officer' || ld.Owner_Profile_Name__c  != 'Area Sales Manager' ))
                {
                     ld.RSM__c =null;
                }
            }
        }
    }
    
  
}