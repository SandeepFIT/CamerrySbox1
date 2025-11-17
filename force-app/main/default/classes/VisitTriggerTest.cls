@isTest
public class VisitTriggerTest 
{
    
    @isTest
    public static void testMech()
    {
        
        daily_log__c daily = new Daily_log__c();
        
        insert daily;
        daily.Day_ended_time__c = DateTime.now();
        update daily;
        
        visit__c vs = new visit__c();
        vs.Daily_Log__c=daily.id;
        insert vs;

        
        vs.ClockIn_Latitude__c = 37.7749;
        vs.Clockin_Longitude__c = 78.4194;
        vs.Actual_Start_Time__c = DateTime.now();
        update vs; 
        vs.Distance__c = 12;
        update vs;
        
        daily.Clock_Out_Location__Longitude__s =37.7749;
        daily.Clock_Out_Location__Latitude__s = 78.4194;
        update daily;
        
        
     
     
        
       
        
    }
    
}