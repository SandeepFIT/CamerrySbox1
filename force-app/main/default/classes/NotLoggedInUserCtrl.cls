public class NotLoggedInUserCtrl {
    public class data {
        @AuraEnabled
        public Decimal NotloggedinUserCount { get; set; }
        @AuraEnabled
        public List<User> NotloggedinUsers { get; set; }
        @AuraEnabled
        public List<User> InActiveUsers { get; set; }
        @AuraEnabled
        public List<User> IdleUsers { get; set; } 
        @AuraEnabled
        public map<String,String> IdlePeriods { get; set; }
        @AuraEnabled
        public List<PeriodsData> IdlePeriodslist { get; set; } 
        @AuraEnabled
        public List<LastActivityData> LastActivityDataList { get; set; } 
        @AuraEnabled
        public List<User> RSM_ZSM_Users { get; set; }
        @AuraEnabled
        public String UserProfileName { get; set; }
        
        public data() {
            NotloggedinUsers = new List<User>();
            InActiveUsers = new List<User>();
            IdleUsers = new List<User>();
            IdlePeriods = new map<String,String>();
            RSM_ZSM_Users = new List<User>();
        }
    }

    public class PeriodsData{
        @AuraEnabled
        public string Name{get;set;}
        @AuraEnabled
        public string periods{get;set;}
    } 
    public class LastActivityData{
        @AuraEnabled
        public string UserName{get;set;}
        @AuraEnabled
        public string VisitFor{get;set;}
        @AuraEnabled
        public string CustomerName{get;set;}
        @AuraEnabled
        public string LocationUrl{get;set;}
        @AuraEnabled
        public string TimeVal{get;set;}
    } 
    
    
    
    @AuraEnabled
    public static data getUserData(string UserId) {
        data dt = new data();
        
        dt.RSM_ZSM_Users = [select Id, Name,Profile.Name from User where profile.name ='Regional Sales Manager' Or profile.name ='Zonal Sales Manager' Or Id =:UserInfo.getUserId()];
        
        Id currentuserId = UserId =='' || UserId == null ? UserInfo.getUserId() : UserId;
        dt.UserProfileName=[select name from profile where id=:userinfo.getprofileId()].name;
        
        Set<Id> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);
        map<string,Daily_Log__c> dailylogmap = new  map<string,Daily_Log__c>();
    
        // Query Leave
        Set<Id> LeaveInUserIds = new Set<Id>();
        for (Leave__c leave : [  SELECT Id, OwnerId, OwnerName__c, From_Date__c, To_Date__c  FROM Leave__c WHERE
                               From_Date__c <= TODAY AND To_Date__c >= TODAY AND OwnerId IN :UserIds and Approval_Status__c ='Leave Approved'
                              ]) 
        {
            LeaveInUserIds.add(leave.OwnerId);
        }
        
        list<LastActivityData> lastActivitylist = new  list<LastActivityData>();
        
        // Query Daily Logs
        Set<Id> loggedInUserIds = new Set<Id>();
        for (Daily_Log__c log : [SELECT Id, OwnerId, QueryDate__c,CreatedDate ,	Address__c,	Owner_Name__c,
                                  (SELECT Id,Address__c,Customer_Name__c,Visit_for__c,CreatedDate,Owner_Name__c,Actual_Start_Time__c
                                   FROM Visits__r 
                                   where 	Actual_Start_Time__c != null
                                   ORDER BY CreatedDate DESC LIMIT 1) // Child query
                                 FROM Daily_Log__c WHERE QueryDate__c = TODAY AND OwnerId IN :UserIds])
        {
            loggedInUserIds.add(log.OwnerId);
            dailylogmap.put(log.OwnerId,log);
            LastActivityData LD = new LastActivityData();
            if(!log.Visits__r.isEmpty())
            {
                LD.UserName = log.Visits__r[0].Owner_Name__c;
                LD.VisitFor =  log.Visits__r[0].Visit_for__c;
                LD.CustomerName =  log.Visits__r[0].Customer_Name__c;
                LD.LocationUrl =  log.Visits__r[0].Address__c;
                LD.TimeVal = log.Visits__r[0].Actual_Start_Time__c.format('hh:mm a');
                lastActivitylist.add(LD);
           }
           else
           {
                LD.UserName = log.Owner_Name__c;
                LD.VisitFor =  'Day started, but no visits checked in';
               LD.CustomerName = 'Day started, but no visits checked in';
               LD.LocationUrl =  log.Address__c;
               LD.TimeVal = log.CreatedDate.format('hh:mm a');
               lastActivitylist.add(LD);
           }
        }
       dt.LastActivityDataList = lastActivitylist;
            
        // Query Visit records we are quering checkin visit or checkout visit or created visit from last 2 hours
        Set<Id> recentVisitUserIds = new Set<Id>();
        DateTime twoHoursAgo = System.now().addHours(-2);

        
        for (Visit__c visit : [ SELECT Id, OwnerId FROM Visit__c  WHERE (Actual_Start_Time__c >= :twoHoursAgo Or Actual_End_Time__c >=:twoHoursAgo Or
                                                                        CreatedDate >=: twoHoursAgo)
                               AND OwnerId IN :UserIds]) 
        {
            recentVisitUserIds.add(visit.OwnerId);
        }
        
                
        // Query all relevant users
        for (User us : [SELECT Id, Name FROM User WHERE Id IN :UserIds AND 	IsActive=true AND (Profile.Name!='Admin' AND Profile.Name !='PT1' AND Profile.Name !='System Administrator' AND Profile.Name !='Director') order by Name]) {
            // Users who have no daily log and Leave
            if (!loggedInUserIds.contains(us.Id) && !LeaveInUserIds.contains(us.Id)) {
                dt.NotloggedinUsers.add(us);
            }
            
            // No visit in the last 2 hours and not on leave
            // In the above we have queried the last two hours active visits from -- if in that this user visit not existed menas he is inactive
            if (loggedInUserIds.contains(us.Id) && !LeaveInUserIds.contains(us.Id) && !recentVisitUserIds.contains(us.Id)) {
                dt.InActiveUsers.add(us); 
            }
            
        }
        // Count of not logged in users
        dt.NotloggedinUserCount = dt.NotloggedinUsers.size();
        
        //=====================================Idel user for 2 hours contiously in whole day 
        
        // Query Visits for the whole day
        Map<Id, List<DateTime>> userVisitsMap = new Map<Id, List<DateTime>>();
        for (Visit__c visit : [SELECT OwnerId, Actual_Start_Time__c FROM Visit__c
                               WHERE Actual_Start_Time__c = TODAY AND OwnerId IN :UserIds]) 
        {
            if (!userVisitsMap.containsKey(visit.OwnerId)) {
                userVisitsMap.put(visit.OwnerId, new List<DateTime>());
            }
            userVisitsMap.get(visit.OwnerId).add(visit.Actual_Start_Time__c);
        }
        
    
        
        
        dt.IdlePeriodslist = new List<PeriodsData>();
        
        system.debug('Dailylopg1'+dailylogmap);
        for (User us : [SELECT Id, Name FROM User WHERE Id IN :UserIds AND 	IsActive=true AND (Profile.Name!='Admin' AND Profile.Name !='PT1' AND Profile.Name !='System Administrator' AND Profile.Name !='Director') ORDER BY Name]) {
            system.debug('Dailylopg'+dailylogmap.get(us.Id));
            if (dailylogmap.containsKey(us.Id)) {  
                
                List<DateTime> visitTimes = userVisitsMap.get(us.Id);
                PeriodsData periodData = new PeriodsData();
                periodData.Name = us.Name;
                
                // If no visits at all, mark as idle for the whole day
                if (visitTimes == null || visitTimes.isEmpty()) {
                    periodData.periods = 'Day started, but no visits checked in.';
                    dt.IdlePeriodslist.add(periodData);
                    continue;
                }
                
                // Sort visits by time
                visitTimes.sort();
                
                // Track idle periods
                List<String> idlePeriods = new List<String>();
                
                
                DateTime startOfDay = dailylogmap.get(us.Id).CreatedDate;
                
                // Check from start of day to first visit
                if (visitTimes[0].getTime() - startOfDay.getTime() >= 2 * 60 * 60 * 1000) {
                    idlePeriods.add(startOfDay.format('h:mm a') + ' - ' + visitTimes[0].format('h:mm a'));
                }
                
                
                // Check gaps between visits
                for (Integer i = 0; i < visitTimes.size() - 1; i++) {
                    if (visitTimes[i + 1].getTime() - visitTimes[i].getTime() >= 2 * 60 * 60 * 1000) {
                        idlePeriods.add(visitTimes[i].format('h:mm a') + ' - ' + visitTimes[i + 1].format('h:mm a'));
                    }
                }
                
                if (!idlePeriods.isEmpty()) {
                    periodData.periods = String.join(idlePeriods, '; ');
                    dt.IdlePeriodslist.add(periodData);
                }
                
               
            }
        }
        
        return dt;
    }
    @AuraEnabled
    public static list<User> GetUsers(string UserId) {
        list<User> lst = [select Id, Name,profile.name from User where profile.name ='Regional Sales Manager' Or profile.name ='Zonal Sales Manager' Or Id =:UserInfo.getUserId()];
        return lst;
    }
    

    
}