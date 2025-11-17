/****************************************************************
* Class Name : CreateNewBeatCmpApexController
* Company : Fingertipplus
* Created Date : 30-12-2024
* @description : This class handles the creation and updation of
                 beat, Beat Templates,days,visits
* @author : Durga Prasad
* Change Log:
* Used by : CreateNewBeatCmp
* -----------------------------------------------------------------------------
* Ver | Author | Date | Description
* -----------------------------------------------------------------------------
* 1.0 | Durga Prasad | 30-12-2024 | Initial version
* -----------------------------------------------------------------------------
******************************************************************/
public class CreateNewBeatCmpApexController 
{
    /*
    wrapper class to store the data
    */
    public class DataBox{ 
        @AuraEnabled
        public List<String> years {get; set;}
        @AuraEnabled
        public List<String> months {get; set;}
        @AuraEnabled
        public List<Beat_Template__c> beatTemplates {get; set;}
        @AuraEnabled
        public List<User> userList {get; set;}
        @AuraEnabled
        public ListView listviews {get; set;}
         @AuraEnabled
        public List<Visit__c> visits {get; set;}
        @AuraEnabled
        public List<Beat_Item__c> beatItems {get; set;}
        @AuraEnabled
        public Beat__c beat {get; set;}
        @AuraEnabled
        public String duplicateExisted {get; set;}
        @AuraEnabled
        public String EditAccess {get; set;}
        
    }
    /**
    * Method Name: getAllRecords
    * @author: Durga Prasad
    * @description: Retrieves required data such as users, beat templates, picklist values, 
    *               visits, and beat items. If a Beat ID is provided, it fetches related records.
    * @parameters: 
    * - String beatId : ID of the Beat__c record used to query existing beat templates, beat items, 
                        and visits related to the specified Beat Plan.
    * @return: DataBox : A wrapper class containing the following data:
                        - listviews: List views specific to the Beat__c object.
                        - years: Picklist values for the Year__c field.
                        - months: Picklist values for the Month__c field.
                        - userList: List of active users with hierarchical roles.
                        - visits: List of visits associated with the given Beat ID.
                        - beatItems: List of beat items related to the Beat Plan.
                        - beat: Beat Plan details such as month, year, and owner information.
                        - beatTemplates: Beat templates associated with the Beat Plan owner, 
                          including related template customers.
    */
    @AuraEnabled
    public static DataBox getAllRecords(String beatId){
        DataBox db = new DataBox();
        string currentuserId =UserInfo.getUserId();
        db.listviews = [SELECT Id, Name FROM ListView WHERE SobjectType = 'Beat__c' and Name='This Month' limit 1];
        db.years = getPicklistValuesForField('Beat__c','Year__c');
        db.months = getPicklistValuesForField('Beat__c','Month__c');
  
        String currentUserProfileName = [select Profile.Name from User where Id =:currentuserId ].Profile.Name;
        // Initialize the Set of User IDs with the current user
        Set<Id> userIds = new Set<Id>();
        userIds.add(currentUserId);  
        // Update the UserIds set if the user is not an Area Sales Officer or Area Sales Manager
        if (currentUserProfileName != 'Area Sales Officer' && currentUserProfileName != 'Area Sales Manager')
        {
            userIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentUserId);
        }
        
       
        db.userList = [select Id,Name,Profile.Name from User WHERE isactive = true and id in:UserIds order by 	Heirarchial_Number__c];
        System.debug('beatId---1'+beatId);
        if(beatId != null)
        {

            db.visits = [select Id,Week__c,Status__c,Visit_for__c,AccountName__c,Lead__c,Account1__c,Planned_Start_Time__c
                         from visit__c where Beat__c =:beatId ];
            db.beatItems = [select Id,Name,Week__c,Beat_Template__c,Beat_Template_Name__c,Start_Date__c,End_Date__c
                            from Beat_Item__c WHERE Beat_Plan__c =:beatId ];
            db.beat = [select Id,Name,Month__c,Year__c,Approver__c,Approval_Status__c,Select_Executive__c,Owner_Name__c,OwnerId from Beat__c WHERE Id =:beatId ];
            db.beatTemplates = [select Id,Name,(select Id,Name,Day__c,Customer_Type__c, Customer_Name__c,Lead__c,Customer__c
                                                from Template_Customers__r) from Beat_Template__c where OwnerId=:db.beat.OwnerId];
            
            User us = [select id,Profile.Name from User where Id =:UserInfo.getUserId()];
            
            db.EditAccess  = 'EDIT';
            if(db.beat.Approval_Status__c == 'Submitted')
            {
                db.EditAccess = ( db.beat.Approver__c == UserInfo.getUserId() || us.Profile.Name =='Admin' || 
                                 us.Profile.Name =='System Administrator') ? 'EDIT' : 'Submitted for Approval';
            }
            else if(db.beat.Approval_Status__c == 'Approved')
            {
                db.EditAccess  = 'Approved';
            }
        }
        
        return db;
    }
    /**
    * Method Name: getTemplateCustomers
    * @author: Durga Prasad
    * @description: To query the template customers for preivew of template
    * @parameters: 
    - String Id : Beat template Id
    * @return: list<Template_Customer__c> : Template customer list
    */
    @AuraEnabled
    public static list<Template_Customer__c> getTemplateCustomers(String Id){
        List<Template_Customer__c> TemplateCustomers = new  List<Template_Customer__c>();
        
        TemplateCustomers = [
            SELECT Id, Day__c, Customer_Type__c, Customer_Name__c
            FROM Template_Customer__c
            WHERE Beat_Template__c = :Id and Beat_Template__c!= null
        ];
        return TemplateCustomers;
        
    }
    /**
    * Method Name: getPicklistValuesForField
    * @author: Durga Prasad
    * @description: To get the picklist values as list
    * @parameters: 
    - String objectName: Sobject name
    - String fieldName: Sobject picklist field API name
    * @return: List<String> :  picklist values as a string list
    */
    private static List<String> getPicklistValuesForField(String objectName, String fieldName) {
        List<String> picklistValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
    /**
    * Method Name: createBeatPlans
    * @author: Durga Prasad
    * @description: To create and update Beat Plan, Beat Items, Days, and Visits.
    * @parameters: 
    - String beatId: ID of the Beat__c record to be created or updated.
    - String month: Month for which the Beat Plan is created or updated.
    - String year: Year for which the Beat Plan is created or updated.
    - String OwnerId: ID of the User (Owner) assigned to the Beat Plan.
    - List<Beat_Item__c> beatItems: List of Beat Items related to the Beat Plan.
    - List<Visit__c> visitsList: List of Visits related to the Beat Plan.
    - List<String> deleteIds: List of Visit IDs to be deleted before processing new or updated Visits.
    * @return: String : ID of the Beat__c record created or updated.
    */
    @AuraEnabled
    public static string createBeatPlans(String beatId, String month, String year, String OwnerId, List<Beat_Item__c> beatItems, List<Visit__c> visitsList, List<String> deleteIds) {
        Beat__c bt = new Beat__c();
        if (beatId != null) {
            bt.Id = beatId;
        }
        bt.Month__c = month;
        bt.Year__c = year;
        bt.Select_Executive__c = OwnerId;
        bt.OwnerId= OwnerId;
        upsert bt;
        
        for (Beat_Item__c btItem : beatItems) {
            if (String.isEmpty(btItem.Id) ) {
                btItem.OwnerId = OwnerId;
                btItem.Beat_Plan__c = bt.Id;
            }
        }
        upsert beatItems;
        
        Map<String, String> beatItemsMap = new Map<String, String>();
        for (Beat_Item__c btItem : beatItems) {
            beatItemsMap.put(btItem.Name, btItem.Id);
        }
        
        System.debug('beatId: ' + bt.Id);
        System.debug('visitsList: ' + visitsList);
        
        List<Day__c> dayList = [SELECT Id, Name, Beat__c, Date__c FROM Day__c WHERE Beat__c = :bt.Id];
        Map<Date, String> dayMap = new Map<Date, String>();
        
        if (dayList.isEmpty()) {
            Date fromDate = Date.newInstance(Integer.valueOf(bt.Year__c), Integer.valueOf(bt.Month__c), 1);
            Date toDate = fromDate.addMonths(1).addDays(-1);
            List<Day__c> newDays = new List<Day__c>();
            
            for (Integer i = 1; i <= toDate.day(); i++) {
                Day__c d = new Day__c();
                d.Beat__c = bt.Id;
                d.Date__c = Date.newInstance(toDate.year(), toDate.month(), i);
                d.Name = String.valueOf(d.Date__c);
                d.OwnerId= OwnerId;
                newDays.add(d);
            }
            
            if (!newDays.isEmpty()) {
                insert newDays;
                dayList = newDays;
            }
        }
        
        for (Day__c dy : dayList) {
            dayMap.put(dy.Date__c, dy.Id);
        }
        
        Set<String> deletedIdsForInserting = new Set<String>(deleteIds);
        if (!deleteIds.isEmpty()) {
            List<Visit__c> vislst = [SELECT Id FROM Visit__c WHERE Id IN :deleteIds];
            delete vislst;
        }
        
        List<Visit__c> bList = new List<Visit__c>();
        if (!visitsList.isEmpty()) {
            for (Visit__c so : visitsList) {
                Visit__c bl = new Visit__c();
                String recId = so.Lead__c != null ? so.Lead__c : so.Account1__c;
                system.debug('Date Aura'+so.Planned_Start_Time__c);
                Date visitDate = Date.valueOf(so.Planned_Start_Time__c);
                 system.debug('visitDate'+visitDate);
                String dayId = dayMap.containsKey(visitDate) ? dayMap.get(visitDate) : null;
                
                if (so.Id != null && !deletedIdsForInserting.contains(so.Id)) {
                    bl.Id = so.Id;
                }
                bl.EId__c = 'V' + recId + dayId + String.valueOf(DateTime.now().millisecond()) + 'T';
                bl.Status__c = so.Status__c;
                bl.Week__c = so.Week__c;
                bl.Beat_Item__c = beatItemsMap.containsKey(so.Week__c) ? beatItemsMap.get(so.Week__c) : null;
                bl.Visit_for__c = so.Visit_for__c;
                bl.Beat__c = bt.Id;
                bl.Day__c = dayId;
                bl.OwnerId = OwnerId;
                bl.Planned_Start_Time__c = so.Planned_Start_Time__c;
                bl.Lead__c = so.Lead__c;
                bl.Account1__c = so.Account1__c;
                bl.AccountName__c = so.AccountName__c;
                bList.add(bl);
            }
        }
        
        upsert bList;
        
        return bt.Id;
    }
     /**
    * Method Name: checkDuplicate
    * @author: Durga Prasad
    * @description: Checks for duplicate Beat Plans based on the provided month, year, and OwnerId.  
    *               Also retrieves Beat Templates associated with the given OwnerId.  
    * @parameters: 
    - String month: Month for which the Beat Plan is being checked.
    - String year: Year for which the Beat Plan is being checked.
    - String OwnerId: ID of the User (Owner) for whom the Beat Plan is being checked.
    * @return: DataBox : 
                - duplicateExisted: A string indicating whether a duplicate Beat Plan exists ('RecordExisted').
                - beatTemplates: A list of Beat Templates associated with the OwnerId, including related Template Customers.
    */
    @AuraEnabled
    public static DataBox checkDuplicate(String month, String year, String OwnerId) {
        DataBox db = new DataBox();
        string returnVal= '';
        string beatUniqueId = month+'_'+ year+'_'+ OwnerId;
        list<Beat__c> bt = [select id from Beat__c where Beat_Unique_Id__c=:beatUniqueId];
        if(!bt.isEmpty() )
        {
            returnVal = 'RecordExisted';
        }
        db.duplicateExisted=returnVal;
        db.beatTemplates = [select Id,Name,(select Id,Name,Day__c,Customer_Type__c, Customer_Name__c,Lead__c,Customer__c
                                            from Template_Customers__r) from Beat_Template__c where OwnerId=:OwnerId];
        return db;
    } 
}