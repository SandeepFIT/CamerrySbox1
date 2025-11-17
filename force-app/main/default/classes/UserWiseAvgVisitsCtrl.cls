public class UserWiseAvgVisitsCtrl {
    public class VisitWrapper {
        @AuraEnabled public String Owner_Name;
        @AuraEnabled public Decimal Average_Visits;

    }
    @AuraEnabled
    public static List<VisitWrapper> getUserData(string VisitDate) {   
        // SOQL query to fetch the count of visits per Account1__c for 'This Month'
        String VisitQuery = 'SELECT OwnerId UsID, COUNT(Id) countRecords ' +
            'FROM Visit__c ' +
            'WHERE 	Actual_Start_Time__c != null and CreatedDate = ' + VisitDate + ' ' +
            'GROUP BY OwnerId';
        
        // Execute the query
        List<AggregateResult> VisitRecords = Database.query(VisitQuery);
        system.debug('VisitRecords'+VisitRecords);
        map<string,decimal> Countmap = new   map<string,decimal>();
        
        // Loop through the results and populate the wrapper list
        for (AggregateResult res : VisitRecords) {
            String OwnerId = (String) res.get('UsID');
            decimal recordCount = (decimal) res.get('countRecords'); // Ensure it's a Long, not Integer
            Countmap.put(OwnerId,recordCount);
        }
        
        
        // SOQL query to fetch the count of Dailylog per Owner for 'This Month'
        String Dailylog = 'SELECT OwnerId UsID, COUNT(Id) countRecords ' +
            'FROM Daily_Log__c ' +
            'WHERE  CreatedDate = ' + VisitDate + ' ' +
            'GROUP BY OwnerId';
        
        // Execute the query
        List<AggregateResult> DailylogRecords = Database.query(Dailylog);
        system.debug('DailylogRecords'+DailylogRecords);
        map<string,decimal> CountmapDailylog = new   map<string,decimal>();
        
        // Loop through the results and populate the wrapper list
        for (AggregateResult res : DailylogRecords) {
            String OwnerId = (String) res.get('UsID');
            decimal recordCount = (decimal) res.get('countRecords'); // Ensure it's a Long, not Integer
            CountmapDailylog.put(OwnerId,recordCount);
        }
        
        Id currentuserId = UserInfo.getUserId();
        Set<Id> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);
        
        List<VisitWrapper> visilist = new List<VisitWrapper>();
        for (User us : [SELECT Id, Name FROM User WHERE Id IN :UserIds AND 	IsActive=true AND (Profile.Name!='Admin' AND Profile.Name !='PT1' AND Profile.Name !='System Administrator' AND Profile.Name !='Director') order by Name]) 
            
        {
            Integer Countval=0;
            if(Countmap.Containskey(us.id) && CountmapDailylog.Containskey(us.id))
            {
                decimal VisitCount = Countmap.get(us.id);
                decimal DailylogCount = CountmapDailylog.get(us.id);
                Countval = (Integer)Math.ceil(VisitCount / DailylogCount);
                VisitWrapper vis = new VisitWrapper();
                vis.Owner_Name = us.Name;
                vis.Average_Visits = Countval;
                visilist.add(vis);
            }
         
        }
        
        
        return visilist;
    }
    
    
}