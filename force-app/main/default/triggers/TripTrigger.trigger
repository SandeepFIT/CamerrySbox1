/**
 * Trigger Name   : TripTrigger
 * Object         : Trip__c
 * Events         : before insert, before update, after update
 *
 * Description    :
 * - Automatically sets Trip Owner, Min_Bata__c, and Incentive_per_Km__c 
 *   same as related Vehicle_Master__c fields.
 * - Enqueues Distance calculation after update.
 *
 * Created By     : Sandeep
 * Created Date   : 22-Aug-2025
 */
trigger TripTrigger on Trip__c (before insert, before update, after update) {

    // ===== BEFORE (Auto-assign Trip Owner + Bata + Incentive) =====
    if (Trigger.isBefore) {
        Set<Id> vehicleIds = new Set<Id>();

        // Collect Vehicle IDs from new trips
        for (Trip__c trip : Trigger.new) {
            if (trip.Vehicle_Master__c != null) {
                vehicleIds.add(trip.Vehicle_Master__c);
            }
        }

        if (!vehicleIds.isEmpty()) {
            Map<Id, Vehicle_Master__c> vehicleMap = new Map<Id, Vehicle_Master__c>(
                [SELECT Id, OwnerId, Min_Bata__c, Incentive_per_Km__c 
                 FROM Vehicle_Master__c 
                 WHERE Id IN :vehicleIds]
            );

            for (Trip__c trip : Trigger.new) {
                if (trip.Vehicle_Master__c != null && vehicleMap.containsKey(trip.Vehicle_Master__c)) {
                    Vehicle_Master__c vm = vehicleMap.get(trip.Vehicle_Master__c);

                    // Owner logic
                    if (Trigger.isInsert || 
                        (Trigger.isUpdate && trip.Vehicle_Master__c != Trigger.oldMap.get(trip.Id).Vehicle_Master__c)) {
                        if (vm.OwnerId != null) {
                            trip.OwnerId = vm.OwnerId;
                        }
                    }

                    //  Set Bata and Incentive fields
                    if (vm.Min_Bata__c != null) {
                        trip.Min_Bata__c = vm.Min_Bata__c;
                    }
                    if (vm.Incentive_per_Km__c != null) {
                        trip.Incentive_per_Km__c = vm.Incentive_per_Km__c;
                    }
                }
            }
        }
    }

    // ===== AFTER UPDATE (Distance calculation) =====
    if (Trigger.isAfter && Trigger.isUpdate) {
        for (Trip__c t : Trigger.new) {
            Trip__c oldTrip = Trigger.oldMap.get(t.Id);

            Boolean hasCoordinates = 
                t.Clock_In_Location__Latitude__s != null && 
                t.Clock_In_Location__Longitude__s != null &&
                t.Clock_Out_Location__Latitude__s != null && 
                t.Clock_Out_Location__Longitude__s != null;

            Boolean coordinatesChanged = 
                t.Clock_Out_Location__Latitude__s != oldTrip.Clock_Out_Location__Latitude__s ||
                t.Clock_Out_Location__Longitude__s != oldTrip.Clock_Out_Location__Longitude__s;

            if (hasCoordinates && coordinatesChanged) {
                if (Label.ActivateGMapAPI == 'True') {
                    System.enqueueJob(new DistanceMatrixControllerForTrip(t.Id));
                }
            }
        }
    }
}