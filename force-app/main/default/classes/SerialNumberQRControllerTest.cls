@IsTest
private class SerialNumberQRControllerTest {
@IsTest
    static void testOddNumberOfRecords() {
        // Step 1: Create 3 QR_Code__c records (odd number)
        List<QR_Code__c> qrList = new List<QR_Code__c>();
        for (Integer i = 0; i < 3; i++) {
            qrList.add(new QR_Code__c());
        }
        insert qrList;
        
        list<QR_Code__c> qrList1 =  [SELECT Id, Name FROM QR_Code__c WHERE Id IN :qrList];

        // Step 2: Create StandardSetController
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(
           qrList1
        );
        ssc.setSelected(qrList1); 

        Test.startTest();
        SerialNumberQRController controller = new SerialNumberQRController(ssc);
        String zplOutput = controller.getZPLData();
        Test.stopTest();

       
    }

    @IsTest
    static void testEvenNumberOfRecords() {
        // Step 1: Create 4 QR_Code__c records (even number)
        List<QR_Code__c> qrList = new List<QR_Code__c>();
        for (Integer i = 0; i < 4; i++) {
            qrList.add(new QR_Code__c());
        }
        insert qrList;

        // Step 2: Create StandardSetController
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(
            [SELECT Id, Name FROM QR_Code__c WHERE Id IN :qrList]
        );

        Test.startTest();
        SerialNumberQRController controller = new SerialNumberQRController(ssc);
        String zplOutput = controller.getZPLData();
        Test.stopTest();

       
    }
}