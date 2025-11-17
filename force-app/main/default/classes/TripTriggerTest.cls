@isTest
public class TripTriggerTest {

    // Test Setup
    @testSetup
    static void setupData() {
        // Vehicle valid
        Vehicle_Master__c vehicleValid = new Vehicle_Master__c(
            Name = 'Valid Vehicle',
            Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 10,
            Tax_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(10),
            Advertisement_Expiry_Date__c = Date.today().addDays(10),
            Insurance_Expiry_Date__c = Date.today().addDays(10)
        );
        insert vehicleValid;

        // Vehicle expired (for expiry validations)
        Vehicle_Master__c vehicleExpired = new Vehicle_Master__c(
            Name = 'Expired Vehicle',
             Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 15,
            Tax_Expiry_Date__c = Date.today().addDays(-1),
            Pollution_Expiry_Date__c = Date.today().addDays(-1),
            Advertisement_Expiry_Date__c = Date.today().addDays(-1),
            Insurance_Expiry_Date__c = Date.today().addDays(-1)
        );
        insert vehicleExpired;

        // A user to act as driver (use standard user profile)
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User driver = new User(
            Username = 'driveruser@test.com' + System.currentTimeMillis(),
            LastName = 'Driver',
            Email = 'driveruser@test.com',
            Alias = 'driv',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert driver;
    }

    @isTest
    static void testIncentiveCopyAndValidTrip() {
        Vehicle_Master__c v = [SELECT Id, Incentive_per_Km__c FROM Vehicle_Master__c WHERE Name = 'Valid Vehicle' LIMIT 1];

        Trip__c trip = new Trip__c(
          
            Vehicle_Master__c = v.Id,
            Trip_Date__c = Date.today()
        );
        insert trip;

        Trip__c insertedTrip = [SELECT Incentive_per_Km__c FROM Trip__c WHERE Id = :trip.Id];
        System.assertEquals(v.Incentive_per_Km__c, insertedTrip.Incentive_per_Km__c, 'Incentive should be copied');
    }

    @isTest
    static void testVehicleExpiryValidations() {
        Vehicle_Master__c v = [SELECT Id FROM Vehicle_Master__c WHERE Name = 'Expired Vehicle' LIMIT 1];

        Trip__c trip = new Trip__c(
         
            Vehicle_Master__c = v.Id,
            Trip_Date__c = Date.today()
        );

        // Expect DML exception due to addError
        Boolean hasError = false;
        try {
            insert trip;
        } catch (DmlException e) {
            hasError = true;
        }
        System.assert(hasError, 'Trip insert should fail due to expired vehicle dates');
    }

    @isTest
    static void testDuplicateVehicleAndDriverAndUserValidation() {
        Vehicle_Master__c v = [SELECT Id FROM Vehicle_Master__c WHERE Name = 'Valid Vehicle' LIMIT 1];
        User driver = [SELECT Id FROM User WHERE LastName = 'Driver' LIMIT 1];

        // Insert first valid trip
        Trip__c t1 = new Trip__c(
           
            Vehicle_Master__c = v.Id,
            //Assigned_To__c = driver.Id,
            Trip_Date__c = Date.today()
        );
        insert t1;

        // Try inserting duplicate trip with same vehicle
        Trip__c t2 = new Trip__c(
           
            Vehicle_Master__c = v.Id,
            Trip_Date__c = Date.today()
        );
        Boolean vehicleError = false;
        try {
            insert t2;
        } catch (DmlException e) {
            vehicleError = true;
        }
        System.assert(vehicleError, 'Duplicate vehicle should cause error');

        // Try inserting duplicate trip with same driver
        Trip__c t3 = new Trip__c(
         
            Assigned_To__c = driver.Id,
            Trip_Date__c = Date.today()
        );
        Boolean driverError = false;
        try {
            insert t3;
        } catch (DmlException e) {
            driverError = true;
        }
        System.assert(driverError, 'Duplicate driver should cause error');

        // Try inserting duplicate trip for same Owner
        Trip__c t4 = new Trip__c(
           
            Trip_Date__c = Date.today()
        );
        Boolean userError = false;
        try {
            insert t4;
        } catch (DmlException e) {
            userError = true;
        }
        System.assert(userError, 'Duplicate user trip should cause error');
    }

    @isTest
    static void testAfterUpdateDistanceCalculation() {
        Vehicle_Master__c v = [SELECT Id FROM Vehicle_Master__c WHERE Name = 'Valid Vehicle' LIMIT 1];

        Trip__c t = new Trip__c(
           
            Vehicle_Master__c = v.Id,
            Trip_Date__c = Date.today(),
            Clock_In_Location__Latitude__s = 12.9716,
            Clock_In_Location__Longitude__s = 77.5946,
            Clock_Out_Location__Latitude__s = 12.9716,
            Clock_Out_Location__Longitude__s = 77.5946
        );
        insert t;

        // Update with changed clock out location
        t.Clock_Out_Location__Latitude__s = 13.0000;
        Test.startTest();
        //System.Label.ActivateGMapAPI = 'True'; // mock label
        update t;
        Test.stopTest();

     
    }
}