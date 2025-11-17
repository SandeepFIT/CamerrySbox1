public class attendanceController {
    //Wrapper class for Storing data
    public class Mainstock{
        
        @AuraEnabled
        public string uName{get;set;}
        @AuraEnabled
        public list<log> log{get;set;}  
        
    }
    public class log{
        @AuraEnabled
        public date Datecreated{get;set;}
        @AuraEnabled
        public string LogId{get;set;}
        @AuraEnabled
        public dateTime DayStartedTime{get;set;}
        @AuraEnabled
        public dateTime DayEndedTime{get;set;}
        @AuraEnabled
        public date LeaveStartDate{get;set;}
        @AuraEnabled
        public date LeaveEndDate{get;set;}
        
    }
    public class userWrap{
        @AuraEnabled
        public string userName{set;get;}
        @AuraEnabled
        public string Ids{set;get;}
    }
    
    
    @AuraEnabled
    public static List<userWrap> getUserList() {
        List<userWrap> users = new List<userWrap>();
        Id currentuserId = userinfo.getUserId();
        
        Set<ID> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);    //get all subordinates
        
        for (User UserDe: [select Id,Name from User WHERE isactive = true and id in:UserIds order by Name]){ 
            userWrap us =new userWrap();
            us.Ids = UserDe.Id;
            us.userName = UserDe.Name;
            users.add(us);
        }
        system.debug('userlist '+users);
        return users;
    }
    
   
    
    
    
   
    @AuraEnabled
    Public static Mainstock attlist(String userId,dateTime Startdate, dateTime Enddate){
        
        date sdate=date.valueOf(Startdate);
        date edate=date.valueOf(Enddate);
       	//For Adding Leaves and Dailylogs Separately
        list<log> logs=new list<log>();   
        
        //For Combing leaves and Dailylogs 
        list<log> logsw=new list<log>();   
      
        list<Daily_Log__c> da=[select id, Name,	Day_ended_time__c,Day_started_time__c,createddate from Daily_Log__c where Ownerid=:userId and (createddate>=:Startdate and  createddate<=:Enddate+1)];
        list<Leave__c> le= [select id, Name,From_Date__c,To_Date__c,createddate,Approval_Status__c from Leave__c where Ownerid=:userId and (To_Date__c>=:sdate and  From_Date__c<=:edate+1)];
        
        //dailylogs
        for(Daily_Log__c d:da){
            log l=new log();
            l.Datecreated=(d.createddate).date(); 	
            l.LogId=d.name;
            l.DayStartedTime=d.Day_started_time__c;
            l.DayEndedTime=d.Day_ended_time__c;
            logs.add(l);
        }
        //For Leaves
        for(Leave__c lt:le){
            log l=new log();
            l.Datecreated=lt.From_Date__c; 	
            l.LogId=lt.name;
            l.LeaveStartDate=lt.From_Date__c;
            l.LeaveEndDate=lt.To_Date__c;
            logs.add(l);
        }
		//Combing both 
        for(log ltd:logs){ 
            
            log l=new log();
            l.Datecreated=ltd.Datecreated; 	
            l.LogId=ltd.LogId;
            l.DayStartedTime=ltd.DayStartedTime;
            l.DayEndedTime=ltd.DayEndedTime;
            l.LeaveStartDate=ltd.LeaveStartDate;
            l.LeaveEndDate=ltd.LeaveEndDate;
            logsw.add(l);
            
        }       
        string un=[select Id,Name from User WHERE id=:userId].Name;
        Mainstock ms=new Mainstock();
        ms.log=logs;
        ms.uName=un;
        return ms;
    }
 


}