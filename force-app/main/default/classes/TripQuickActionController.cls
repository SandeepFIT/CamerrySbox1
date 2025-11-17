public with sharing class TripQuickActionController {
    public class TripDetailsWrapper {
    @AuraEnabled public Trip__c trip { get; set; }
    @AuraEnabled public Id listViewId { get; set; }
}
    /**
     * Get existing trip details for edit mode
     */
@AuraEnabled
public static TripDetailsWrapper getExistingTripDetails(Id tripId) {
    TripDetailsWrapper db = new TripDetailsWrapper();
    try {
        // Get the Trip record
        db.trip = [
            SELECT Id, Name, Vehicle_Master__c, Assigned_To__c, Trip_Date__c
            FROM Trip__c
            WHERE Id = :tripId
            LIMIT 1
        ];

        // Get the ListView Id for Trip__c named 'All'
        List<ListView> listviews = [
            SELECT Id, Name 
            FROM ListView 
            WHERE SobjectType = 'Trip__c' AND Name = 'All'
            LIMIT 1
        ];

        if (!listviews.isEmpty()) {
            db.listViewId = listviews[0].Id;
        }

        return db;

    } catch (Exception e) {
        throw new AuraHandledException('Error loading trip: ' + e.getMessage());
    }
}
    
    /**
     * Get trips for a specific Vehicle or Driver
     * Excludes the current trip being edited (if any)
     */
    @AuraEnabled
    public static List<Trip__c> getTrips(String recordType, String  recordId, Id currentTripId) {
        system.debug('recordType'+ recordType);
         system.debug('recordId'+ recordId);
         system.debug('currentTripId'+ currentTripId);
        Date today = Date.today();
        String fieldName;
        
        // Validate record type
        if (recordType == 'Vehicle') {
            fieldName = 'Vehicle_Master__c';
        } else if (recordType == 'Driver') {
            fieldName = 'Assigned_To__c';
        } else {
            return new List<Trip__c>();
        }
        
        try {
            // Build dynamic SOQL query
            String query = 'SELECT Id, Name, Trip_Date__c, Vehicle_Master__c, Vehicle_Master__r.Name, ' +
                           'Assigned_To__c, Assigned_To__r.Name ' +
                           'FROM Trip__c ' +
                           'WHERE ' + fieldName + ' = :recordId ' +
                           'AND Trip_Date__c >= :today ';
            
            // Exclude current trip if editing
            if (currentTripId != null) {
                query += 'AND Id != :currentTripId ';
            }
            
            query += 'ORDER BY Trip_Date__c ASC LIMIT 50';
            
            return Database.query(query);
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching trips: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
public static Boolean isDriverCompatible(Id vehicleId, Id driverId) {
    Vehicle_Master__c v = [
        SELECT Id, Vehicle_Class__c
        FROM Vehicle_Master__c
        WHERE Id = :vehicleId
        LIMIT 1
    ];
    Driver_Master__c d = [
        SELECT Id, License_Type__c
        FROM Driver_Master__c
        WHERE Id = :driverId
        LIMIT 1
    ];
    return isCompatible(v.Vehicle_Class__c, d.License_Type__c);
}

private static Boolean isCompatible(String vehicleType, String licenseType) {
    if (String.isBlank(vehicleType) || String.isBlank(licenseType)) return false;

    vehicleType = vehicleType.trim();
    licenseType = licenseType.trim();

    // HMV Vehicle -> only HMV Driver
    if (vehicleType == 'HMV') {
        return (licenseType == 'HMV');
    }
    // LMV Vehicle -> LMV or HMV Driver
    else if (vehicleType == 'LMV') {
        return (licenseType == 'LMV' || licenseType == 'HMV');
    }

    // Default deny if unknown
    return false;
}
    
    @AuraEnabled
public static String validateVehicleExpiry(Id vehicleId) {
    if (vehicleId == null) return 'Invalid vehicle.';

    Vehicle_Master__c veh = [
        SELECT Id, Name,
               Next_Service_Due_Date__c,
               Advertisement_Expiry_Date__c,
               Insurance_Expiry_Date__c,
               Pollution_Expiry_Date__c,
               Tax_Expiry_Date__c,
               Vehicle_Service_Date__c
        FROM Vehicle_Master__c
        WHERE Id = :vehicleId
        LIMIT 1
    ];

    Date today = Date.today();
    List<String> expired = new List<String>();

    if (veh.Next_Service_Due_Date__c != null && veh.Next_Service_Due_Date__c < today)
        expired.add('Next Service Due Date');
    if (veh.Advertisement_Expiry_Date__c != null && veh.Advertisement_Expiry_Date__c < today)
        expired.add('Advertisement Expiry Date');
    if (veh.Insurance_Expiry_Date__c != null && veh.Insurance_Expiry_Date__c < today)
        expired.add('Insurance Expiry Date');
    if (veh.Pollution_Expiry_Date__c != null && veh.Pollution_Expiry_Date__c < today)
        expired.add('Pollution Expiry Date');
    if (veh.Tax_Expiry_Date__c != null && veh.Tax_Expiry_Date__c < today)
        expired.add('Tax Expiry Date');

    if (!expired.isEmpty())
        return 'The following dates have expired: ' + String.join(expired, ', ');
    return 'OK';
}



}