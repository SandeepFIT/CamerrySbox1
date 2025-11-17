@isTest
public class VehicleMasterHandler_Test {
    
    // Utility to create second active user
    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile LIMIT 1]; // Picks ANY valid profile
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

    @isTest
    static void testSingleOwnerChange() {

        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User u2 = createTestUser();

        Vehicle_Master__c veh = new Vehicle_Master__c(
            Name = 'Vehicle A',
            OwnerId = u1.Id,
            Vehicle_Class__c = 'LMV',
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );
        insert veh;

        Trip__c t1 = new Trip__c(Vehicle_Master__c = veh.Id, Trip_Date__c = Date.today(), Status__c = 'Planned', OwnerId = u1.Id);
        Trip__c t2 = new Trip__c(Vehicle_Master__c = veh.Id, Trip_Date__c = Date.today().addDays(1), Status__c = 'Planned', OwnerId = u1.Id);
        insert new List<Trip__c>{ t1, t2 };

        Test.startTest();
        veh.OwnerId = u2.Id;
        update veh;
        Test.stopTest();

        for (Trip__c t : [SELECT OwnerId FROM Trip__c WHERE Vehicle_Master__c = :veh.Id]) {
            System.assertEquals(u2.Id, t.OwnerId, 'Trip owner should sync with vehicle owner');
        }
    }

    @isTest
    static void testBulkOwnerChange() {

        User u1 = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User u2 = createTestUser();

        Vehicle_Master__c v1 = new Vehicle_Master__c(
            Name = 'Vehicle B',
            OwnerId = u1.Id,
            Vehicle_Class__c = 'LMV',
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );

        Vehicle_Master__c v2 = new Vehicle_Master__c(
            Name = 'Vehicle C',
            OwnerId = u1.Id,
            Vehicle_Class__c = 'LMV',
            Insurance_Expiry_Date__c = Date.today().addMonths(6),
            Tax_Expiry_Date__c = Date.today().addMonths(6),
            Pollution_Expiry_Date__c = Date.today().addMonths(1)
        );

        insert new List<Vehicle_Master__c>{ v1, v2 };

        Trip__c t1 = new Trip__c(Vehicle_Master__c = v1.Id, Trip_Date__c = Date.today(), Status__c = 'Planned', OwnerId = u1.Id);
        Trip__c t2 = new Trip__c(Vehicle_Master__c = v2.Id, Trip_Date__c = Date.today().addDays(1), Status__c = 'Planned', OwnerId = u1.Id);
        insert new List<Trip__c>{ t1, t2 };

        Test.startTest();
        v1.OwnerId = u2.Id;
        v2.OwnerId = u2.Id;
        update new List<Vehicle_Master__c>{ v1, v2 };
        Test.stopTest();

        for (Trip__c t : [
            SELECT OwnerId FROM Trip__c WHERE Vehicle_Master__c IN :new List<Id>{ v1.Id, v2.Id }
        ]) {
            System.assertEquals(u2.Id, t.OwnerId, 'Bulk update must sync all trip owners');
        }
    }
}