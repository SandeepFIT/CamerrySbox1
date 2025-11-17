public class calnderController {
    public class databox{
        @auraEnabled
        public beat__c beat;
        @auraEnabled
        public List<day__c> visitList;
        @auraEnabled
        public List<day__c> skipDays;
    }
    public class databox2{
        @auraEnabled
        public List<Visit__c> visitList;
        @auraEnabled
        public Date selectedDate;
        @auraEnabled
        public String EditAccess;
        @auraEnabled
        public list<Day__c> days;
        @auraEnabled
        public Day__c swapFromDay;
        @auraEnabled
        public Day__c swapToDay;
    }
    
    @auraEnabled
    public static databox getvisitList(string recId){
        databox db = new databox();
        db.beat = [SELECT Id,Name,Start_Date__c,End_Date__c,Month__c,Month_Name__c,
                   Approval_Statusfor__c,Edit_Access__c,Approval_Status__c,skip_days__c,Year__c FROM beat__c where Id=:recId LIMIT 1];
        list<day__c> dtlist = new list<day__c>();
        
        if(db.beat.skip_days__c >1){
            List<day__c> daylist = new List<day__c>();
            for(integer i=1;i<db.beat.skip_days__c;i++){
                day__c d = new day__c();
                d.date__c = db.beat.Start_Date__c;
                daylist.add(d);
            }
            
            dtlist.addAll(daylist);
            // db.visitList = daylist;
        }
        List<day__c> visitList = [SELECT Id,Name,date__c,day__c,Week_day__c,(SELECT Id,Name,Account_Name__c,Visit_for__c,Approval_StatusFor__c,
                                                                 Day__c,Customer_City__c,Edit_Access__c,Customer_Name__c,Planned_start_time__c,
                                                                 Status__c FROM visits__r) FROM day__c where 
                                  beat__c=:recId Order BY day__c ASC];
        system.debug(dtlist.size()+'Daylsit before visitlist<==== > after'+visitList.size());
        
        dtlist.addAll(visitList);
        db.visitList =dtlist;
        system.debug( db.visitList.size());
        return db;
    }
    @auraEnabled
    public static databox2 getdayvisitList(string recId){ 
        databox2 db = new databox2();
        day__c day = [SELECT Id,Name,date__c FROM Day__c WHERE Id=:recId];
        db.visitList = [SELECT Id,Name,Day__c,Approval_StatusFor__c,Edit_Access__c,Visit_for__c,Account_Name__c,Customer_City__c,Planned_start_time__c,Customer_Name__c,Status__c FROM visit__c WHERE day__c=:recId];
        db.selectedDate = day.date__c;
        return db;
    }
    @AuraEnabled
    public static void deleteVisit(string recId){
        
        DELETE[SELECT Id FROM Visit__c WHERE Id=:recId];
    }
    @AuraEnabled
    public static List<Visit__c> getVisits(Date selectDate, String beatId) {
        List<Day__c> days = [SELECT Id, Name FROM Day__c WHERE Date__c = :selectDate AND Beat__c = :beatId LIMIT 1];
        
        if (!days.isEmpty()) {
            Day__c day = days[0];
            List<Visit__c> visitList = [SELECT Id,Day__c,Name,Account_Name__c,Visit_for__c ,Approval_StatusFor__c,Edit_Access__c,	Customer_City__c, Planned_start_time__c, Customer_Name__c, Status__c FROM Visit__c WHERE Day__c = :day.Id];
            
            if (!visitList.isEmpty()) {
                return visitList;
            }
        }
        
        return new List<Visit__c>(); // Return an empty list if no visits found
    }
    @auraEnabled
    public static databox2 getApprovalStatus(string recId,Date selectedDate){
        Beat__c bt = [SELECT Id,Name,Approval_Status__c,Approver__c FROM beat__c where Id=:recId LIMIT 1];
        
        User us = [select id,Profile.Name from User where Id =:UserInfo.getUserId()];
        databox2 dt = new databox2();
        
        dt.EditAccess  = 'EDIT';
        if(bt.Approval_Status__c == 'Submitted')
        {
            dt.EditAccess = ( bt.Approver__c == UserInfo.getUserId() || us.Profile.Name =='Admin' || 
                          us.Profile.Name =='System Administrator') ? 'EDIT' : 'Submitted for Approval';
        }
        else if(bt.Approval_Status__c == 'Approved')
        {
            dt.EditAccess  = 'Approved';
        }
      
        system.debug('selectedDate'+selectedDate);
        dt.swapFromDay = [SELECT Id, Name,Date__c FROM Day__c WHERE Date__c = :selectedDate AND Beat__c = :recId LIMIT 1];
        dt.days = [SELECT Id, Name,Date__c,Date_Fomatted__c FROM Day__c WHERE Beat__c =:recId AND Date__c >= Today Order by Date__c ];
        
        return dt;
    }
    @AuraEnabled
    public static databox2 getVisitsByDayId(Id dayId) {
        databox2 dt = new databox2();
        dt.visitList = [SELECT Id, Name, Day__c,Planned_Start_Time__c FROM Visit__c WHERE Day__c = :dayId];
        dt.swapToDay = [SELECT Id, Name,Date__c FROM Day__c WHERE Id =:dayId  LIMIT 1];
        return dt;
    }
    @AuraEnabled
    public static List<Visit__c> saveSwapedVisits(list<Visit__c> visits, String fromSwapDayId) {
        system.debug('Visits==========>'+visits);
        upsert visits;
        list<Visit__c> visitsList = [SELECT Id,Name,Day__c,Approval_StatusFor__c,Edit_Access__c,Visit_for__c,Account_Name__c,
                                     Customer_City__c,Planned_start_time__c,Customer_Name__c,Status__c FROM visit__c WHERE Day__c=:fromSwapDayId];
        return visitsList; // Return the list of Days with connected Visits
    }
    @AuraEnabled
    public static List<Visit__c> saveVisitsMissed(String dayId) {
        system.debug('dayId'+dayId);
        // Query visits with "Planned" status for the given dayId
        List<Visit__c> visitsList = [
            SELECT Id, Name, Day__c, Approval_StatusFor__c, Edit_Access__c, Visit_for__c, 
            Account_Name__c, Customer_City__c, Planned_start_time__c, Customer_Name__c, Status__c
            FROM Visit__c
            WHERE Day__c = :dayId AND Status__c = 'Planned'
        ];
        
        // Update status of the visits to 'Missed'
        for (Visit__c vis : visitsList) {
            vis.Status__c = 'Missed';
        }
        update visitsList;
        
        // Re-query to fetch the updated list of visits
        List<Visit__c> visitsListUpdated = [
            SELECT Id, Name, Day__c, Approval_StatusFor__c, Edit_Access__c, Visit_for__c, 
            Account_Name__c, Customer_City__c, Planned_start_time__c, Customer_Name__c, Status__c
            FROM Visit__c
            WHERE Day__c = :dayId
        ];
        
        // Return the updated list of visits
        return visitsListUpdated;
    }

}