public class TargetVSActualCtrl {
    
    public static List<Account> accs = new List<Account>();
    public static List<User> users = new List<User>();
    public class userBox{
        @AuraEnabled
        public  list<user> userList;
        @AuraEnabled public boolean adminLogin;   
        @AuraEnabled
        public  string period;
        @AuraEnabled
        public  string UserProfileName;
    }

    public TargetVSActualCtrl(){
        String uid = UserInfo.getUserId();
        Set<ID> Userids = RoleHeirarchyUtility.getRoleSubordinateUsers(uid);
        users = [select Id,Name,ManagerId,Manager.ManagerId from User where isActive=true and id in: Userids Order by Heirarchial_Number__c desc];
        accs = [select Id,Name,OwnerId,Customer_Type__c,	Customer_Preference__c from Account where OwnerId IN:users and Customer_Type__c = 'Distributor'];
    }
    @AuraEnabled
    public static List<Account> getAccounts(){
        TargetVSActualCtrl tr = new TargetVSActualCtrl();
        accs = [select Id,Name,OwnerId,	Customer_Preference__c from Account where OwnerId IN:users and Customer_Type__c = 'Distributor'];
        return accs;
        
    }
    @AuraEnabled
    public static List<period__c> getPeriods(){
        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        //Date startYear = Date.newInstance(currentYear, 4, 1);
        Date startYear = Date.newInstance(currentDatetime.year(), cuMonth, 1);      
        Date endYear = Date.newInstance(currentYear+1, 3, 31);
        
        
        List<period__c> periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear order by Createddate ];
        for(period__c s:periods){
            system.debug('periods '+s);
        }
        // desc limit 12
        return periods;
    }
    @AuraEnabled
    public static userBox getUsers(){
        userBox ub= new userBox();
        ub.adminLogin=false;
        string  userProfile=[select id, name from profile where name='System Administrator'].id;
        string  userProfileAdmin=[select id, name from profile where name='Admin'].id;
        string ad= userinfo.getprofileId();
        
        ub.UserProfileName=[select name from profile where id=:userinfo.getprofileId()].name;
        ub.period = [select id  from Period__c where Start_Date__c <= TODAY and End_Date__c>= TODAY and section__c='Monthly' limit 1].Id;
        
        
       
        
        //for admin we are showing all the Users 
        if(ad == userProfile || ad == userProfileAdmin){
            // to show the New Admin Target Creation only for Admin
            ub.adminLogin=true;
            users = [select Id,Name,ManagerId,Profile.Name,Manager.ManagerId,RSM_ZSM__c from User where  isActive =true 
                     AND Profile.Name IN ('Area Sales Manager', 'Area Sales Officer', 
                                          'Regional Sales Manager', 'Zonal Sales Manager', 'System Administrator', 'Admin')
                     ORDER BY Heirarchial_Number__c DESC] ;  
            ub.userList=users;
        }
        else{
            // For other users we are showing his subordinate Users
            String uid = UserInfo.getUserId();
            users = [select Id,Name,ManagerId,Manager.ManagerId,Profile.Name,RSM_ZSM__c from User where Id=:uId or ManagerId =:uId or Manager.ManagerId =:uId
                    order by Heirarchial_Number__c DESC];
            ub.userList=users;
        }
        return ub;
        
    }
    @AuraEnabled
    public static List<Target_Logic__c> getLogics(){
        return  [SELECT Id, Name, Target_Type__c, Object__c, Field__c, SOQL_Query__c, Formula__c, Product__c, Product_Category__c, Account_Type__c
                 FROM Target_Logic__c where isActive__c=true ];
    }
    @AuraEnabled
    public static List<Target_Item__c> getTargetActuals(String period){
        if(period == null || period == ''){
            period = [select id  from Period__c where Start_Date__c <= TODAY and End_Date__c>= TODAY and section__c='Monthly'].Id;
        }
        TargetVSActualCtrl tr = new TargetVSActualCtrl();
        system.debug('getTargetActualsusers  '+users);
        system.debug(accs);
        //here for TargetVsAcutal we are resticuting the Total sales Target Logic
        string targetloic =[select id from Target_Logic__c where Name=: label.TargetLogicName].id;
        
        List<Target_Item__c> items = [select Id,Target__c,Target_Value__c,TargetCloned__c, Actual_Value__c,Self_Target__c,Team_s_Actual__c,
                                      Team_s_Target__c,Total_Actual__c,Target_Logic__c,
                                      Target_Logic__r.Name,Achieved_Percentage__c,Target__r.Executive__c,Executive_Id__c,
                                      Target__r.Executive__r.Name,Parent__c,Account__c,Account_Id__c,Account__r.Name,Account__r.Customer_Preference__c from Target_Item__c where (Target__r.Period__c =:period or Parent__r.Target__r.Period__c =:period)
                                      and (Target__r.Executive__c IN:users OR Account__c IN:accs ) and Target_Logic__c !=: targetloic  order by Target_Logic__r.Name];
        system.debug('Items=====  '+items);
        system.debug('period  '+period);
        return items;
        
    }
    @AuraEnabled
    public static List<Target_Item__c> saveTargets(String targetList, string selctdperiod){ 
        List<Target_Item__c> targetItemList = (List<Target_Item__c>)JSON.deserialize( targetList, List<Target_Item__c>.class);
        system.debug(targetItemList);
        system.debug(targetItemList.size());
        TargetVSActualCtrl tr1 = new TargetVSActualCtrl();
        //Selected Period Targers we are fetching --> Durga --> Target Record map we are creating
        Map<String,Target__c> targetsMap = new Map<String,Target__c>();
        for(Target__c tr:[select Id,Name,Executive__c,Period__c from Target__c where Executive__c IN:users and Period__c =:selctdperiod ]){
            targetsMap.put(tr.Executive__c, tr);
        }
        //================================================================================================================
        List<Target_Item__c> itemsToUpdate = new  List<Target_Item__c>();
        map<string,Target__c> newTarget = new  map<string,Target__c>();
        List<Target__c> targetList11 = new List<Target__c>();
        List<Target_Item__c> trgsToBeCreated = new  List<Target_Item__c>();
        set<Id> ParentTargetIds = new  set<Id>();
        
        for(Target_Item__c itm:targetItemList){
            //system.debug(itm);
            if(itm.Target_Value__c != null && itm.Target_Value__c != 0){
                ParentTargetIds.add(itm.Parent__c);
                Target_Item__c item1 = new Target_Item__c();
                item1.Target_Logic__c = itm.Target_Logic__c;
                item1.Target_Value__c = itm.Target_Value__c;
                item1.Parent__c = itm.Parent__c;
                if(itm.Executive_Id__c != null)
                {
                    item1.ownerId = itm.Executive_Id__c;
                }
                
                //If Alredy This Item is existed and and when we updated any target value             
                if(itm.Id != null){
                    item1.Id = itm.Id;
                }
                //For Distributor Target
                if(itm.Account_Id__c != null){
                    item1.Account__c = itm.Account_Id__c;
                }
                
 				//For this Target item Already a Traget existed 
 				//here we are removing the Customer Target for Updating due to in single transection multiple updates happening
                if(targetsMap.containsKey(itm.Executive_Id__c) && itm.Account_Id__c == null ){
                    if(itm.Target__c == null)
                        item1.Target__c = targetsMap.get(itm.Executive_Id__c).Id;
                    itemsToUpdate.add(item1);
                }
                else{
                    trgsToBeCreated.add(item1);
                    if(!newTarget.containsKey(itm.Executive_Id__c) && !targetsMap.containsKey(itm.Executive_Id__c)){
                        Target__c tr = new Target__c();
                        tr.Executive__c = itm.Executive_Id__c;
                        if(itm.Executive_Id__c != null)
                        {
                            tr.ownerId = itm.Executive_Id__c;
                        }
                        tr.Period__c = selctdperiod;
                        system.debug(tr.ownerId +'='+ itm.Executive_Id__c);  
                        newTarget.put(itm.Executive_Id__c,tr);
                    }
                }
            }
        }  
        system.debug('New ItemsTO update before'+itemsToUpdate);
        if(itemsToUpdate.size()>0)
        {
            system.debug('entered==217');
            //here we are updating old Target Items.
            upsert itemsToUpdate;
        }
        
        //=======================================================================================================================
        //here we are creating Target Records for New TargetItems.
        database.upsert(newTarget.values(),false);
       
        targetsMap.clear();
        itemsToUpdate.clear();
        system.debug('New ItemsTO update After'+itemsToUpdate);
        for(Target__c tr:[select Id,Name,Executive__c,Period__c from Target__c where Executive__c IN:users and Period__c =:selctdperiod ]){
            targetsMap.put(tr.Executive__c, tr);
        }
        //here for new TargetItems we are adding inserted target rec id 
        for(Target_Item__c itm : trgsToBeCreated){
            if(targetsMap.containsKey(itm.ownerId))
            itm.Target__c = targetsMap.get(itm.ownerId).Id;
            itemsToUpdate.add(itm);
        }
        system.debug('New TargetItems'+trgsToBeCreated);
        system.debug('New ItemsTO update'+itemsToUpdate);
        //here we are inserting New Target Items.
        upsert itemsToUpdate;
        
        if(ParentTargetIds.size()>0)
        {
            List<Target_Item__c> parentRecordsToUpdate = [select Id,TargetCloned__c from Target_Item__c where id in :ParentTargetIds];
            for(Target_Item__c tr :parentRecordsToUpdate)
            {
                tr.TargetCloned__c=true; 
            }
            update parentRecordsToUpdate;
        }
        
         string targetloic =[select id from Target_Logic__c where Name=: label.TargetLogicName].id;
        
        List<Target_Item__c> items = [  select Id,Target__c,Target_Value__c,TargetCloned__c, Actual_Value__c,Self_Target__c,Team_s_Actual__c,
                                      Team_s_Target__c,Total_Actual__c,Target_Logic__c,
                                      Target_Logic__r.Name,Achieved_Percentage__c,Target__r.Executive__c,Executive_Id__c,
                                      Target__r.Executive__r.Name,Parent__c,Account__c,Account_Id__c,Account__r.Name,Account__r.Customer_Preference__c from Target_Item__c where (Target__r.Period__c =:selctdperiod or Parent__r.Target__r.Period__c =:selctdperiod)
                                      and (Target__r.Executive__c IN:users OR Account__c IN:accs )  and Target_Logic__c !=: targetloic  order by Target_Logic__r.Name];
        
      
        return items;
        
    }
 
}