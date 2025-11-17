@istest
public class CalculateTotalKmTravelledTest {
    public static testmethod void method1(){
        
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Daily_Log__c dailyLog = new Daily_Log__c();
        dailyLog.Clock_In_Location__Latitude__s = 11.2344;
        dailyLog.Clock_In_Location__Longitude__s = 77.2552;
        insert dailyLog;
        
        Visit__c vs = new Visit__c();
        vs.ClockIn_Latitude__c = 13.12423;
        vs.Clockin_Longitude__c = 79.44321;
        vs.Daily_log__c = dailyLog.Id;
        vs.Actual_start_Time__c = system.now();
        insert vs;
        
        Test.startTest();
        CalculateTotalKmTravelled.StartMethod(dailyLog.Id);
        Test.stopTest();
        
    }
    public static testmethod void method2(){
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Daily_Log__c dailyLog = new Daily_Log__c();
        dailyLog.Clock_In_Location__Latitude__s = 11.2344;
        dailyLog.Clock_In_Location__Longitude__s = 77.2552;
        insert dailyLog;
        
        Visit__c vs = new Visit__c();
        vs.ClockIn_Latitude__c = 13.12423;
        vs.Clockin_Longitude__c = 79.44321;
        vs.Daily_log__c = dailyLog.Id;
        vs.Actual_start_Time__c = system.now();
        insert vs;
        
        Test.startTest();
        decimal TotalKm = CalculateTotalKmTravelled.StartMethod2(dailyLog.Id);
        Test.stopTest();
    }
    public static testmethod void method3(){
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Daily_Log__c dailyLog = new Daily_Log__c();
        dailyLog.Clock_In_Location__Latitude__s = 11.2344;
        dailyLog.Clock_In_Location__Longitude__s = 77.2552;
        insert dailyLog;
        
        Visit__c vs = new Visit__c();
        vs.ClockIn_Latitude__c = 13.12423;
        vs.Clockin_Longitude__c = 79.44321;
        vs.Daily_log__c = dailyLog.Id;
        vs.Actual_start_Time__c = system.now();
        insert vs;
        
        Test.startTest();
         CalculateTotalKmTravelled.StartMethod1(dailyLog.Id);
        Test.stopTest();
    }
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"rows":[{"elements":[{"distance":{"value":5000}}]}]}');
            res.setStatusCode(200);
            return res;
        }
    }
}