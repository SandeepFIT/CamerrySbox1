@isTest
public class FreezerMasterTriggerTest {

    @isTest
    static void testAfterInsertAndAfterUpdate() {
        // --- Create QR codes ---
        QR_Code__c qr1 = new QR_Code__c();
        QR_Code__c qr2 = new QR_Code__c();
        insert new List<QR_Code__c>{ qr1, qr2 };

        // Make sure Assigned__c is false initially
        List<QR_Code__c> qrInit = [
            SELECT Id, Assigned__c FROM QR_Code__c WHERE Id IN :new List<Id>{ qr1.Id, qr2.Id }
        ];
        for (QR_Code__c q : qrInit) {
            q.Assigned__c = false;
        }
        update qrInit;

        // --- Test AFTER INSERT branch ---
        Freezer_Master__c freezerInsert = new Freezer_Master__c(
           QR_Code_Lookup__c = qr1.Id
        );
        insert freezerInsert;

        // Verify Assigned__c got updated to true
        QR_Code__c qrCheck1 = [SELECT Assigned__c FROM QR_Code__c WHERE Id = :qr1.Id];
        System.assertEquals(true, qrCheck1.Assigned__c, 'QR1 should be assigned after insert');

        // --- Test AFTER UPDATE branch ---
        freezerInsert.QR_Code_Lookup__c = qr2.Id; // Change from qr1 → qr2
        update freezerInsert;

        // Verify qr2 is assigned and qr1 is unassigned
        Map<Id, QR_Code__c> qrMap = new Map<Id, QR_Code__c>(
            [SELECT Id, Assigned__c FROM QR_Code__c WHERE Id IN :new List<Id>{ qr1.Id, qr2.Id }]
        );

        System.assertEquals(false, qrMap.get(qr1.Id).Assigned__c, 'QR1 should be unassigned after update');
        System.assertEquals(true, qrMap.get(qr2.Id).Assigned__c, 'QR2 should be assigned after update');

        // --- Extra: Update without changing QR_Code_Lookup__c to cover "no change" branch ---
        freezerInsert.Brand__c = 'Voltas';
        update freezerInsert;

        // Ensure Assigned__c remains unchanged
        QR_Code__c qrCheck2 = [SELECT Assigned__c FROM QR_Code__c WHERE Id = :qr2.Id];
        System.assertEquals(true, qrCheck2.Assigned__c, 'QR2 should remain assigned');
    }
}