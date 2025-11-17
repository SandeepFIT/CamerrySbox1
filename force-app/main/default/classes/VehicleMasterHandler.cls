/**
 * Class Name     : VehicleMasterHandler
 * Description    : Handles logic to keep Trip__c record owners in sync with 
 *                  their related Vehicle_Master__c record owners.
 *                  When a Vehicle_Master__c Owner is changed, all related 
 *                  Trip__c records will have their Owner updated accordingly.
 *
 * Created By     : Sandeep
 * Created Date   : 22-Aug-2025
 *
 * Modified By    : Sandeep
 * Modified Date  : 22-Aug-2025
 * Modification   : Converted from Driver-based sync to Vehicle-based sync.
 *
 * Notes:
 * - Prevents unnecessary updates by comparing old and new OwnerId values.
 * - Uses bulk-safe patterns: collects Vehicle Ids in a Set, updates Trips in bulk.
 * - Ensures Trip ownership hierarchy always matches Vehicle ownership.
 */
public class VehicleMasterHandler {
    public static void updateTripOwners(List<Vehicle_Master__c> newList, Map<Id, Vehicle_Master__c> oldMap) {

        // Step 1: Identify vehicles whose owner changed
        Map<Id, Id> vehicleToNewOwnerMap = new Map<Id, Id>();
        for (Vehicle_Master__c veh : newList) {
            Id oldOwner = oldMap != null && oldMap.containsKey(veh.Id) ? oldMap.get(veh.Id).OwnerId : null;
            if (veh.OwnerId != oldOwner) {
                vehicleToNewOwnerMap.put(veh.Id, veh.OwnerId);
            }
        }

        if (vehicleToNewOwnerMap.isEmpty()) return;

        // Step 2: Fetch related trips
        List<Trip__c> tripsToUpdate = [
            SELECT Id, OwnerId, Vehicle_Master__c, Trip_Date__c, Status__c
            FROM Trip__c
            WHERE Vehicle_Master__c IN :vehicleToNewOwnerMap.keySet()
        ];

        if (tripsToUpdate.isEmpty()) return;

        // Step 3: Collect new owner & trip dates for validation
        Set<Id> newOwnerIds = new Set<Id>();
        Set<Date> tripDates = new Set<Date>();
        for (Trip__c t : tripsToUpdate) {
            Id newOwner = vehicleToNewOwnerMap.get(t.Vehicle_Master__c);
            if (newOwner != null && t.Trip_Date__c != null) {
                newOwnerIds.add(newOwner);
                tripDates.add(t.Trip_Date__c);
            }
        }

        // Step 4: Fetch existing trips for new owners & dates
        Map<String, Trip__c> existingOwnerTrips = new Map<String, Trip__c>();
        if (!newOwnerIds.isEmpty() && !tripDates.isEmpty()) {
            for (Trip__c t : [
                SELECT Id, OwnerId, Trip_Date__c
                FROM Trip__c
                WHERE OwnerId IN :newOwnerIds
                AND Trip_Date__c IN :tripDates
            ]) {
                String key = t.OwnerId + '_' + String.valueOf(t.Trip_Date__c);
                existingOwnerTrips.put(key, t);
            }
        }

        // Step 5: Validate conflicts
        Map<Id, Vehicle_Master__c> newListMap = new Map<Id, Vehicle_Master__c>();
        for (Vehicle_Master__c v : newList) {
            newListMap.put(v.Id, v);
        }

        for (Trip__c t : tripsToUpdate) {
            Id newOwner = vehicleToNewOwnerMap.get(t.Vehicle_Master__c);
            if (newOwner != null && t.Trip_Date__c != null) {
                String key = newOwner + '_' + String.valueOf(t.Trip_Date__c);
                if (existingOwnerTrips.containsKey(key) && existingOwnerTrips.get(key).Id != t.Id) {
                    Vehicle_Master__c v = newListMap.get(t.Vehicle_Master__c);
                    v.addError('Cannot change owner — the new owner already has a trip on ' + t.Trip_Date__c.format());
                    return; // stop further processing
                }
            }
        }

        // Step 6: No conflicts — update trip owners
        List<Trip__c> validTripsToUpdate = new List<Trip__c>();
        Date today = Date.today();

        for (Trip__c t : tripsToUpdate) {
            // Skip completed or past trips
            if (t.Status__c == 'Completed' || t.Status__c == 'In-Progress') {
                continue;
            }

            Id newOwner = vehicleToNewOwnerMap.get(t.Vehicle_Master__c);
            if (newOwner != null) {
                t.OwnerId = newOwner;
                validTripsToUpdate.add(t);
            }
        }

        if (!validTripsToUpdate.isEmpty()) {
            update validTripsToUpdate;
        }
    }
}