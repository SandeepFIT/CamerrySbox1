@IsTest(SeeAllData=true)
public class TCSIntegrationControllerTest {
    @isTest
    public static void testMeth(){
         Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"accessToken":"mockAccessToken123"}');
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
        // Call the methods being tested without calling parseResponseXML
        TCSIntegrationController.getCategories();
        TCSIntegrationController.getSites();
             TCSIntegrationController.getProducts('CAM');
        TCSIntegrationController.getAccount();
         String validXML = '<?xml version="1.0" encoding="UTF-8"?><root><child attribute1="value1">Text</child></root>';
        String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
        
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 0,'trst'));
       
     //   TCSIntegrationController.generateAccessToken();  
         TCSIntegrationController.parseResponseXML(validXML);
        Test.StopTest();
        
         

      
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        
        public MockHttpResponseGenerator(HttpResponse response) {
            this.response = response;
        }
        
        public HttpResponse respond(HttpRequest req) {
            return response;
        }
    }  
    private class FakeHttpResponseGenerator implements HttpCalloutMock {
        private String responseBody;
        private Integer statusCode;
        private String endPoint;
        
        public FakeHttpResponseGenerator(String responseBody, Integer statusCode, string endPoint) {
            this.responseBody = responseBody;
            this.statusCode = statusCode;
            this.endPoint = endPoint;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setBody(responseBody);
            req.setEndpoint(endPoint);
            res.setStatusCode(statusCode);
            return res;
        }
    }
    
    @isTest
    public static void testMeth1(){
         Customer_Group__c gp = new   Customer_Group__c();

        gp.Name='Teat_12311';

        insert gp;

        

        Account acc = new Account();

        acc.Name = 'TEST CLASS';

        acc.Customer_Preference__c='Ice Cream';

        acc.Customer_Group__c=gp.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Code__c='test__001';
        insert acc;
       
        
        String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
        
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 0,'trst'));
        Test.startTest();
        TCSIntegrationController.getOutstanding(acc.id);
        Test.StopTest();
        
        
    
    }
    @isTest
    static void testApiResponseWrapper() {
        // Create test data
        String voucherNumber = 'Test Voucher';
        decimal dueAmount = 100.0;
        String overdueDays = '5';
        String partyCode = 'Test Party';
        String invoiceDueDate = Date.today().format();
        
        // Create an instance of ApiResponseWrapper
        TCSIntegrationController.ApiResponseWrapper wrapper = new TCSIntegrationController.ApiResponseWrapper();
        wrapper.Voucher_Number = voucherNumber;
        wrapper.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency = dueAmount;
        wrapper.OverDue_Days = overdueDays;
        wrapper.Party_Code = partyCode;
        wrapper.Invoice_Due_date = invoiceDueDate;
        
        // Verify that properties are set correctly
        System.assertEquals(voucherNumber, wrapper.Voucher_Number, 'Voucher number should match');
        System.assertEquals(dueAmount, wrapper.Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency, 'Due amount should match');
        System.assertEquals(overdueDays, wrapper.OverDue_Days, 'Overdue days should match');
        System.assertEquals(partyCode, wrapper.Party_Code, 'Party code should match');
        System.assertEquals(invoiceDueDate, wrapper.Invoice_Due_date, 'Invoice due date should match');
        
        
        
        Decimal totalQuantity = 100.00;
        String uomCode = 'EA';
        String itemType = 'Product';
        String itemCode = 'ITEM001';
        String itemCategoryCode = 'CAT001';
        String itemDescription = 'Test Item';
        String locationType = 'Warehouse';
        String location = 'Location A';
        
        // Create an instance of Stock1Wrapper
        TCSIntegrationController.stock1Wrapper wrapper2 = new TCSIntegrationController.stock1Wrapper();
        wrapper2.totalQuantity = totalQuantity;
        wrapper2.uomCode = uomCode;
        wrapper2.itemType = itemType;
        wrapper2.itemCode = itemCode;
        wrapper2.itemCategoryCode = itemCategoryCode;
        wrapper2.itemDescription = itemDescription;
        wrapper2.locationType = locationType;
        wrapper2.location = location;
        
        // Verify that properties are set correctly
        System.assertEquals(totalQuantity, wrapper2.totalQuantity, 'Total quantity should match');
        System.assertEquals(uomCode, wrapper2.uomCode, 'UOM code should match');
        System.assertEquals(itemType, wrapper2.itemType, 'Item type should match');
        System.assertEquals(itemCode, wrapper2.itemCode, 'Item code should match');
        System.assertEquals(itemCategoryCode, wrapper2.itemCategoryCode, 'Item category code should match');
        System.assertEquals(itemDescription, wrapper2.itemDescription, 'Item description should match');
        System.assertEquals(locationType, wrapper2.locationType, 'Location type should match');
        System.assertEquals(location, wrapper2.location, 'Location should match');
    }
    @isTest
    static void testGetOS() {
        
         Customer_Group__c gp = new   Customer_Group__c();

        gp.Name='Teat_12311';

        insert gp;

        

        Account acc = new Account();

        acc.Name = 'TEST CLASS';

        acc.Customer_Preference__c='Ice Cream';

        acc.Customer_Group__c=gp.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Code__c='test__001';
        insert acc;
        
        // Mock the HTTP callout response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        //     mockResponse.setBody('{"Data":[{"CardCode":"C0863", "ReferenceNo":"Ref001", "Division":"Division 1", "InvoiceDate":"2022-01-01", "BillAmt":100.00, "PendingAmt":50.00, "TotalDays":30, "Days_1_to_30":20, "Days_31_to_45":5, "Days_46_to_60":3, "Days_61_to_90":1, "Above_90_Days":1}]}');
        
        mockResponse.setBody('{"Data":[{"Voucher_Number":"C0863", "Outstanding_or_Unadjusted_Amount_Excluding_LC_in_Domestic_Currency":"200", "OverDue_Days":"200", "Invoice_Due_date":"2022-01-01", "Party_Code":"test231"}]}');
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
        Test.startTest();
        TCSIntegrationController.getOutstanding(acc.id);
        Test.stopTest();
        
        
    }
    
    
    @isTest
    static void testGetStock() {
        
         Customer_Group__c gp = new   Customer_Group__c();

        gp.Name='Teat_12311';

        insert gp;

        

        Account acc = new Account();

        acc.Name = 'TEST CLASS';

        acc.Customer_Preference__c='Ice Cream';

        acc.Customer_Group__c=gp.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Code__c='test__001';
        insert acc;
        
        // Mock the HTTP callout response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        //     mockResponse.setBody('{"Data":[{"CardCode":"C0863", "ReferenceNo":"Ref001", "Division":"Division 1", "InvoiceDate":"2022-01-01", "BillAmt":100.00, "PendingAmt":50.00, "TotalDays":30, "Days_1_to_30":20, "Days_31_to_45":5, "Days_46_to_60":3, "Days_61_to_90":1, "Above_90_Days":1}]}');
        
        mockResponse.setBody('{"access_token":"mockAccessToken123","Data":[{"CardCode":"C0863", "ReferenceNo":"Ref001", "Division":"Division 1", "InvoiceDate":"2022-01-01", "BillAmt":100.00, "PendingAmt":50.00, "TotalDays":30, "Days_1_to_30":20, "Days_31_to_45":5, "Days_46_to_60":3, "Days_61_to_90":1, "Above_90_Days":1}]}');
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
        Test.startTest();
        TCSIntegrationController.getStock('FRZR','NTPL Counter');
        Test.stopTest();
        
        
    }
    
     @isTest
    static void testSendOrder() {
        
        
        order__c ord = new order__c();
        insert ord;
        
        Order_Item__c ordItm = new Order_Item__c();
        ordItm.Order__c = ord.Id;
        insert ordItm;
        
        // Mock the HTTP callout response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        //     mockResponse.setBody('{"Data":[{"CardCode":"C0863", "ReferenceNo":"Ref001", "Division":"Division 1", "InvoiceDate":"2022-01-01", "BillAmt":100.00, "PendingAmt":50.00, "TotalDays":30, "Days_1_to_30":20, "Days_31_to_45":5, "Days_46_to_60":3, "Days_61_to_90":1, "Above_90_Days":1}]}');
        
        mockResponse.setBody('{"access_token":"mockAccessToken123","Data":[{"CardCode":"C0863", "ReferenceNo":"Ref001", "Division":"Division 1", "InvoiceDate":"2022-01-01", "BillAmt":100.00, "PendingAmt":50.00, "TotalDays":30, "Days_1_to_30":20, "Days_31_to_45":5, "Days_46_to_60":3, "Days_61_to_90":1, "Above_90_Days":1}]}');
        
         String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
       // Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 0,'trst'));
        Test.startTest();
        TCSIntegrationController.sendOrderMaster('{"orderData":"test"}',ord.id);
         TCSIntegrationController.testMeth();
        Test.stopTest();
        
        
    }
     @isTest
    static void testReceipt() {
          Customer_Group__c gp = new   Customer_Group__c();

        gp.Name='Teat_12311';

        insert gp;

        

        Account acc = new Account();

        acc.Name = 'TEST CLASS';

        acc.Customer_Preference__c='Ice Cream';

        acc.Customer_Group__c=gp.id;
        acc.Customer_Type__c='Distributor';
        acc.Price_Group__c='Distributer';
        acc.Customer_Code__c='test__001';
        insert acc;
        
        payment__c pp= new payment__c();
        insert pp;
            
        // Mock the HTTP callout response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        
        
        mockResponse.setBody('[{"Tax Amount(in DC)":"0.00","Name of the Customer":"Arvian Distributors","Other Charges Amount(in FC)":"","Cheque Clearance Date":"","Transaction Site Description":"Nutricreams Pvt Ltd Chelamattam","Ledger Account Description":"Axis Bank Account Number 922030056019898","Advance Receipt (Y/N)":"NO"}]');
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
        Test.startTest();
        TCSIntegrationController.getReceipts('22-1-2024','22-1-2024');
        Test.stopTest();
        
        
    }
     @isTest
    static void testInvoice() {

        // Mock the HTTP callout response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        
        
        mockResponse.setBody('{"data": [{"soDescription": "SUDHA","asnNumber": "","Invoice_Status":"Exported To GL","Party_Type":"Customer/Debtors","Invoice_No":"11", "transactionStatus": "Exported To GL","Invoice_Type":"Sales ( Commercial )","transactionNumber": "CMC/F25/1959","categoryCode": "New_Sales25","balanceAmount": "920.00000","transactionDate": "20/05/2024","eINVAcknowledgementNumber": "152418034691613","customerName": "S.P Agencies", "transactionType": "Sales ( Commercial )","site": "NTPL Chlm","ShipmentDescription": "SUDHA","invoiceReferenceNumber": "bb9d9a7b57831898598285eb22fa49f886ac420ccfe7ad22c9dbf72c0279297b","ewayBillNumber": "521653623261","einvoiceCancellationStatus": "NA","soNumber": "CSOF25/2021","shipmentNumber": "CSSF25/1938","receiptStatus": "Not Received"}]}');
        
        
         List<String> params = new List<String>{'param1', 'param2'};
        
        // Create an instance of the Queueable
     //   FutureSchedulerQueueable queueable = new FutureSchedulerQueueable(params);
        
        // Enqueue the Queueable
     ///   System.enqueueJob(queueable);
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        invoice__c inv=new invoice__c();
        inv.Invoice_No__c='1';
        insert inv;
         inv.Invoice_No__c='2';
        update inv;
        Invoice_item__c ini= new Invoice_item__c();
        
        Test.startTest();
        TCSIntegrationController.getInvoiceMaster('ac','22-1-2024','22-1-2024','10','00');
        Test.stopTest();
        
        TCSIntegrationController.callInvoices('2025-10-20');
    }
}