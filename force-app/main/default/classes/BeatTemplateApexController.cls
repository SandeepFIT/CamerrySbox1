/****************************************************************
* Class Name : BeatTemplateApexController
* Company : Fingertipplus
* Created Date : 23-12-2024
* @description : This class handles beat template-related operations, including
retrieval of Account, Leads, creating template customers, and updating the 
template customers.
* @author : Durga Prasad
* Used By : - BeatTemplateCmp
* Change Log:
* -----------------------------------------------------------------------------
* Ver | Author | Date | Description
* -----------------------------------------------------------------------------
* 1.0 | Durga Prasad | 23-12-2024 | Initial version
* -----------------------------------------------------------------------------
**************************************************************/
public class BeatTemplateApexController 
{
    /*
    wrapper class to store the beatTemplateDataList, Route list
    */
    public class DataBox {
        @AuraEnabled
        public List<BeatTemplateData> beatTemplateDataList {get; set;}
        @AuraEnabled
        public List<Route__c> routeList {get; set;}
    }
    /*
    wrapper class to store the visit information
    */
    public class BeatTemplateData {
        @AuraEnabled
        public String name {get; set;}
        @AuraEnabled
        public String recId {get; set;}
        @AuraEnabled
        public String recOwnerId {get; set;}
        @AuraEnabled
        public String recOwner {get; set;}
        @AuraEnabled
        public String masterType {get; set;}
        @AuraEnabled
        public String category {get; set;}
        @AuraEnabled
        public Boolean isSelected {get; set;}
        @AuraEnabled
        public String city {get; set;}
        @AuraEnabled
        public String routeID {get; set;}
        @AuraEnabled
        public String route {get; set;}
        @AuraEnabled
        public String distributor {get; set;}
        @AuraEnabled
        public String customerType {get; set;}
        @AuraEnabled
        public String customerPreference {get; set;}
        @AuraEnabled
        public String dayName {get; set;}
        @AuraEnabled
        public String visitId {get; set;}
        @AuraEnabled
        public String Id {get; set;}
    }

    /**
    * Method Name : getTemplateData
    * @description : Retrieves all active Accounts, Leads with the beat template selected Customers.
    * @parameters:
    - String day: Selected day.
    - String beatTemplateId: Beat Template Id.
    * @returns : DataBox: A wrapper class with template data and routes.
    */
    @AuraEnabled
    public static DataBox getTemplateData(String day, String beatTemplateId) 
    {
        // Get existing selected customers from beat template
        List<Template_Customer__c> beatTemplateCustomers = [
            SELECT Id, Name, Customer__c, Day__c, Beat_Template__c 
            FROM Template_Customer__c 
            WHERE Beat_Template__c = :beatTemplateId AND Customer__c != null AND Day__c =: day and Beat_Template__c != null
        ];
 
        Map<Id, Template_Customer__c> beatTemplateCustomerMap = new Map<Id, Template_Customer__c>();
        for (Template_Customer__c bt : beatTemplateCustomers) {
            beatTemplateCustomerMap.put(bt.Customer__c, bt);
        }

        // Get Beat Template Leads
        List<Template_Customer__c> beatTemplateLeads = [
            SELECT Id, Name, Lead__c, Day__c, Beat_Template__c 
            FROM Template_Customer__c 
            WHERE Beat_Template__c = :beatTemplateId AND Lead__c != null AND Day__c =: day and Beat_Template__c != null
        ];

        Map<Id, Template_Customer__c> beatTemplateLeadMap = new Map<Id, Template_Customer__c>();
        for (Template_Customer__c bt : beatTemplateLeads) {
            beatTemplateLeadMap.put(bt.Lead__c, bt);
        }

   
        // Fetch Accounts and Leads
        List<Account> accountList = [
            SELECT Id, Name, City__c, Customer_Type__c, Route__c, Customer_Preference__c, Route__r.Name, Owner.Name 
            FROM Account WHERE Customer_Type__c != null
        ];

        List<Lead__c> leadList = [
            SELECT Id, Name, Route__c, Route__r.Name, City__c, Lead_Type__c, Lead_Preference__c, Owner.Name 
            FROM Lead__c WHERE Route__c != null
        ];
        Beat_Template__c bt = new Beat_Template__c();
        if(beatTemplateId !='' && beatTemplateId != null)
        {
            bt = [SELECT Id,Name,OwnerId FROM Beat_Template__c WHERE Id=:beatTemplateId];
        }
        
        
        // Prepare data list
        List<BeatTemplateData> dbList = new List<BeatTemplateData>();

        // Process Leads
        for (Lead__c acc : leadList) {
            BeatTemplateData db = new BeatTemplateData();
            db.masterType = 'Lead';
            db.customerPreference = acc.Lead_Preference__c;
            db.recId = acc.Id;
            db.customerType = acc.Lead_Type__c;
            db.route = acc.Route__r.Name;
            db.routeID = acc.Route__c;
            db.recOwner = acc.Owner.Name;
            db.recOwnerId = bt.OwnerId != null ? bt.OwnerId :UserInfo.getUserId();
            db.name = acc.Name;
            db.city = acc.City__c;
            db.dayName = day;
            db.Id =beatTemplateLeadMap.containsKey(acc.Id) ? beatTemplateLeadMap.get(acc.Id).Id : null;
            db.isSelected = beatTemplateLeadMap.containsKey(acc.Id);
            dbList.add(db);
        }

        // Process Accounts
        for (Account acc : accountList) {
            BeatTemplateData db = new BeatTemplateData();
            db.masterType = acc.Customer_Type__c;
            db.recId = acc.Id;
            db.customerPreference = acc.Customer_Preference__c;
            db.customerType = acc.Customer_Type__c;
            db.route = acc.Route__r.Name;
            db.routeID = acc.Route__c;
            db.recOwner = acc.Owner.Name;
            db.recOwnerId = bt.OwnerId != null ? bt.OwnerId :UserInfo.getUserId();
            db.dayName = day;
            db.name = acc.Name;   
            db.city = acc.City__c;
            db.Id =beatTemplateCustomerMap.containsKey(acc.Id) ? beatTemplateCustomerMap.get(acc.Id).Id : null;
            db.isSelected = beatTemplateCustomerMap.containsKey(acc.Id);
            dbList.add(db);
        }

        // Fetch Routes
        List<Route__c> routesList = [SELECT Id, Name FROM Route__c];

        // Return DataBox
        DataBox dataBoxData = new DataBox();
        dataBoxData.beatTemplateDataList = dbList;
        dataBoxData.routeList = routesList;
        return dataBoxData;
    }
   
    /**
    * Method Name : createBeatPlans
    * @description : Saves the Beat Template, Template Customers.
    * @parameters:
    - Beat_Template__c BeatTemplateRecord: BeatTemplate record details .
    - List<BeatTemplateData> Leads: Template customer consisits of Leads.
    - List<BeatTemplateData> Dealers: Template customer consisits of dealer customers.
    - List<BeatTemplateData> Distributors: Template customer consisits of Distributors customers.
    - List<BeatTemplateData> ModrenTrade: Template customer consisits of Modern Trade customers.
    - List<String> deleteIds: Template Customer ids to delete.
    * @returns : String : Beat template id
    */
    @AuraEnabled
    public static string createBeatPlans(Beat_Template__c BeatTemplateRecord, List<BeatTemplateData> Leads,List<BeatTemplateData> Dealers,list<BeatTemplateData> Distributors,list<BeatTemplateData> ModrenTrade,List<String> deleteIds) {

        system.debug('dat:' + Leads);
        system.debug('accs:' + Dealers);
        system.debug('conts:' + Distributors);
        system.debug('deleteIds:' + deleteIds);
        
        
        if (BeatTemplateRecord.Name != null && BeatTemplateRecord.Id == null) {
            List<Beat_Template__c> existingTemplates = [
                SELECT Id FROM Beat_Template__c  WHERE Name = :BeatTemplateRecord.Name
            ];
            
            // Return error if a record already exists
            if (!existingTemplates.isEmpty()) {
                return 'Beat template Existed';
            }
        }
        
        set<string> deletedidsforinserting = new set<string>(deleteIds);
        if(deleteIds.size() > 0){
            List<Template_Customer__c> templateCustomers = [select id from Template_Customer__c where Id IN: deleteIds];
            delete templateCustomers;
        }
        upsert BeatTemplateRecord;
        
        List<Template_Customer__c> bList = new List<Template_Customer__c>();
        if(Leads.size() > 0){
            for(BeatTemplateData so: Leads){
                Template_Customer__c bl= new Template_Customer__c();
                if(so.Id != null && !deletedidsforinserting.contains(so.Id))
                {
                    bl.Id = so.Id;
                }
                bl.Day__c = so.dayName;
                bl.Customer_Type__c = 'Lead';
                bl.Lead__c = so.recId;
                bl.Beat_Template__c = BeatTemplateRecord.Id;
                bl.OwnerId=so.recOwnerId;
                bList.add(bl);    
            }    
        }
        if(Dealers.size() > 0){
            for(BeatTemplateData so: Dealers){
                Template_Customer__c bl= new Template_Customer__c();
                if(so.Id != null && !deletedidsforinserting.contains(so.Id))
                {
                    bl.Id = so.Id;
                }
                bl.Day__c = so.dayName;
                bl.Customer_Type__c = 'Dealer';
                bl.Beat_Template__c = BeatTemplateRecord.Id;
                bl.OwnerId=so.recOwnerId;
                bl.Customer__c = so.recId;
                bList.add(bl);    
            }    
        }
        if(Distributors.size() > 0){
            for(BeatTemplateData so: Distributors){
                Template_Customer__c bl= new Template_Customer__c();
                if(so.Id != null && !deletedidsforinserting.contains(so.Id))
                {
                    bl.Id = so.Id;
                }
                bl.Day__c = so.dayName;
                bl.Customer_Type__c = 'Distributor';
                bl.Beat_Template__c = BeatTemplateRecord.Id;
                bl.OwnerId=so.recOwnerId;
                bl.Customer__c = so.recId;
                bList.add(bl);    
            }    
        }
        if(ModrenTrade.size() > 0){
            for(BeatTemplateData so: ModrenTrade){
                Template_Customer__c bl= new Template_Customer__c();
                if(so.Id != null && !deletedidsforinserting.contains(so.Id))
                {
                    bl.Id = so.Id;
                }
                bl.Day__c = so.dayName;
                bl.Customer_Type__c = 'Modern Trade';
                bl.Beat_Template__c = BeatTemplateRecord.Id;
                bl.OwnerId=so.recOwnerId;
                bl.Customer__c = so.recId;
                bList.add(bl);    
            }    
        }
        upsert bList;  
        
        return BeatTemplateRecord.id;
    }
    
    /**
    * Method Name : getBeatRecords
    * @description : gets the beat template records.
    * @parameters:
    - String recordId : BeatTemplate recordId
    * @returns : String : Beat template record
    */
    @AuraEnabled
    public static Beat_Template__c getBeatRecords(String recordId) 
    {
        Beat_Template__c beatTemplate = [select id,Name from Beat_Template__c where id=:recordId];
        return beatTemplate;
    }
}