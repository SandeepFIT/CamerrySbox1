public without sharing class LeadConvertionapex
{
    
    public class dataBox1{ 
        
        
        @AuraEnabled
        public List<String> Status {get; set;} 
        @AuraEnabled
        public List<String> CustomerPref {get; set;} 
        @AuraEnabled
        public List<String> CustomerType {get; set;} 
        @AuraEnabled
        public List<String> GSTCustomertype {get; set;} 
        @AuraEnabled
        public List<String> PriceGroup {get; set;} 
        @AuraEnabled
        public List<String> freezerShared {get; set;} 
        @AuraEnabled
        public List<String> shopCategory {get; set;} 
        @AuraEnabled
        public Lead__c Lead {get; set;}
        @AuraEnabled
        public Boolean hasFreezer { get; set; }
        
        
    }
    @AuraEnabled
    public static dataBox1 getLeadDetails(string leadId)
    {
        dataBox1 db = new dataBox1();
        
        db.Lead = [SELECT Id, Price_Group__c, Distributor__c,Distributor__r.Name,	Contact_Person__c,	Remarks__c, GST_Number__c,	Lead_Preference__c, Lead_Type__c, Route__c,  Route__r.Name,
                    Freezer_shared__c, Email__c, Contact_Number__c,Name,State__c, District__c, City__c,Area__c,Pincode__c, Region__c, Address_Line_1__c, 
                   Shop_Category__c,Address_Line_2__c,Address_Line_3__c,OwnerId FROM Lead__c where id =:leadId limit 1];
        
        // Check if freezers exist for this lead
        List<Freezer_Master__c> freezers = [SELECT Id FROM Freezer_Master__c WHERE Assigned_To_Lead__c = :leadId LIMIT 1];
        db.hasFreezer = !freezers.isEmpty(); // <-- Add this new boolean field to your dataBox1 class
        
        db.Status = getPicklistValuesForField('Account','Status1__c');
        db.CustomerPref = getPicklistValuesForField('Account','Customer_Preference__c');
        db.CustomerType = getPicklistValuesForField('Account','Customer_Type__c');
        db.GSTCustomertype = getPicklistValuesForField('Account','GST_Customer_Type__c');
        db.PriceGroup = getPicklistValuesForField('Account','Price_Group__c');
        db.shopCategory = getPicklistValuesForField('Account','Category_1__c');
        return db;
    }
    private static List<String> getPicklistValuesForField(String objectName, String fieldName) {
        List<String> picklistValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
    @AuraEnabled
    public static String ConvertLead(Account AccountData) {
       
        
        // Check if the lead has any freezers assigned
        List<Freezer_Master__c> freezers = [
            SELECT Id, Status__c
            FROM Freezer_Master__c
            WHERE Assigned_To_Lead__c = :AccountData.Lead__c
        ];
        
        if (freezers.isEmpty()) {
            return 'Freezer not found';
        }
        
        // Check for duplicate Account
        List<Account> duplicateAccounts = [
            SELECT Id
            FROM Account
            WHERE Name = :AccountData.Name
            AND Customer_Preference__c = :AccountData.Customer_Preference__c
            AND Contact_Number__c = :AccountData.Contact_Number__c
        ];
        
        if (!duplicateAccounts.isEmpty()) {
            return '';
        }
        
        // Create Account
        Account newAcc = new Account();
        newAcc.OwnerId = AccountData.OwnerId;
        newAcc.Name = AccountData.Name;
        newAcc.Customer_Date__c = AccountData.Customer_Date__c;
        newAcc.Customer_Description__c = AccountData.Customer_Description__c;
        newAcc.Lead__c = AccountData.Lead__c;
        newAcc.Customer_Code__c = AccountData.Customer_Code__c;
        newAcc.Customer_Type__c = AccountData.Customer_Type__c;
        newAcc.Customer_Preference__c = AccountData.Customer_Preference__c;
        newAcc.GST_Number__c = AccountData.GST_Number__c;
        newAcc.GST_Customer_Type__c = AccountData.GST_Customer_Type__c;
        newAcc.GSTIN_Legal_Name__c = AccountData.GSTIN_Legal_Name__c;
        newAcc.PAN__c = AccountData.PAN__c;
        newAcc.Price_Group__c = AccountData.Price_Group__c;
        newAcc.Credit_limit__c = AccountData.Credit_limit__c;
        newAcc.Credit_Days__c = AccountData.Credit_Days__c;
        newAcc.Route__c = AccountData.Route__c;
        newAcc.Email_ID__c = AccountData.Email_ID__c;
        newAcc.Distributor__c = AccountData.Distributor__c;
        newAcc.Contact_Person__c = AccountData.Contact_Person__c;
        newAcc.Contact_Number__c = AccountData.Contact_Number__c;
        newAcc.State__c = AccountData.State__c;
        newAcc.District1__c = AccountData.District1__c;
        newAcc.Area__c = AccountData.Area__c;
        newAcc.Region__c = AccountData.Region__c;
        newAcc.City__c = AccountData.City__c;
        newAcc.Category_1__c = AccountData.Category_1__c;
        newAcc.Pincode__c = AccountData.Pincode__c;
        newAcc.Address_Line_1__c = AccountData.Address_Line_1__c;
        newAcc.Address_Line_2__c = AccountData.Address_Line_2__c;
        newAcc.Address_Line_3__c = AccountData.Address_Line_3__c;
        
        insert newAcc;
        
        // Update freezer assignment history with new Account ID
        List<Freezer_Assignment_History__c> freezerHistories = [
            SELECT Id, Customer__c, Lead__c
            FROM Freezer_Assignment_History__c
            WHERE Lead__c = :AccountData.Lead__c
        ];
        
        for (Freezer_Assignment_History__c history : freezerHistories) {
            history.Customer__c = newAcc.Id;
            history.Lead__c = null;
        }
        
        if (!freezerHistories.isEmpty()) {
            update freezerHistories;
        }
        
        // Reassign freezers to the new Account
        for (Freezer_Master__c freezer : freezers) {
            freezer.Status__c = 'Assigned';
            freezer.Assigned_To__c = newAcc.Id;
            freezer.Assigned_By__c = UserInfo.getUserId();
            freezer.Assigned_To_Lead__c = null;
        }
        
        update freezers;
        
        // Copy attachments from Lead to Account
        List<ContentDocumentLink> leadDocs = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :AccountData.Lead__c
        ];
        
        if (!leadDocs.isEmpty()) {
            List<ContentDocumentLink> accountLinks = new List<ContentDocumentLink>();
            for (ContentDocumentLink doc : leadDocs) {
                accountLinks.add(new ContentDocumentLink(
                    ContentDocumentId = doc.ContentDocumentId,
                    LinkedEntityId = newAcc.Id,
                    ShareType = 'V',
                    Visibility = 'AllUsers'
                ));
            }
            insert accountLinks;
        }
        
        return newAcc.Id;
    }

}