global class BeatPlanner {   
    public static string accountList {get;set;} 
    public class userWrap{
        @AuraEnabled
        public string userName{set;get;}
        @AuraEnabled
        public string Ids{set;get;}
    }
  
    @AuraEnabled
    public static List<Route__c> getRouteList(string uId) {
        list<Route__c> Ru = [select Id,Name from Route__c];
        return  Ru;     
    }
    @AuraEnabled
    public static List<Visit__c> getScheduledVisits( string beatId, date selectedDate, Id recId, string customerType){
        
        SObjectType sobjectType = recId.getSObjectType(); 
        String sobjectName = sobjectType.getDescribe().getName();
        List<Visit__c> vislist = new List<Visit__c>();
        if(sobjectName == 'Account'){
            if(customerType=='Dealer'){
                vislist = [SELECT Id,Name,Planned_Start_Time__c,Account1__c,Planned_start_Date__c,Status__c FROM visit__c WHERE beat__c=:beatId AND Account1__c!=null and Account1__c=:recId order by Planned_Start_Time__c desc ];   
            }
            else
            {
                vislist = [SELECT Id,Name,Planned_Start_Time__c,Account1__c,Planned_start_Date__c,Status__c FROM visit__c WHERE beat__c=:beatId AND Account1__c!=null and Account1__c=:recId order by Planned_Start_Time__c desc ];  
            }  
        }
        else
        {
            vislist = [SELECT Id,Name,Planned_Start_Time__c,Lead__c,Planned_start_Date__c,Status__c FROM visit__c WHERE beat__c=:beatId AND Lead__c!=null and Lead__c=:recId order by Planned_Start_Time__c desc ];
        }
        return vislist;
    }
    @AuraEnabled
    public static void createBeatPlans( string  beatId,date dat,List<databox> Leads, List<databox> Dealers, list<databox> Distributors,list<databox> ModrenTrade, List<String> deleteIds,String OwnerId) {
        List<Visit__c> bList = new List<Visit__c>();
        
        system.debug('beatId:' + beatId);
        system.debug('dat:' + Leads);
        system.debug('accs:' + Dealers);
        system.debug('conts:' + Distributors);
        system.debug('deleteIds:' + deleteIds);
        
        string dayId;
        date daDate;
        List<Day__c> dayList = [select id, name, Day__c,Beat__c,Date__c from Day__c where Beat__c =:beatId ];
        for(Day__c dy : dayList){
            if(dy.Date__c == dat){
                dayId = dy.id;
                daDate = dy.Date__c;
                break;
            }
        }
        set<string> deletedidsforinserting = new set<string>(deleteIds);
        if(deleteIds.size() > 0){
            List<Visit__c> vislst = [select id from Visit__c where Id IN: deleteIds];
            delete vislst;
        }
       
        
        if(Leads.size() > 0){
            for(databox so: Leads){
                Visit__c bl= new Visit__c();
                if(so.visitId != null && !deletedidsforinserting.contains(so.visitId)){
                    bl.Id = so.visitId;
                }
                bl.EId__c = 'V'+so.recId+dayId+String.valueOf(DateTime.now().millisecond())+'T';
                bl.Status__c = 'Planned';
                bl.Visit_for__c = 'Lead';
               // bl.Miss_visit__c=true; //to insert the Daily log to the Visit from the My visit
                bl.Beat__c = beatId;
                bl.Day__c = dayId;
                bl.OwnerId=OwnerId;
                bl.Planned_Start_Time__c = so.plannedTime;
                bl.Lead__c = so.recId;
                bl.AccountName__c=so.Name;
                bList.add(bl);    
            }    
        }
        if(Dealers.size() > 0){
            for(databox so: Dealers){
                Visit__c bl= new Visit__c();
                if(so.visitId != null && !deletedidsforinserting.contains(so.visitId)){
                    bl.Id = so.visitId;
                }
                bl.EId__c = 'V'+so.recId+dayId+String.valueOf(DateTime.now().millisecond())+'T';
                bl.Status__c = 'Planned';
                bl.Visit_for__c = 'Dealer';
                bl.Beat__c = beatId;
                bl.Day__c = dayId;
                bl.OwnerId=OwnerId;
                bl.AccountName__c=so.Name;
                bl.Planned_Start_Time__c = so.plannedTime;
                bl.Account1__c = so.recId;
                bList.add(bl);    
            }    
        }
        if(Distributors.size() > 0){
            for(databox so: Distributors){
                Visit__c bl= new Visit__c();
                if(so.visitId != null && !deletedidsforinserting.contains(so.visitId)){
                    bl.Id = so.visitId;
                }
                bl.EId__c = 'V'+so.recId+dayId+String.valueOf(DateTime.now().millisecond())+'T';
                bl.Status__c = 'Planned';
                bl.Visit_for__c = 'Distributor';
                bl.Beat__c = beatId;
                bl.Day__c = dayId;
                bl.OwnerId=OwnerId;
                bl.AccountName__c=so.Name;
                bl.Planned_Start_Time__c = so.plannedTime;
                bl.Account1__c = so.recId;
                bList.add(bl);    
            }    
        }
        if(ModrenTrade.size() > 0){
            for(databox so: ModrenTrade){
                Visit__c bl= new Visit__c();
                if(so.visitId != null && !deletedidsforinserting.contains(so.visitId)){
                    bl.Id = so.visitId;
                }
                bl.EId__c = 'V'+so.recId+dayId+String.valueOf(DateTime.now().millisecond())+'T';
                bl.Status__c = 'Planned';
                bl.Visit_for__c = 'Modern Trade';	
                bl.Beat__c = beatId;
                bl.Day__c = dayId;
                bl.OwnerId=OwnerId;
                bl.AccountName__c=so.Name;
                bl.Planned_Start_Time__c = so.plannedTime;
                bl.Account1__c = so.recId;
                bList.add(bl);    
            }    
        }
       
        upsert bList;  
    }
    @AuraEnabled
    public static  List<databox> getTodaysData1(  string beatId, date selectedDate, string UserID) {
        
        Time startTime = Time.newInstance(9, 0, 0, 0);
        
        //===================================getting count of No of visits============================================//
        List<AggregateResult> LeadList = new List<AggregateResult>();
        LeadList = [SELECT count(Id)cnt,Lead__c FROM visit__c WHERE beat__c=:beatId AND Lead__c!=null GROUP BY Lead__c ];
        Map<Id,integer> LeadMap = new Map<Id,integer>();
        for(AggregateResult agg : LeadList)
        {
            LeadMap.put((Id)agg.get('Lead__c'),(integer)agg.get('cnt'));
        }
        List<AggregateResult> AccountsList = new List<AggregateResult>();
        AccountsList = [SELECT count(Id)cnt,	Account1__c FROM visit__c WHERE beat__c=:beatId AND Account1__c!=null GROUP BY Account1__c ];
        Map<Id,integer> AccountMap = new Map<Id,integer>();
        for(AggregateResult agg : AccountsList)
        {
            AccountMap.put((Id)agg.get('Account1__c'),(integer)agg.get('cnt'));
        }
        
        //==========================================TO get existing Visits================================================================//
        List<Visit__c> visList1 = new List<Visit__c>();
        visList1=[SELECT Id,Name,Planned_Start_Time__c,Account1__c,Planned_start_Date__c FROM visit__c WHERE beat__c=:beatId AND Account1__c!=null AND Planned_start_Date__c =:selectedDate ];
        Map<Id,Visit__c> visMap1 = new Map<Id,Visit__c>();
        for(Visit__c vis : visList1){
            visMap1.put(vis.Account1__c,vis);
        }
        List<Visit__c> visList3 = new List<Visit__c>();
        visList3=[SELECT Id,Name,Planned_Start_Time__c,Lead__c,Planned_start_Date__c FROM visit__c WHERE beat__c=:beatId AND Lead__c!=null AND Planned_start_Date__c =:selectedDate  AND Visit_for__c ='Lead' ];
        Map<Id,Visit__c> visMap3 = new Map<Id,Visit__c>();
        for(Visit__c vis : visList3){
            visMap3.put(vis.Lead__c,vis);
        }

        
        
        
      
        Beat__c bt = [SELECT Id,Name,OwnerId FROM Beat__c WHERE Id=:beatId];
        
        User curUser = [select id,name,Profile.name from user where id=:UserInfo.getUserId()]; 
        List<Account> AccountlistExesting = new List<Account>();
        List<Lead__c> Leadlist1 = new List<Lead__c>();

        
        system.debug('UserId new ======================>'+UserID);
        User us = [select id, profileId from User where id =:UserID];
        String profileName=[Select Id,Name from Profile where Id=:us.profileId limit 1 ].Name;
        
        /*//Here we are getting Users Id to get the Accounts ,Leads for ex : if RSM is Creating He can see His ASM ans ASO Records And He can create Visits
        set<id> Userids = new set<id>();
        if (profileName =='Area Sales Officer'){
            Userids.add(UserID);
        }
        else if(profileName =='Area Sales Manager')
        {
            for(User UserDe : [select Id from User where ManagerId =:UserID ]) 
            {
                Userids.add(UserDe.Id);
            }
        }
        else if(profileName=='Regional Sales Manager')
        {
            for(User UserDe : [select Id from User where Manager.ManagerId =:UserID OR  ManagerId =:UserID OR Id=:UserID ]) 
            {
                Userids.add(UserDe.Id);
            }
            
        }
        else
        {
            for(User UserDe : [select Id from User]) 
            {
                Userids.add(UserDe.Id);
            }
        }*/
        
        

        List<databox> dbList = new List<databox>();
        AccountlistExesting = [SELECT Id,Name,City__c,Customer_Type__c,Route__c,	Customer_Preference__c,Route__r.Name,Owner.Name FROM Account  where Customer_Type__c != null /*and OwnerId in :Userids and Route__c != null*/];
       
        Leadlist1 = [SELECT Id,Name,Route__c,Route__r.Name,City__c,Lead_Type__c,Lead_Preference__c,Owner.Name FROM Lead__c where /* OwnerId in :Userids and */ Route__c != null ];
      
        //=============================================Combine existing Visits
      
        //=========Lead ===============
        for(Lead__c acc : Leadlist1){
            databox db = new databox();
            db.MasterType = 'Lead';
            db.CustomerPrefence = acc.Lead_Preference__c;
            db.recId= acc.Id;
            db.CustomerType=acc.Lead_Type__c;
            db.Route= acc.Route__r.Name;
            db.RouteID= acc.Route__c;
            db.recOwner = acc.Owner.Name;
            db.recOwnerId = acc.OwnerId;
            db.Name = acc.Name;
            db.city = acc.City__c;
            db.plannedTime = Datetime.newInstance(selectedDate, startTime);
            if(LeadMap.containskey(acc.Id)){
                db.thisMonthSchdules = LeadMap.get(acc.Id);
            }else{
                db.thisMonthSchdules = 0;
            }
            if(visMap3.containskey(acc.Id)){
                db.visitId = visMap3.get(acc.Id).Id;
                db.plannedTime = visMap3.get(acc.Id).Planned_Start_Time__c;
                db.isSelected= true;
            }else{
                db.isSelected= false;
            }
            dbList.add(db);
        }
        
        //======Dealer // Distributor // Modren Trade ======
        for(Account acc : AccountlistExesting){
            databox db = new databox();
            db.MasterType = acc.Customer_Type__c;
            db.recId= acc.Id;
            db.CustomerPrefence = acc.Customer_Preference__c;
            db.CustomerType=acc.Customer_Type__c;
            db.Route= acc.Route__r.Name;
            db.RouteID= acc.Route__c;
            db.recOwner = acc.Owner.Name;
            db.recOwnerId = acc.OwnerId;
            db.Name = acc.Name;
            db.city = acc.City__c;
            db.plannedTime = Datetime.newInstance(selectedDate, startTime);
            
            if(AccountMap.containskey(acc.Id)){
                db.thisMonthSchdules = AccountMap.get(acc.Id);
            }else{
                db.thisMonthSchdules = 0;
            }
            
            
            if(visMap1.containskey(acc.Id)){
                db.visitId = visMap1.get(acc.Id).Id;
                db.plannedTime = visMap1.get(acc.Id).Planned_Start_Time__c;
                db.isSelected= true;
            }else{
                db.isSelected= false;
            }
            dbList.add(db);
        } 
      
        return dbList;
    }

    public class databox{
        @auraEnabled
        public string Name{get;set;}
        @auraEnabled
        public string recId{get;set;}
        @auraEnabled
        public string recOwnerId{get;set;}
        @auraEnabled
        public string recOwner{get;set;}
        @auraEnabled
        public string MasterType{get;set;}
        @auraEnabled
        public string Specilization{get;set;}
        @auraEnabled
        public string doctorTCode{get;set;}
        @auraEnabled
        public string Category{get;set;}
        @auraEnabled
        public string CCdivision{get;set;}
        @auraEnabled
        public string CCHQName{get;set;}
        @auraEnabled
        public integer thisMonthSchdules{get;set;}
        @auraEnabled
        public integer monthlyVisitPlan{get;set;}
        @auraEnabled
        public Datetime plannedTime{get;set;}
        @auraEnabled
        public String visitId{get;set;}
        @auraEnabled
        public boolean isSelected{get;set;}
        @auraEnabled
        public string city{get;set;}
        @auraEnabled
        public string RouteID{get;set;}
        @auraEnabled
        public string Route{get;set;}
        @auraEnabled
        public string Distributor{get;set;}
        @auraEnabled
        public string CustomerType{get;set;}
        @auraEnabled
        public string CustomerPrefence{get;set;}
        
        
    }
  
}