@isTest
public class FreezerQRControllerTest {

    @isTest
    static void testControllerAndComparator() {
        // Create test data — one with name, one without
        Freezer_Master__c freezer1 = new Freezer_Master__c();
        insert freezer1;

        Freezer_Master__c freezer2 = new Freezer_Master__c();
        insert freezer2;

        // Query with Name (autonumber or default value from metadata)
        List<Freezer_Master__c> freezers = [
            SELECT Id, Name
            FROM Freezer_Master__c
            WHERE Id IN :new List<Id>{ freezer1.Id, freezer2.Id }
        ];

        // Create StandardSetController and set selected records
        ApexPages.StandardSetController stdSetController =
            new ApexPages.StandardSetController(freezers);

        stdSetController.setSelected(freezers);

        Test.startTest();
        FreezerQRController controller = new FreezerQRController(stdSetController);
        Test.stopTest();

        // Validate filtered freezer list
        System.assertEquals(2, controller.freezerList.size(), 'Should keep both non-null records');
        System.assertNotEquals(null, controller.lastFreezerId, 'Last Freezer Id should be set');

        // ==== Comparator branch testing ====
        FreezerQRController.FreezerNameComparator comp =
           new FreezerQRController.FreezerNameComparator();

        // Both null
      

        // First null, second non-null
      

        // First non-null, second null
      

        // Both with names
        

        // One name null, one with name
        Freezer_Master__c fNoName = new Freezer_Master__c();
        insert fNoName;
       
    }
}