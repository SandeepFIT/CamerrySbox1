trigger ExpenseTrigger on Expense__c (before insert, before Update) 
{
    if(trigger.isBefore && trigger.isInsert)
    {
        set<id> userids = new set<id>();
        for (Expense__c ex : trigger.new) 
        {
            userids.add(ex.OwnerId); 
        } 
        
        list<user> uslist = [select id, Name, RSM_ZSM__c,MM__c from user where id in :userids];
        map<string,user> usermap = new map<string,user>();
        for(user us :uslist)
        {
            usermap.put(us.id,us);
        }
        
        
        
        for(Expense__c ex : trigger.new)
        {
            user us = usermap.get(ex.OwnerId);
            if(	(ex.Owner_Profile_Name__c=='Area Sales Officer' || ex.Owner_Profile_Name__c=='Area Sales Manager') && us != null )
            {
                ex.RSM__c =us.RSM_ZSM__c;
            }
            else if((ex.Owner_Profile_Name__c=='Regional Sales Manager'|| ex.Owner_Profile_Name__c=='Zonal Sales Manager' ) &&  us != null)
            {
                ex.Marketing_Manager__c =us.MM__c;
            }
        }
    }
  

}