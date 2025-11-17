@isTest
public class VehicleMasterTrigger_Test {
    
    /**
     * Utility: Create a second active user
     * - Uses the same Profile as running user (so object access is same)
     * - Prevents TRANSFER_REQUIRES_READ errors
     */
    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Id = :UserInfo.getProfileId()];
        User u = new User(
            FirstName = 'Test',
            LastName = 'User2',
            Email = 'user2' + System.currentTimeMillis() + '@example.com',
            Username = 'user2' + System.currentTimeMillis() + '@example.com',
            Alias = 'usr2',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }

    /**
     * ✅ Test single vehicle ownership change
     * Ensures related Trip__c owners update when Vehicle owner changes.
     */
    @isTest
    static void testSingleVehicleOwnerChange() {

        // Get current and new user
        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User u2 = createTestUser();

        // Create Vehicle record
        Vehicle_Master__c veh = new Vehicle_Master__c(
            Name = 'Vehicle A',
            Vehicle_Class__c = 'LMV',
            OwnerId = u1.Id,
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );
        insert veh;

        // Create related Trip records
        Trip__c t1 = new Trip__c(
            Vehicle_Master__c = veh.Id,
            Trip_Date__c = Date.today(),
            Status__c = 'Planned',
            OwnerId = u1.Id
        );
        Trip__c t2 = new Trip__c(
            Vehicle_Master__c = veh.Id,
            Trip_Date__c = Date.today().addDays(1),
            Status__c = 'Planned',
            OwnerId = u1.Id
        );
        insert new List<Trip__c>{ t1, t2 };

        // Update vehicle owner (trigger fires)
        Test.startTest();
        veh.OwnerId = u2.Id;
        update veh;
        Test.stopTest();

        // Verify all related Trips updated
        for (Trip__c t : [SELECT OwnerId FROM Trip__c WHERE Vehicle_Master__c = :veh.Id]) {
            System.assertEquals(u2.Id, t.OwnerId, 'Trip owner should match Vehicle owner');
        }
    }

    /**
     * ✅ Test bulk vehicle ownership change
     * Ensures bulk DML operations are handled correctly.
     */
    @isTest
    static void testBulkVehicleOwnerChange() {

        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User u2 = createTestUser();

        // Create two vehicles
        Vehicle_Master__c v1 = new Vehicle_Master__c(
            Name = 'Vehicle B',
            Vehicle_Class__c = 'LMV',
            OwnerId = u1.Id,
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );
        Vehicle_Master__c v2 = new Vehicle_Master__c(
            Name = 'Vehicle C',
            Vehicle_Class__c = 'LMV',
            OwnerId = u1.Id,
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );
        insert new List<Vehicle_Master__c>{ v1, v2 };

        // Create trips linked to both vehicles
        Trip__c t1 = new Trip__c(
            Vehicle_Master__c = v1.Id,
            Trip_Date__c = Date.today(),
            Status__c = 'Planned',
            OwnerId = u1.Id
        );
        Trip__c t2 = new Trip__c(
            Vehicle_Master__c = v2.Id,
            Trip_Date__c = Date.today().addDays(1),
            Status__c = 'Planned',
            OwnerId = u1.Id
        );
        insert new List<Trip__c>{ t1, t2 };

        // Bulk update vehicle owners
        Test.startTest();
        v1.OwnerId = u2.Id;
        v2.OwnerId = u2.Id;
        update new List<Vehicle_Master__c>{ v1, v2 };
        Test.stopTest();

        // Verify all related trips are updated
        for (Trip__c t : [
            SELECT OwnerId, Vehicle_Master__c 
            FROM Trip__c 
            WHERE Vehicle_Master__c IN :new List<Id>{ v1.Id, v2.Id }
        ]) {
            System.assertEquals(u2.Id, t.OwnerId, 'Trip owner must match Vehicle owner after bulk update');
        }
    }

    /**
     * ✅ Optional: Test insert scenario (trigger runs after insert)
     * Confirms no unexpected behavior occurs.
     */
    @isTest
    static void testVehicleInsertDoesNotFail() {

        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        Vehicle_Master__c veh = new Vehicle_Master__c(
            Name = 'Vehicle D',
            Vehicle_Class__c = 'LMV',
            OwnerId = u1.Id,
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );

        Test.startTest();
        insert veh;
        Test.stopTest();

        System.assertNotEquals(null, veh.Id, 'Vehicle record should insert successfully.');
    }
}