/**
 * Trigger Name   : DriverMasterTrigger
 * Object         : Driver_Master__c
 * Events         : after insert, after update
 *
 * Description    : Ensures that any ownership changes in Driver_Master__c 
 *                  records are reflected in related Trip__c records.
 *
 * Created By     : Sandeep
 * Created Date   : 22-Aug-2025
 *
 * Modified By    : Sandeep
 * Modified Date  : 22-Aug-2025
 * Modification   : Initial Version
 *
 * Notes:
 * - Uses after context so that OwnerId is available for updates.
 * - Delegates logic to DriverMasterHandler to follow best practices.
 */
trigger DriverMasterTrigger on Driver_Master__c (after insert, after update) {
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        DriverMasterHandler.updateTripOwners(Trigger.new, Trigger.oldMap);
    }
}