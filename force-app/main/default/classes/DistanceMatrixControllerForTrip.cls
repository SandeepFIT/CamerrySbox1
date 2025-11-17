public class DistanceMatrixControllerForTrip implements Queueable, Database.AllowsCallouts {
    
    private Id tripId;
    public DistanceMatrixControllerForTrip(Id tripId){
        this.tripId = tripId;
    }
    
    public void execute(QueueableContext context){
        System.debug('🚀 Trip Distance Calculation Started for ' + tripId);

        Trip__c trip = [
            SELECT Id, Clock_In_Location__Latitude__s, Clock_In_Location__Longitude__s, 
                   Clock_Out_Location__Latitude__s, Clock_Out_Location__Longitude__s
            FROM Trip__c
            WHERE Id = :tripId
            LIMIT 1
        ];
        
        // Fetch all dispatches for this trip, ordered by check-in time
        List<Dispatch__c> dispatchList = [
            SELECT Id,
            Checkin_Location__Latitude__s, Checkin_Location__Longitude__s,
            Missed__Latitude__s, Missed__Longitude__s,
            check_In_Time_And_Date__c
            FROM Dispatch__c
            WHERE Trip__c = :tripId
            ORDER BY check_In_Time_And_Date__c ASC
        ];
        
        Decimal totalDistance = 0;
        Decimal lastLat = trip.Clock_In_Location__Latitude__s;
        Decimal lastLon = trip.Clock_In_Location__Longitude__s;
        
        // Trip Start → First Dispatch → … → Last Dispatch
        for (Dispatch__c d : dispatchList) {
            Decimal currentLat;
            Decimal currentLon;
            
            //  Prefer Checkin location, else Missed location
            if (d.Checkin_Location__Latitude__s != null && d.Checkin_Location__Longitude__s != null) {
                currentLat = d.Checkin_Location__Latitude__s;
                currentLon = d.Checkin_Location__Longitude__s;
            } else if (d.Missed__Latitude__s != null && d.Missed__Longitude__s != null) {
                currentLat = d.Missed__Latitude__s;
                currentLon = d.Missed__Longitude__s;
            } else {
                continue; // Skip this dispatch if no coordinates
            }
            
            totalDistance += distanceCalculationinKM(lastLat, lastLon, currentLat, currentLon);
            
            lastLat = currentLat;
            lastLon = currentLon;
        }
        
        // Last Dispatch → Trip End
        if (trip.Clock_Out_Location__Latitude__s != null && trip.Clock_Out_Location__Longitude__s != null) {
            totalDistance += distanceCalculationinKM(lastLat, lastLon,
                                                     trip.Clock_Out_Location__Latitude__s, trip.Clock_Out_Location__Longitude__s);
        }
        
        // Save total distance
        trip.Total_KMs_system__c = totalDistance;
        update trip;
    }
    
    // Distance Matrix Call
    public static decimal distanceCalculationinKM(Decimal l1lat, Decimal l1long, Decimal l2lat, Decimal l2long){ 
        String ApiKey = Label.DistanceMatrixApi_Key;
        String url = 'https://maps.googleapis.com/maps/api/distancematrix/json?origins='+l1lat+','+l1long+'&destinations='+l2lat+','+l2long+'&key='+ApiKey;   
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');    
        Http http = new Http();
        
        if(!Test.isRunningTest()){
            HTTPResponse res = http.send(req);
            System.debug(res.getBody());
            
            distancematrix dm = (distancematrix) JSON.deserialize(res.getBody(), distancematrix.class);   
            if(dm.rows.size() > 0 && dm.rows[0].elements.size() > 0){
                return dm.rows[0].elements[0].distance.value / 1000; 
            }
            return 0;
        }
        return 0; 
    }
    
    // JSON Wrappers
    public class distancematrix { public List<row> rows; } 
    public class row { public List<element> elements; }
    public class element { public duration duration; public distance distance; }
    public class distance { public String text; public Decimal value; }
    public class duration { public String text; public Decimal value; }
}