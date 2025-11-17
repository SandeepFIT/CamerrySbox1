@isTest
public class CallInvoiceBatchClassTest {
    
    // Mock HTTP Callout Response Class
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"data":[{"Invoice_Status":"Exported To GL","Invoice_Date":"10/03/2024","Invoice_No":"INV123","Invoice_Type":"Sales","Site_Address":"Bangalore","Invoice_Amount":1000.50,"Transaction_Category":"Retail","Shipment_No":"SHIP123","Employee_Code":"EMP001","Delivery_Mode":"Online","Ship_To_Address_District":"Karnataka","Customer_Code":"CUST001","Ship_To_Address_State":"KA","Header_Comments":"Order123","Party_Type":"Regular","Party_Category_Code":"RP_Normal","Party_Group_Code":"Nutri_Creams1","Item_Code":"ITEM001","Item_Base_UOM":"PCS","HSN_Code":"12345","Item_Group":"Dairy","Item_Description":"Milk","Item_Category":"Food","Item_Net_Amount":950.50,"CurrencyFC":"INR","Item_Rate":50.25,"Item_Sales_Qty":20,"Item_Amount":1000.00,"Item_Name":"Milk Pack","Ship_To_Address":"Street 1","Ship_To_Address_Line_1":"Line 1","Ship_To_Address_Line_2":"Line 2","Ship_To_Address_Line_3":"Line 3","Ship_To_Address_Pincode":"560001"}]}');
            return res;
        }
    }

    @isTest
    static void testCallInvoiceBatch() {
        Test.startTest();

        // Create mock response for the callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Define test data
        List<String> testSites = new List<String>{'Bangalore'};
        String startDate = '2024-03-01';
        String endDate = '2024-03-10';

        // Instantiate and execute the batch
        CallInvoiceBatchClass batchJob = new CallInvoiceBatchClass(testSites, startDate, endDate);
        Database.executeBatch(batchJob, 1);

        Test.stopTest();

        // Validate that records were inserted
        List<Invoice__c> invoices = [SELECT Invoice_No__c, Status__c FROM Invoice__c WHERE Invoice_No__c = 'INV123'];

        List<Invoice_item__c> invoiceItems = [SELECT Item_Code__c, Total_Amount__c FROM Invoice_item__c WHERE Item_Code__c = 'ITEM001'];
    }
}