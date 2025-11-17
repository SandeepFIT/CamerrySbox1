public class DistributorTargetVSActualCtl {
    public class databox{
        
        @AuraEnabled public List<Account> lstCustomers;
        @AuraEnabled public  List<period__c>  Periods;
        @AuraEnabled public  string period;
        @AuraEnabled public  list<user> userList;
        @AuraEnabled public List<String> customerPref {get; set;} 
        @AuraEnabled public  string profileName;
        
    }
    public class TargetBox{
        @AuraEnabled public String Id;
        @AuraEnabled public  Decimal  Actual_Value;
        @AuraEnabled public  Decimal Target_Value;
        @AuraEnabled public  string Owner_Name;
        @AuraEnabled public  string Account_Name;
        @AuraEnabled public  string Account;
        @AuraEnabled public  Id OwnerId;
        @AuraEnabled public  string Custmer_Code;
        @AuraEnabled public  string Custmer_Preference;
        @AuraEnabled public  string Target_Logic;
    }
    public class TargetRecordsWrapper{
        @AuraEnabled public string ExeprofileId;
        @AuraEnabled public boolean editableDays;
        @AuraEnabled public string ManprofileId;
    }
    public class UserRecordsWrapper{
        @AuraEnabled public List<user> UserSelect;
        @AuraEnabled public List<user>  ManagerSelect;
        @AuraEnabled public string profileName;
    }
    
    //to get all data
    @AuraEnabled
    public static databox getData(){
        databox dx = new databox();
        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        //Date startYear = Date.newInstance(currentYear, 4, 1);
        Date startYear = Date.newInstance(currentDatetime.year(), cuMonth, 1);      
        Date endYear = Date.newInstance(currentYear+1, 3, 31);
        dx.Periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear order by Createddate ];
       
        string period = [select id  from Period__c where Start_Date__c <= TODAY and End_Date__c>= TODAY and section__c='Monthly' limit 1].Id;
        
        dx.period = period;
        
        
        
        string  userProfile=[select id, name from profile where name='System Administrator'].id;
        string  userProfileAdmin=[select id, name from profile where name='Admin'].id;
        string ad= userinfo.getprofileId();
        
        //for admin we are showing all the Users 
        if(ad == userProfile || ad == userProfileAdmin){
            // to show the New Admin Target Creation only for Admin

            dx.userList = [select Id,Name,ManagerId,Profile.Name,Manager.ManagerId from User where  isActive =true 
                     AND Profile.Name IN ('Area Sales Manager', 'Area Sales Officer', 
                                          'Regional Sales Manager', 'Zonal Sales Manager', 'System Administrator', 'Admin')
                     ORDER BY Heirarchial_Number__c DESC] ;  
          
        }
        else{
            // For other users we are showing his subordinate Users
            Id currentuserId = userinfo.getUserId();
            Set<ID> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);  
            
            dx.userList = [select Id,Name,ManagerId,Manager.ManagerId,Profile.Name from User where id in:UserIds 
                           order by Heirarchial_Number__c DESC];
            
        }

         
        dx.customerPref =getPicklistValuesForField('Account','Customer_Preference__c'); 
       
        // Get the current user's profile name
        dx.profileName = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId()].Profile.Name;
        
    

        return dx;
      
    }
    private static List<String> getPicklistValuesForField(String objectName, String fieldName) {
        List<String> picklistValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
    
    //to target items for this particular period
    @AuraEnabled
    public static list<TargetBox> getTargetActuals (string period){
        if(period == null)
        {
            period = [select id  from Period__c where Start_Date__c <= TODAY and End_Date__c>= TODAY and section__c='Monthly' limit 1].Id;
        } 
        // Getting all the Distributors
        list<Account> acclist = [select id,Owner.Id,Owner.Name,	Customer_Preference__c,Customer_Code__c, name,City__c
                                 from account where Customer_Type__c = 'Distributor' ];
        // Getting all the targetItens
        List<Target_Item__c> items = [select Id,Target__c,Target_Value__c,Actual_Value__c,Team_s_Target__c,Total_Actual__c,Achieved_Percentage__c,
                                      Target__r.Executive__c,Target__r.Executive__r.Name,Account__c,Account_Id__c,Account__r.Name,
                                      Account__r.Customer_Preference__c from Target_Item__c 
                                      where (Target__r.Period__c =:period or Parent__r.Target__r.Period__c =:period) and Account__c != null ];
        
        string targetloic =[select id from Target_Logic__c where Name=: label.TargetLogicName].id;
        
        //Creating map for Existing Targets with Account
        Map<Id,Target_Item__c> TargetItemMap = new Map<Id,Target_Item__c>();
        if(items.size()>0)
        {
            for(Target_Item__c tr : items){
                TargetItemMap.put(tr.Account__c,tr);
            }
        }
        
        
        //Creating Combined list of existing targetitems and Customer Record
        list<TargetBox> targetsCombined = new list<TargetBox>();
        for(Account acc: acclist)
        {
            TargetBox tr = new TargetBox();
            if(TargetItemMap.ContainsKey(acc.id))
            {
                Target_Item__c TrItem = TargetItemMap.get(acc.Id);
                tr.Id = TrItem.Id != null ? TrItem.Id :'' ;
                tr.Target_Value = TrItem.Target_Value__c;
                tr.Actual_Value= TrItem.Actual_Value__c != null ? TrItem.Actual_Value__c :0;
            }
            else
            {
                tr.Target_Value = 0;
                tr.Id = null ;
                tr.Actual_Value= 0;
            }
            tr.Account_Name = acc.Name;
            tr.Account=acc.id;
            tr.OwnerId = acc.Owner.Id;
            tr.Owner_Name= acc.Owner.Name;
            tr.Custmer_Code= acc.Customer_Code__c;
            tr.Target_Logic=targetloic;
            tr.Custmer_Preference = acc.Customer_Preference__c;
            targetsCombined.add(tr);
        }
        
        
        return targetsCombined;
        
    }
    
	//To save the target
    @AuraEnabled
    public static void SaveTarget (list<Target_Item__c> TargetItems){
        
        system.debug(TargetItems);
        
        if(TargetItems.size() >0)
        {
            upsert TargetItems;
        }
        
    }

}