@isTest
private class SingleQRControllerTest {
    
    @testSetup
    static void setupData() {
        // Create a sample QR record
        QR_Code__c qr = new QR_Code__c(
           
        );
        insert qr;
    }
    
    @isTest
    static void testControllerAndZPL() {
        // Get the QR record
        QR_Code__c qr = [SELECT Id, Name FROM QR_Code__c LIMIT 1];

        // Create a page reference and set parameters
        PageReference pageRef = Page.SingleQRController; 
        // ⚠️ Replace with your actual Visualforce Page name
        pageRef.getParameters().put('id', qr.Id);
        Test.setCurrentPage(pageRef);

        // Create StandardController
        ApexPages.StandardController sc = new ApexPages.StandardController(qr);

        Test.startTest();
        // Instantiate your controller
        SingleQRController controller = new SingleQRController(sc);
        
        // Call getZPLData
        String zplData = controller.getZPLData();
        Test.stopTest();

        System.assertNotEquals(null, controller.qr, 'QR should not be null');
        System.assert(zplData.contains('^XA'), 'ZPL should contain ^XA');
        System.assert(zplData.contains(qr.Name), 'ZPL should contain QR name');
    }
}