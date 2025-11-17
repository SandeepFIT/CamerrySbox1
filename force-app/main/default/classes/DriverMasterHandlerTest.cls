@isTest
public class DriverMasterHandlerTest {

    @testSetup
    static void setupData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];

        // Create Users (owners)
        User owner1 = new User(
            Username = 'owner1' + System.currentTimeMillis() + '@test.com',
            LastName = 'Owner1',
            Email = 'owner1@test.com',
            Alias = 'ow1',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        User owner2 = new User(
            Username = 'owner2' + System.currentTimeMillis() + '@test.com',
            LastName = 'Owner2',
            Email = 'owner2@test.com',
            Alias = 'ow2',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert new List<User>{owner1, owner2};

        // Vehicles
        Vehicle_Master__c vehicle1 = new Vehicle_Master__c(
            Name = 'Vehicle 1',
            Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 10,
            Tax_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(10),
            Advertisement_Expiry_Date__c = Date.today().addDays(10),
            Insurance_Expiry_Date__c = Date.today().addDays(10)
        );
        insert vehicle1;

        Vehicle_Master__c vehicle2 = new Vehicle_Master__c(
            Name = 'Vehicle 2',
            Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 15,
            Tax_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(10),
            Advertisement_Expiry_Date__c = Date.today().addDays(10),
            Insurance_Expiry_Date__c = Date.today().addDays(10)
        );
        insert vehicle2;

        // Drivers
        Driver_Master__c driver1 = new Driver_Master__c(
            Name = 'Driver 1',
            License_Type__c = 'LMV',
            OwnerId = owner1.Id
        );
        Driver_Master__c driver2 = new Driver_Master__c(
            Name = 'Driver 2',
            License_Type__c = 'LMV',
            OwnerId = owner1.Id
        );
        insert new List<Driver_Master__c>{driver1, driver2};

        // Insert trips **as owner1** to ensure owner2 has read access later
        System.runAs(owner1) {
            Trip__c trip1 = new Trip__c(
                Assigned_To__c = driver1.Id,
                Vehicle_Master__c = vehicle1.Id,
                Trip_Date__c = Date.today(),
                OwnerId = owner1.Id
            );
            Trip__c trip2 = new Trip__c(
                Assigned_To__c = driver2.Id,
                Vehicle_Master__c = vehicle2.Id,
                Trip_Date__c = Date.today(),
                OwnerId = owner1.Id
            );
            insert new List<Trip__c>{trip1, trip2};
        }
    }

    @isTest
    static void testOwnerChangeUpdatesTrips() {
        User newOwner = [SELECT Id FROM User WHERE LastName = 'Owner2' LIMIT 1];
        Driver_Master__c driver1 = [SELECT Id, OwnerId FROM Driver_Master__c WHERE Name = 'Driver 1' LIMIT 1];

        Map<Id, Driver_Master__c> oldMap = new Map<Id, Driver_Master__c>{ driver1.Id => driver1.clone(false, true, true, true) };

        // Run as new owner so they have permission
        System.runAs(newOwner) {
            driver1.OwnerId = newOwner.Id;
            Test.startTest();
            DriverMasterHandler.updateTripOwners(new List<Driver_Master__c>{driver1}, oldMap);
            Test.stopTest();
        }

        Trip__c trip = [SELECT Id, OwnerId FROM Trip__c WHERE Assigned_To__c = :driver1.Id LIMIT 1];
        System.assertEquals(newOwner.Id, trip.OwnerId, 'Trip owner should be updated');
    }

    @isTest
    static void testBulkOwnerChange() {
        User newOwner = [SELECT Id FROM User WHERE LastName = 'Owner2' LIMIT 1];
        List<Driver_Master__c> drivers = [SELECT Id, OwnerId FROM Driver_Master__c WHERE Name IN ('Driver 1','Driver 2')];
        Map<Id, Driver_Master__c> oldMap = new Map<Id, Driver_Master__c>();
        for (Driver_Master__c d : drivers) oldMap.put(d.Id, d.clone(false,true,true,true));

        System.runAs(newOwner) {
            for (Driver_Master__c d : drivers) d.OwnerId = newOwner.Id;

            Test.startTest();
            DriverMasterHandler.updateTripOwners(drivers, oldMap);
            Test.stopTest();
        }

        List<Trip__c> trips = [SELECT Id, OwnerId FROM Trip__c WHERE Assigned_To__c IN :drivers];
        for (Trip__c t : trips) {
            System.assertEquals(newOwner.Id, t.OwnerId, 'Trip owner should match updated driver owner');
        }
    }
}