@isTest
public class QRCodePDFControllerTest {

    @isTest
    static void testWithSelectedRecords() {
        // Create QR Codes with only writable fields
        QR_Code__c qr1 = new QR_Code__c();
        QR_Code__c qr2 = new QR_Code__c();
        insert new List<QR_Code__c>{ qr1, qr2 };

        // Query them back to simulate StandardSetController selection
        List<QR_Code__c> qrRecords = [
            SELECT Id, Name, QR_Code__c FROM QR_Code__c WHERE Id IN :new List<Id>{ qr1.Id, qr2.Id }
        ];

        Test.startTest();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(qrRecords);
        ssc.setSelected(qrRecords);

        QRCodePDFController ctrl = new QRCodePDFController(ssc);
        Test.stopTest();

        System.assertEquals(2, ctrl.qrList.size(), 'Should have 2 records in the list');
        System.assertNotEquals(null, ctrl.lastQRId, 'Last QR Id should not be null');
    }

    @isTest
    static void testWithIdsParameter() {
        // Create QR Codes
        QR_Code__c qr1 = new QR_Code__c();
        QR_Code__c qr2 = new QR_Code__c();
        insert new List<QR_Code__c>{ qr1, qr2 };

        // Empty StandardSetController to trigger else block
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(new List<QR_Code__c>());

        // Set URL parameter
        Test.startTest();
        ApexPages.currentPage().getParameters().put('ids', qr1.Id + ',' + qr2.Id);

        QRCodePDFController ctrl = new QRCodePDFController(ssc);
        Test.stopTest();

        System.assertEquals(2, ctrl.qrList.size(), 'Should have 2 records from URL param');
    }

    @isTest
    static void testEmptyListCase() {
        // Empty StandardSetController without selected records or params
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(new List<QR_Code__c>());

        Test.startTest();
        QRCodePDFController ctrl = new QRCodePDFController(ssc);
        Test.stopTest();

        System.assertEquals(0, ctrl.qrList.size(), 'List should be empty');
        System.assertEquals(null, ctrl.lastQRId, 'LastQRId should remain null when list is empty');
    }
}