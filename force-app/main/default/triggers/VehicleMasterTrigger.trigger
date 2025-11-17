/**
 * Trigger Name   : VehicleMasterTrigger
 * Object         : Vehicle_Master__c
 * Events         : after insert, after update
 *
 * Description    : Ensures that any ownership changes in Vehicle_Master__c 
 *                  records are reflected in related Trip__c records.
 *
 * Created By     : Sandeep
 * Created Date   : 22-Aug-2025
 *
 * Modified By    : Sandeep
 * Modified Date  : 22-Aug-2025
 * Modification   : Converted from Driver-based trigger to Vehicle-based trigger.
 *
 * Notes:
 * - Uses after context so that OwnerId is available for updates.
 * - Delegates logic to VehicleMasterHandler to follow best practices.
 */
trigger VehicleMasterTrigger on Vehicle_Master__c (after insert, after update) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        VehicleMasterHandler.updateTripOwners(Trigger.new, Trigger.oldMap);
    }
}