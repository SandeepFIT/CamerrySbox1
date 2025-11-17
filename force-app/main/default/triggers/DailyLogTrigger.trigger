trigger DailyLogTrigger on Daily_Log__c (before insert,After update,Before Update)
{
    Set<Id> dailyLogIds = new Set<Id>();
    Map<Id, Visit__c> visitMap = new Map<Id, Visit__c>();
    if(trigger.isUpdate && trigger.isAfter)
    {
        for (Daily_Log__c dl : Trigger.new) 
        {
            //when ever end day is happening we are storing daily log id
            if (dl.Clock_Out_Location__Latitude__s != Trigger.oldMap.get(dl.Id).Clock_Out_Location__Latitude__s ||
                dl.Clock_Out_Location__Longitude__s != Trigger.oldMap.get(dl.Id).Clock_Out_Location__Longitude__s  &&
                (dl.Clock_Out_Location__Latitude__s!=null && dl.Clock_Out_Location__Longitude__s !=null)) 
            {
                dailyLogIds.add(dl.Id);
            }
            
        } 
        //here we are getting the "Daily log" and "last visit Record"
        List<Daily_Log__c> dlList = [SELECT Id,Name,Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,Is_System_Ended__c,
                                     (SELECT Id,Name,ClockIn_Latitude__c, Clockin_Longitude__c FROM visits__r
                                      WHERE Actual_End_Time__c!=null AND 	ClockIn_Latitude__c!=null AND 
                                      	Clockin_Longitude__c!=null ORDER BY Actual_End_Time__c DESC) 
                                     FROM Daily_log__c WHERE Id IN : dailyLogIds];
        
       // List<Visit__c> recentCheckouts = new List<Visit__c>();
        for (Daily_Log__c dl : dlList) 
        {
            if (dl.visits__r.size()>0) {
                if(!dl.Is_System_Ended__c){
                    DistanceMatrixControllerForVisit.distanceCalculationFromtrigger(dl.Id,dl.visits__r[0].ClockIn_Latitude__c,dl.visits__r[0].Clockin_Longitude__c, dl.Clock_Out_Location__Latitude__s, dl.Clock_Out_Location__Longitude__s);
                }
            }
        }
        /*if(recentCheckouts.size()>0)
        {
            UPDATE recentCheckouts;
        }*/
        
        
    }
    
    if(trigger.isUpdate && trigger.isBefore)
    {
         Set<Id> dailyLogIds = new Set<Id>();
        
        // Step 1: Collect relevant Daily Log IDs
        for (Daily_Log__c dl : Trigger.new) {
            if (
                dl.Day_ended_time__c != trigger.oldMap.get(dl.Id).Day_ended_time__c &&
                dl.Day_ended_time__c != null
            ) {
                dailyLogIds.add(dl.Id);
            }
        }
        
        if (dailyLogIds.isEmpty()) return;
        
        // Step 2: Query Daily Logs with their most recent Visit
        List<Daily_Log__c> logsWithLastVisit = [
            SELECT Id,
            (SELECT Id FROM Visits__r ORDER BY CreatedDate DESC LIMIT 1)
            FROM Daily_Log__c
            WHERE Id IN :dailyLogIds
        ];
        
        // Step 3: Assign Last_Visit__c field
        Map<Id, Id> lastVisitMap = new Map<Id, Id>();
        for (Daily_Log__c log : logsWithLastVisit) {
            if (!log.Visits__r.isEmpty()) {
                lastVisitMap.put(log.Id, log.Visits__r[0].Id);
            }
        }
        
        for (Daily_Log__c dl :  Trigger.new) {
            if (lastVisitMap.containsKey(dl.Id)) {
                dl.Last_Visit__c = lastVisitMap.get(dl.Id);
            }
        }
    }
}