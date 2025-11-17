@isTest
public class TripQuickActionController_Test {

    // -----------------------------
    // 🧩 Utility Methods
    // -----------------------------
    private static Vehicle_Master__c createVehicle(String name, String vehicleClass) {
        Vehicle_Master__c v = new Vehicle_Master__c(
            Name = name,
            Vehicle_Class__c = vehicleClass,
            Next_Service_Due_Date__c = Date.today().addDays(-1),
            Advertisement_Expiry_Date__c = Date.today().addDays(-5),
            Insurance_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(20),
            Tax_Expiry_Date__c = Date.today().addDays(30)
        );
        insert v;
        return v;
    }

    private static Driver_Master__c createDriver(String name, String licenseType) {
        Driver_Master__c d = new Driver_Master__c(
            Name = name,
            License_Type__c = licenseType,
            License_expiry_date__c = Date.today().addYears(1)
        );
        insert d;
        return d;
    }

    private static Trip__c createTrip(Id vehicleId, Id driverId, Date tripDate) {
        Trip__c t = new Trip__c(
            Vehicle_Master__c = vehicleId,
            Assigned_To__c = driverId,
            Trip_Date__c = tripDate,
            Status__c = 'Planned' // ✅ Ensure this value exists in your org’s picklist
        );
        insert t;
        return t;
    }

    // -----------------------------
    // 🧪 TEST METHODS
    // -----------------------------

    @isTest
    static void testGetExistingTripDetails_NoListView() {
        Vehicle_Master__c v = createVehicle('VehicleTest', 'LMV');
        Driver_Master__c d = createDriver('DriverTest', 'LMV');
        Trip__c trip = createTrip(v.Id, d.Id, Date.today());

        Test.startTest();
        TripQuickActionController.TripDetailsWrapper result =
            TripQuickActionController.getExistingTripDetails(trip.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Wrapper should not be null');
        System.assertNotEquals(null, result.trip, 'Trip inside wrapper should not be null');
        System.assertEquals(trip.Id, result.trip.Id, 'Trip ID should match');
    }

    @isTest
    static void testGetTripsForVehicle() {
        Vehicle_Master__c v = createVehicle('Vehicle1', 'HMV');
        Driver_Master__c d = createDriver('Driver1', 'HMV');
        Trip__c t1 = createTrip(v.Id, d.Id, Date.today());
        Trip__c t2 = createTrip(v.Id, d.Id, Date.today().addDays(1));

        Test.startTest();
        List<Trip__c> trips = TripQuickActionController.getTrips('Vehicle', v.Id, t1.Id);
        Test.stopTest();

        System.assert(!trips.isEmpty(), 'Trips should be returned');
        System.assertEquals(1, trips.size(), 'Should exclude current trip');
    }

    @isTest
    static void testGetTripsForDriver() {
        Vehicle_Master__c v = createVehicle('Vehicle2', 'LMV');
        Driver_Master__c d = createDriver('Driver2', 'HMV');
        Trip__c t = createTrip(v.Id, d.Id, Date.today());

        Test.startTest();
        List<Trip__c> trips = TripQuickActionController.getTrips('Driver', d.Id, null);
        Test.stopTest();

        System.assert(!trips.isEmpty(), 'Trips should exist for driver');
    }

    @isTest
    static void testGetTripsInvalidType() {
        Test.startTest();
        List<Trip__c> trips = TripQuickActionController.getTrips('InvalidType', 'SomeId', null);
        Test.stopTest();

        System.assertEquals(0, trips.size(), 'Invalid record type should return empty list');
    }

    @isTest
    static void testIsDriverCompatible() {
        Vehicle_Master__c v1 = createVehicle('LMV Vehicle', 'LMV');
        Vehicle_Master__c v2 = createVehicle('HMV Vehicle', 'HMV');
        Driver_Master__c d1 = createDriver('LMV Driver', 'LMV');
        Driver_Master__c d2 = createDriver('HMV Driver', 'HMV');

        Test.startTest();
        Boolean res1 = TripQuickActionController.isDriverCompatible(v1.Id, d1.Id);
        Boolean res2 = TripQuickActionController.isDriverCompatible(v1.Id, d2.Id);
        Boolean res3 = TripQuickActionController.isDriverCompatible(v2.Id, d2.Id);
        Boolean res4 = TripQuickActionController.isDriverCompatible(v2.Id, d1.Id);
        Test.stopTest();

        System.assert(res1, 'LMV vehicle with LMV driver should be compatible');
        System.assert(res2, 'LMV vehicle with HMV driver should be compatible');
        System.assert(res3, 'HMV vehicle with HMV driver should be compatible');
        System.assert(!res4, 'HMV vehicle with LMV driver should NOT be compatible');
    }

    @isTest
    static void testValidateVehicleExpiry() {
        Vehicle_Master__c v = createVehicle('ExpiryVehicle', 'LMV');

        Test.startTest();
        String result = TripQuickActionController.validateVehicleExpiry(v.Id);
        Test.stopTest();

        System.assert(result.contains('Next Service Due Date'), 'Should detect expired date(s)');
    }

    @isTest
    static void testValidateVehicleExpiryInvalidVehicle() {
        Test.startTest();
        String result = TripQuickActionController.validateVehicleExpiry(null);
        Test.stopTest();

        System.assertEquals('Invalid vehicle.', result, 'Should return invalid vehicle message');
    }

    @isTest
    static void testExceptionHandlingGetExistingTripDetails() {
        Boolean caught = false;
        Test.startTest();
        try {
            TripQuickActionController.getExistingTripDetails('a00XX0000001234'); // invalid Id
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();

        System.assert(caught, 'Should throw AuraHandledException for invalid trip Id');
    }
}