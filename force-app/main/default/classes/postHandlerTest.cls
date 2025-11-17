@isTest
private class postHandlerTest 
{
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
    
    static testMethod void testmeth(){
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Area Sales Officer' LIMIT 1];
        
        User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User005';
        newUser.Email = 'testuser@example.com';
        newUser.Username = 'testww203424@example.com';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        newUser.LocaleSidKey = 'en_US';
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.ProfileId = testProfile.Id;
        newUser.LanguageLocaleKey = 'en_US';
        insert newUser;
        
          Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_12311121';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS11';
        
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c='tes12t1111122';
        insert acc;
        
        
        Product_Category__c pr = new Product_Category__c();
        pr.name='testcat';
        pr.Product_Category_Name__c='test';
        insert pr;
        
        
        Product__c prd=new Product__c();
        prd.Name='sample Product';
        prd.Product_Code__c='test1';
        //prd.ProductCode__c='test1';
        prd.Tax_Class__c = '18';
        prd.CGST_Code__c = '18';
        prd.SGST_Code__c='18';
        prd.Product_Category1__c=pr.id;
        prd.IGST_Code__c='18';
        insert prd;
        
        Order__c ord=new Order__c();
        ord.Order_Date__c= system.today();
        ord.Store__c = acc.id;
        ord.ownerId=newUser.id;
        insert ord;
        
        Order_Item__c orditem = new Order_Item__c();
        orditem.Product__c=prd.id;
        orditem.Order__c=ord.id;
        insert orditem;
        
        Order__c ords=new Order__c();
        ords.Order_Date__c= system.today();
        ords.Store__c = acc.id;
        ords.ownerId=newUser.id;
        insert ords;
        system.debug('ords '+ords);
        list<string>abc= new list<string>();
       

        
   
   
        
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"accessToken":"mockAccessToken123"}');
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));
        
    
        String validXML = '<?xml version="1.0" encoding="UTF-8"?><root><child attribute1="value1">Text</child></root>';
        String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
        
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 0,'trst'));
        
        TCSIntegrationController.generateAccessToken();  
        TCSIntegrationController.parseResponseXML(validXML);
             //postHandler.sendOrder(ord.Id);
        Test.StopTest();
        TCSIntegrationController.testMeth();
        TCSIntegrationController.getCategories();
        TCSIntegrationController.getSites();
        TCSIntegrationController.getAccount();
        
    }
   static testMethod void testmeth1(){
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Area Sales Officer' LIMIT 1];
        
        User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User005';
        newUser.Email = 'testuser@example.com';
        newUser.Username = 'testww203424@example.com';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        newUser.LocaleSidKey = 'en_US';
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.ProfileId = testProfile.Id;
        newUser.LanguageLocaleKey = 'en_US';
        insert newUser;
        
        Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_12311121';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS11';
        
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c='tes12t1111122';
        insert acc;
       
        
        Product_Category__c pr= new Product_Category__c();
        pr.Product_Category_Name__c='ad';
        insert pr;
            
        Product__c prd=new Product__c();
        prd.Name='sample Product';
   //     prd.ProductCode__c='test1';
        prd.Product_Code__c='test1';
            prd.Product_Category1__c=pr.id;
            prd.Tax_Class__c='18';
            prd.CGST_Code__c ='18%';
            prd.SGST_Code__c='18%';
            prd.IGST_Code__c='18%';
            insert prd;
        
        Order__c ord=new Order__c();
        ord.Order_Date__c= system.today();
        ord.Store__c = acc.id;
        ord.ownerId=newUser.id;
        insert ord;
        
        Order_Item__c orditem = new Order_Item__c();
        orditem.Product__c=prd.id;
        orditem.Order__c=ord.id;
        insert orditem;
        
        Order__c ords=new Order__c();
        ords.Order_Date__c= system.today();
        ords.Store__c = acc.id;
        ords.ownerId=newUser.id;
        insert ords;
        system.debug('ords '+ords);
        list<string>abc= new list<string>();
        String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
        
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 0,'trst'));
        Test.startTest();
        postHandler.sendOrder(ord.Id);
        Test.StopTest();
    }
    
    static testMethod void testmeth2(){
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Area Sales Officer' LIMIT 1];
        
        User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User005';
        newUser.Email = 'testuser@example.com';
        newUser.Username = 'testww203424@example.com';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        newUser.LocaleSidKey = 'en_US';
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.ProfileId = testProfile.Id;
        newUser.LanguageLocaleKey = 'en_US';
        insert newUser;
        
        
         Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_12311121';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS11';
        
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c='tes12t1111122';
        insert acc;
        
        Product_Category__c pr= new Product_Category__c();
        pr.Product_Category_Name__c='ad';
        insert pr;
            
        Product__c prd=new Product__c();
        prd.Name='sample Product';
      //  prd.ProductCode__c='test1';
        prd.Product_Code__c='test1';
            prd.Product_Category1__c=pr.id;
            prd.Tax_Class__c='18';
            prd.CGST_Code__c ='18%';
            prd.SGST_Code__c='18%';
            prd.IGST_Code__c='18%';
            insert prd;
        
        Order__c ord=new Order__c();
        ord.Order_Date__c= system.today();
        ord.Store__c = acc.id;
        ord.ownerId=newUser.id;
        insert ord;
        
        Order_Item__c orditem = new Order_Item__c();
        orditem.Product__c=prd.id;
        orditem.Order__c=ord.id;
        insert orditem;
        
        Order__c ords=new Order__c();
        
        ords.Store__c = acc.id;
        ords.ownerId=newUser.id;
        insert ords;
        system.debug('ords '+ords);
        list<string>abc= new list<string>();
        String expectedAccessToken1 = '{"access_token":"sampleAccessToken"}';
        String username = 'your_username';
        String password = 'your_password';
        Test.setMock(HttpCalloutMock.class, new FakeHttpResponseGenerator(expectedAccessToken1, 2000,'test'));
        
        postHandler.sendOrder(ord.Id);
        
        
    }
    
}