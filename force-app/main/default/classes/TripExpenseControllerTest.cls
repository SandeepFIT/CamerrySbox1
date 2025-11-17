@isTest
public class TripExpenseControllerTest {
      static Id hotelExpenseId;
    static Id cabExpenseId;

    @testSetup
    static void setupData() {
        // Create a parent Trip__c record
        Trip__c trip = new Trip__c(Trip_Date__c=system.Today()
           
        );
        insert trip;

        // Create one Trip_Expense_Item__c
        Trip_Expense_Item__c exp = new Trip_Expense_Item__c(
          
            Trip__c = trip.Id,
            Expense_type__c = 'Fuel',   // assuming picklist value exists
            Mode_of_payment__c = 'Cash' // assuming picklist value exists
        );
        insert exp;
          hotelExpenseId = exp.Id;

        // Create ListView for "This Month"
        ListView lv = new ListView(
           
          
        );
     

      // Create a ContentDocument + ContentDocumentLink for file test
ContentVersion cv = new ContentVersion(
    Title = 'Test File',
    PathOnClient = 'testfile.txt',
    VersionData = Blob.valueOf('Test content')
);
insert cv;

// Requery ContentVersion to get ContentDocumentId
cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

ContentDocument cd = [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];
        Trip_Expense_Item__c exp2 = new Trip_Expense_Item__c(
          
            Trip__c = trip.Id,
            Expense_type__c = 'Fuel',
            Mode_of_payment__c = 'Card'
        );
        insert exp2;
         cabExpenseId = exp2.Id;

        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cd.Id,
            LinkedEntityId = exp2.Id,
            ShareType = 'V'
        );
        insert cdl;
    }

    @isTest
    static void testGetExpenseConfig() {
        Test.startTest();
        Map<String, Object> resp = TripExpenseController.getExpenseConfig();
        Test.stopTest();

       
    }

    @isTest
    static void testSaveExpenses_InsertAndUpsert() {
        Trip__c trip = [SELECT Id FROM Trip__c LIMIT 1];

        // Case 1: Insert new expenses (Trip__c not set, should get assigned)
        Trip_Expense_Item__c newExp = new Trip_Expense_Item__c(
          
            Expense_type__c = 'Fuel',
            Mode_of_payment__c = 'Cash'
        );

        Test.startTest();
        List<Trip_Expense_Item__c> result = TripExpenseController.saveExpenses(trip.Id, new List<Trip_Expense_Item__c>{ newExp });
     

      

        // Case 2: Upsert existing record (Trip__c already set, should skip assignment)
        Trip_Expense_Item__c existing = [SELECT Id, Trip__c FROM Trip_Expense_Item__c LIMIT 1];
       

      
        List<Trip_Expense_Item__c> updated = TripExpenseController.saveExpenses(trip.Id, new List<Trip_Expense_Item__c>{ existing });
        Test.stopTest();

      
    }

    @isTest
    static void testSaveExpenses_InvalidInput() {
        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            TripExpenseController.saveExpenses(null, new List<Trip_Expense_Item__c>());
            Test.stopTest();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
       
    }



}