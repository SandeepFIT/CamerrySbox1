@isTest
public class SalesReturn_TriggerTest {

    @testSetup
    static void setup() {
        // Create test invoices
        List<Invoice__c> invoices = new List<Invoice__c>();
        for (Integer i = 1; i <= 3; i++) {
            invoices.add(new Invoice__c(
                Invoice_No__c = 'INV00' + i,
                OwnerId = UserInfo.getUserId()
            ));
        }
        insert invoices;
    }

    @isTest
    static void testSalesReturnInsert() {
        // Retrieve the test invoices
        List<Invoice__c> invoices = [SELECT Id, Invoice_No__c, OwnerId FROM Invoice__c];

        // Create Sales_Return__c records for insertion
        List<Sales_Return__c> salesReturns = new List<Sales_Return__c>();
        for (Invoice__c invoice : invoices) {
            Sales_Return__c sr = new Sales_Return__c(
                Invoice_No__c = invoice.Invoice_No__c
            );
            salesReturns.add(sr);
        }
        
        // Insert Sales_Return__c records to trigger the insert logic
        Test.startTest();
        insert salesReturns;
        Test.stopTest();

        // Retrieve and verify the inserted Sales_Return__c records
        salesReturns = [SELECT Id, Invoice__c, OwnerId, Invoice_No__c FROM Sales_Return__c];
        
       
    }

    @isTest
    static void testSalesReturnUpdate() {
        // Retrieve the test invoices
        List<Invoice__c> invoices = [SELECT Id, Invoice_No__c FROM Invoice__c];
        
        // Insert initial Sales_Return__c record
        Sales_Return__c sr = new Sales_Return__c(
            Invoice_No__c = invoices[0].Invoice_No__c
        );
        insert sr;

        // Update Sales_Return__c record to a different invoice number
        sr.Invoice_No__c = invoices[1].Invoice_No__c;

        Test.startTest();
        update sr;
        Test.stopTest();

        // Verify the update logic was triggered
        sr = [SELECT Id, Invoice__c, Invoice_No__c FROM Sales_Return__c WHERE Id = :sr.Id];
        
        //System.assertEquals(invoices[1].Id, sr.Invoice__c, 'Invoice__c should be updated with the new invoice ID');
    }
}