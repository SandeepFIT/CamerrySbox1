trigger VisitTrigger on Visit__c (before insert,After insert, After Update, After delete, after undelete) 
{
    //For Adding EID, If EID not added from My visit we are adding in trigger
    if(trigger.isInsert && trigger.isBefore)
    {
        for(Visit__c vs: Trigger.new)
        {
            if(vs.EId__c ==null){
                Datetime x =  Datetime.now();
                string userid = UserInfo.getUserId();
                String format = userid.mid(10, 8);
                vs.EId__c = 'V'+format+x.year()+x.month()+x.day()+ x.hour() + x.minute() + x.millisecond()+'S';
            }
        }
    }
  
    //when the visit is created in offline and if it comes directly with the Clock in locations
    if(trigger.isInsert && trigger.isAfter){
        Set<Id> dailyLogIdsToAddFirstVsit = new Set<Id>();
        for(Visit__c vis: Trigger.new){
            if(vis.ClockIn_Latitude__c!=null && vis.Clockin_Longitude__c!=null && vis.Actual_Start_Time__c!=null){
                IF(LABEL.ActivateGMapAPI == 'True')
                {
                    DistanceMatrixControllerForVisit.distanceCalculation(vis.Id);
                }
                //to update first visit
                if (vis.Daily_log__c != null)
                {
                    dailyLogIdsToAddFirstVsit.add(vis.Daily_log__c);
                }
            }
        }
        if(!dailyLogIdsToAddFirstVsit.isEmpty())
        {
            updateDailyLogs(dailyLogIdsToAddFirstVsit);
        }  
        
    }
    
  
    //To call the Google matrix api when check in location added
    if(trigger.isUpdate && trigger.isAfter){
        Set<Id> dailyLogIdsToAddFirstVsit = new Set<Id>();
        for(Visit__c vis: Trigger.new){
            if((vis.ClockIn_Latitude__c != Trigger.oldmap.get(vis.Id).ClockIn_Latitude__c && vis.ClockIn_Latitude__c!=null)
               || (vis.Clockin_Longitude__c != Trigger.oldmap.get(vis.Id).Clockin_Longitude__c && vis.Clockin_Longitude__c!=null)
               && vis.Actual_Start_Time__c!=null){
                   IF(LABEL.ActivateGMapAPI == 'True')
                   {
                       DistanceMatrixControllerForVisit.distanceCalculation(vis.Id);
                   }
                   //to update first visit
                   if (vis.Daily_log__c != null)
                   {
                       dailyLogIdsToAddFirstVsit.add(vis.Daily_log__c);
                   }
            }
        }
        if(!dailyLogIdsToAddFirstVsit.isEmpty())
        {
            updateDailyLogs(dailyLogIdsToAddFirstVsit);
        }
        
    }
    
   

    
     //To get the daily log Ids, to Query the the Daily logs to set the Total Distance
    set<string> dlSet = new set<string>();
    if(trigger.isAfter && (trigger.isInsert || trigger.isUndelete)){
        for(visit__c vis : Trigger.new){
            if(vis.Daily_log__c!=null && vis.Distance__c!=null && vis.Distance__c!=0){
                dlSet.add(vis.Daily_log__c);
            }
        }
    }
    if(trigger.isDelete && trigger.isAfter){
        for(visit__c vis : Trigger.old){
            if(vis.Daily_log__c!=null && vis.Distance__c!=null && vis.Distance__c!=0){
                dlSet.add(vis.Daily_log__c);
            }
        }
    }
    if(trigger.isUpdate && trigger.isAfter){
        user u=[select Id,name from user where Id=:userinfo.getUserId()];
        for(visit__c vis : Trigger.new){
            if(vis.Daily_log__c!=null && vis.Distance__c!=null && vis.Distance__c!=0 && 
               ((vis.Daily_log__c != Trigger.oldmap.get(vis.Id).Daily_log__c) || ( vis.Distance__c != Trigger.oldmap.get(vis.Id).Distance__c))){
                dlSet.add(vis.Daily_log__c);
            }
           
        }
    }
    
    
    //To set the Total Distance in daily logs
    Map<String,Double> dailyLogMap= new Map<String,Double>();
    List<AggregateResult> totalDistance = [Select sum(distance__c)dis,Daily_log__c  from Visit__c where Daily_log__c=:dlSet group by Daily_log__c];
    
    List<Daily_Log__c> dlList = new List<Daily_Log__c>();
    if(totalDistance.size()>0){
        for(AggregateResult a: totalDistance){
            Daily_Log__c d = new Daily_Log__c();
            d.Id = (String)a.get('Daily_log__c');
            d.KMs_Travelled__c = (double)a.get('dis');
            dlList.add(d);
        }
    }
    if(dlList.size()>0){
        Update dlList;
    }
    
    
    //Roll up summary of distance
    public static void updateDailyLogs(Set<Id> dailyLogIdsToAddFirstVsit) {
        Map<Id, Daily_Log__c> logsToUpdateMap = new Map<Id, Daily_Log__c>();        

        //Only works on Inserting 
        if(!dailyLogIdsToAddFirstVsit.isEmpty())
        {
            // Step 1: Get Daily Logs where First_Visit__c is still null
            Map<Id, Daily_Log__c> dailyLogsToUpdate = new Map<Id, Daily_Log__c>(
                [SELECT Id, First_Visit__c FROM Daily_Log__c WHERE Id IN :dailyLogIdsToAddFirstVsit AND First_Visit__c = NULL]
            );
     
            // Step 2: Get earliest Visit for those Daily Logs
            List<Visit__c> firstVisits = [ SELECT Id, Daily_Log__c, CreatedDate FROM Visit__c
                                          WHERE Daily_Log__c IN :dailyLogsToUpdate.keySet() ORDER BY CreatedDate ASC];
            
            // Step 3: Track first Visit per Daily Log
            Map<Id, Id> firstVisitMap = new Map<Id, Id>();
            for (Visit__c v : firstVisits) {
                if (!firstVisitMap.containsKey(v.Daily_Log__c)) {
                    firstVisitMap.put(v.Daily_Log__c, v.Id);
                }
            }
            
            for (Id dlId : dailyLogsToUpdate.keySet()) {
                if (firstVisitMap.containsKey(dlId)) {
                    Daily_Log__c existing = logsToUpdateMap.get(dlId);
                    if (existing == null) {
                        existing = new Daily_Log__c(Id = dlId);
                    }
                    existing.First_Visit__c = firstVisitMap.get(dlId);
                    logsToUpdateMap.put(dlId, existing);
                    
                }
            }
        }
        
        
        if (!logsToUpdateMap.isEmpty()) {
            update logsToUpdateMap.values();
        }
    }
    
}