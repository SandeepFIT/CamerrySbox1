trigger RouteTrigger on Route__c (before insert,before Update,after insert, after Update) 
{
	
    if(trigger.isBefore && (trigger.isInsert || trigger.isUpdate))
    {
        
        for(Route__c rc : trigger.new)
        {
            if(rc.Sales_Manager__c != null)
            {
                rc.OwnerId=rc.Sales_Manager__c; 
                rc.Owner_Emp_Code__c=rc.Sales_Manager__c;
                rc.Route_Code__c=rc.Route_Owner_Emp_Code__c+'-'+rc.Name;
            }
            
        }
    }

}