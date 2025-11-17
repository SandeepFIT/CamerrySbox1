/**
 * Class Name     : DriverMasterHandler
 * Description    : Handles logic to keep Trip__c record owners in sync with 
 *                  their related Driver_Master__c record owners.
 *                  When a Driver_Master__c Owner is changed, all related 
 *                  Trip__c records will have their Owner updated accordingly.
 *
 * Created By     : Sandeep
 * Created Date   : 22-Aug-2025
 *
 * Modified By    : Sandeep
 * Modified Date  : 22-Aug-2025
 * Modification   : Initial Version
 *
 * Notes:
 * - Prevents unnecessary updates by comparing old and new OwnerId values.
 * - Uses bulk-safe patterns: collects Driver Ids in a Set, updates Trips in bulk.
 * - Ensures that Trip ownership hierarchy always matches Driver ownership.
 */
public class DriverMasterHandler {
    public static void updateTripOwners(List<Driver_Master__c> newList, Map<Id, Driver_Master__c> oldMap) {
        Set<Id> driverIdsToUpdate = new Set<Id>();
        Map<Id, Id> driverToOwnerMap = new Map<Id, Id>();

        for(Driver_Master__c drv : newList) {
            Id oldOwner = oldMap != null && oldMap.containsKey(drv.Id) ? oldMap.get(drv.Id).OwnerId : null;
            if(drv.OwnerId != oldOwner) {
                driverIdsToUpdate.add(drv.Id);
                driverToOwnerMap.put(drv.Id, drv.OwnerId);
            }
        }

        if(driverIdsToUpdate.isEmpty()) return;

        // Fetch related Trips
        List<Trip__c> tripsToUpdate = [
            SELECT Id, OwnerId, Assigned_To__c
            FROM Trip__c
            WHERE Assigned_To__c IN :driverIdsToUpdate
        ];

        for(Trip__c trip : tripsToUpdate) {
            trip.OwnerId = driverToOwnerMap.get(trip.Assigned_To__c);
        }

        if(!tripsToUpdate.isEmpty()) {
            update tripsToUpdate;
        }
    }
}