@IsTest
private class SerialNumberQRFromAuraControllerTest {

    @IsTest
    static void testNoIdsProvided() {
        Test.startTest();
        // No ids param
        ApexPages.currentPage().getParameters().clear();
        SerialNumberQRFromAuraController ctrl = new SerialNumberQRFromAuraController();
        String result = ctrl.getZplData();
        Test.stopTest();

        System.assertEquals('No IDs provided.', result, 'Should return message when no ids are passed');
    }

    @IsTest
    static void testInvalidIdsProvided() {
        Test.startTest();
        // Pass invalid Ids
        ApexPages.currentPage().getParameters().put('ids', 'NotAValidId1, 12345');
        SerialNumberQRFromAuraController ctrl = new SerialNumberQRFromAuraController();
        String result = ctrl.getZplData();
        Test.stopTest();

        System.assertEquals('No valid record IDs found.', result, 'Should handle invalid ids gracefully');
    }

    @IsTest
    static void testValidOddNumberOfRecords() {
        // Create 3 QR_Code__c records (odd)
        List<QR_Code__c> qrList = new List<QR_Code__c>();
        for (Integer i = 0; i < 3; i++) {
            qrList.add(new QR_Code__c());
        }
        insert qrList;

        // Pass their Ids as param
        String idString = String.join(new List<String>{ qrList[0].Id, qrList[1].Id, qrList[2].Id }, ',');
        ApexPages.currentPage().getParameters().put('ids', idString);

        Test.startTest();
        SerialNumberQRFromAuraController ctrl = new SerialNumberQRFromAuraController();
        String zpl = ctrl.getZplData();
        Test.stopTest();

        System.assertNotEquals('', zpl, 'ZPL should not be empty');
        System.assert(zpl.contains(qrList[0].Id), 'ZPL should contain first record Id');
        System.assert(zpl.contains(qrList[2].Id), 'ZPL should contain last odd record Id');
    }

    @IsTest
    static void testValidEvenNumberOfRecords() {
        // Create 4 QR_Code__c records (even)
        List<QR_Code__c> qrList = new List<QR_Code__c>();
        for (Integer i = 0; i < 4; i++) {
            qrList.add(new QR_Code__c());
        }
        insert qrList;

        // Pass their Ids as param
        String idString = String.join(new List<String>{ qrList[0].Id, qrList[1].Id, qrList[2].Id, qrList[3].Id }, ',');
        ApexPages.currentPage().getParameters().put('ids', idString);

        Test.startTest();
        SerialNumberQRFromAuraController ctrl = new SerialNumberQRFromAuraController();
        String zpl = ctrl.getZplData();
        Test.stopTest();

        System.assertNotEquals('', zpl, 'ZPL should not be empty');
        System.assert(zpl.contains(qrList[1].Id), 'ZPL should contain second record Id');
        System.assert(zpl.contains(qrList[3].Id), 'ZPL should contain last even record Id');
    }
}