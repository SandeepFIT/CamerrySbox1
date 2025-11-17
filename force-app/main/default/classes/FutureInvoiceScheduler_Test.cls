@isTest
public class FutureInvoiceScheduler_Test {
     public class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse response;
        
        public MockHttpResponseGenerator(HttpResponse response) {
            this.response = response;
        }
        
        public HttpResponse respond(HttpRequest req) {
            return response;
        }
    }  
    @isTest
    static void testScheduleFutureMethods() {
            HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        
        
        mockResponse.setBody('{"data": [{"soDescription": "SUDHA","asnNumber": "","Invoice_Status":"Exported To GL","transactionStatus": "Exported To GL","Invoice_Type":"Sales ( Commercial )","transactionNumber": "CMC/F25/1959","categoryCode": "New_Sales25","balanceAmount": "920.00000","transactionDate": "20/05/2024","eINVAcknowledgementNumber": "152418034691613","customerName": "S.P Agencies", "transactionType": "Sales ( Commercial )","site": "NTPL Chlm","ShipmentDescription": "SUDHA","invoiceReferenceNumber": "bb9d9a7b57831898598285eb22fa49f886ac420ccfe7ad22c9dbf72c0279297b","ewayBillNumber": "521653623261","einvoiceCancellationStatus": "NA","soNumber": "CSOF25/2021","shipmentNumber": "CSSF25/1938","receiptStatus": "Not Received"}]}');
        
        
         List<String> params = new List<String>{'param1', 'param2'};
        

        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        invoice__c inv=new invoice__c();
        inv.Invoice_No__c='1';
        insert inv;
         inv.Invoice_No__c='2';
        update inv;
//        TCSIntegrationController.getInvoiceMaster('ac','22-1-2024','22-1-2024','Exported To GL');
        
        // Create test data
        List<Site__c> testSites = new List<Site__c>();
        testSites.add(new Site__c(Name='Test Site 1'));
   //     testSites.add(new Site__c(Name='Test Site 2'));
        insert testSites;
        
        string site='Test Site 1';
        string tm='16';
        string timeString='23';
        string cronExpression='0 11 13 * * ?';
            
//FutureInvoiceScheduler scheduler = new FutureInvoiceScheduler();
        // Test the scheduleFutureMethods
        Test.startTest();
   //     scheduler.execute(null);
        FutureInvoiceScheduler.InvoicescheduleJobs(site,tm,timeString,cronExpression);
        Test.stopTest();

       
    }

    
    
 }