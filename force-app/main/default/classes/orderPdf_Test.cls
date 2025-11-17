@isTest
public class orderPdf_Test {

    public static testmethod void mymethod(){
        
        User uu = [select Id,Name from User where Id=:userinfo.getUserId()];

        List<Order__c> lac = new List<Order__c>();  
        Account ac = new Account();
        ac.Name='abb ltd';
        //insert ac;

        
        Order__c qt = new Order__c();
        qt.Account__c=ac.Id;
        lac.add(qt);

        insert lac;
        
        
        Order_item__c oi= new Order_item__c();
        oi.Order__c=qt.id;
        insert oi;
            
            
        test.startTest();
        blob b = blob.valueof('error');
        pageReference pf=page.SendOrderMail;
       test.setCurrentPage(pf);
        ApexPages.currentPage().getParameters().put('id',lac[0].id );
        ApexPages.StandardController sc = new ApexPages.StandardController(lac[0]);
        SendemailfromOrd cp = new SendemailfromOrd(sc);
        cp.toadd='rahul@gmail.com';
        cp.tomail='anil@gmail.com';
        cp.attname = 'gcfkhgvc';
 
         cp.attbody = b;
      
        cp.emailBody='hi sir';
        cp.ccAdd = new String[]{'abc','def'};
        
        cp.sendEmail();
        
        pageReference pf1=page.orderPdf;
        test.setCurrentPage(pf1);
        ApexPages.currentPage().getParameters().put('id',lac[0].id );
        ApexPages.StandardController sc1 = new ApexPages.StandardController(lac[0]);
        orderPDFView cpa = new orderPDFView(sc1);
        test.stopTest();
        
    }


    @isTest
    public static void testOrderPDFRedirectController() {
        // Set up the parameters for the test
        String testRecordId = '0012x000003XyzQAAS'; // Example record ID
        String testRedirectUrl = 'https://example.com/redirectPage';

        // Simulate setting the parameters in a Visualforce page
        ApexPages.currentPage().getParameters().put('id', testRecordId);
        ApexPages.currentPage().getParameters().put('redirectUrl', testRedirectUrl);

        // Instantiate the controller
        orderPDFRedirectController controller = new orderPDFRedirectController();

        // Verify that the controller has correctly set the properties
        System.assertEquals(testRecordId, controller.recordId, 'Record ID should match the test value.');
        System.assertEquals(testRedirectUrl, controller.redirectUrl, 'Redirect URL should match the test value.');
    
}

}