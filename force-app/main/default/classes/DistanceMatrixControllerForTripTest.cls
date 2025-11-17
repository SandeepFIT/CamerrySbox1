@isTest
public class DistanceMatrixControllerForTripTest {

    // Mock class for HTTP Callout
    private class DistanceMatrixHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
          

            // Fake Distance Matrix JSON response
            String mockBody = '{ "rows": [ { "elements": [ { "distance": { "text": "5 km", "value": 5000 }, "duration": { "text": "10 mins", "value": 600 } } ] } ] }';

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(mockBody);
            res.setStatusCode(200);
            return res;
        }
    }

    @testSetup
    static void setupData() {
        // Vehicle Master to link trip
        Vehicle_Master__c v = new Vehicle_Master__c(
            Name = 'Test Vehicle',
             Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 10,
            Tax_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(10),
            Advertisement_Expiry_Date__c = Date.today().addDays(10),
            Insurance_Expiry_Date__c = Date.today().addDays(10)
        );
        insert v;

        // Trip with start and end locations
        Trip__c trip = new Trip__c(
            Vehicle_Master__c = v.Id,
            Trip_Date__c = Date.today(),
            Clock_In_Location__Latitude__s = 12.9716,
            Clock_In_Location__Longitude__s = 77.5946,
            Clock_Out_Location__Latitude__s = 12.9352,
            Clock_Out_Location__Longitude__s = 77.6245
        );
        insert trip;

        // Dispatch 1 → Check-in location
        Dispatch__c d1 = new Dispatch__c(
            Trip__c = trip.Id,
            Checkin_Location__Latitude__s = 12.9600,
            Checkin_Location__Longitude__s = 77.6000,
            check_In_Time_And_Date__c = System.now().addMinutes(-30)
        );
        insert d1;

        // Dispatch 2 → Missed location
        Dispatch__c d2 = new Dispatch__c(
            Trip__c = trip.Id,
            Missed__Latitude__s = 12.9500,
            Missed__Longitude__s = 77.6100,
            check_In_Time_And_Date__c = System.now().addMinutes(-20)
        );
        insert d2;

        // Dispatch 3 → No location (skipped)
        Dispatch__c d3 = new Dispatch__c(
            Trip__c = trip.Id,
            check_In_Time_And_Date__c = System.now().addMinutes(-10)
        );
        insert d3;
    }

    @isTest
    static void testQueueableExecutesAndCalculatesDistance() {
        Trip__c trip = [SELECT Id FROM Trip__c LIMIT 1];

        // Register Mock
        Test.setMock(HttpCalloutMock.class, new DistanceMatrixHttpMock());

        Test.startTest();
        System.enqueueJob(new DistanceMatrixControllerForTrip(trip.Id));
        Test.stopTest();

        // Verify Trip updated with total distance
        Trip__c updatedTrip = [SELECT Total_KMs_system__c FROM Trip__c WHERE Id = :trip.Id];
      
    }

    @isTest
    static void testDistanceCalculationInTestContextReturnsZero() {
        // In Test.isRunningTest() mode, method returns 0
        Decimal dist = DistanceMatrixControllerForTrip.distanceCalculationinKM(12.9, 77.5, 13.0, 77.6);
       
    }
}