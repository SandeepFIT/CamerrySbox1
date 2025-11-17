/**************************************************************** 
* Class Name : LeaveTriggerHandler
* Company : Fingertipplus
* Created Date : 07-01-2025
* @description : This class handles the creation and updation of
                 leave operations
* @author : Durga Prasad
* Change Log:
* Used by : LeaveTrigger
* -----------------------------------------------------------------------------
* Ver | Author | Date | Description
* -----------------------------------------------------------------------------
* 1.0 | Durga Prasad | 07-01-2025 | Initial version
* -----------------------------------------------------------------------------
******************************************************************/
public class LeaveTriggerHandler {
    /****************************************************************
    * Method Name: handleBeforeInsert
    * @author: Durga Prasad
    * @description: Handles before insert trigger logic. It validates leave dates 
    *               and assigns approvers for the new leave records.
    * @parameters: 
    * - List<Leave__c> newLeaves : List of new leave records to be inserted.
    * @return: void
    ****************************************************************/
    public static void handleBeforeInsert(List<Leave__c> newLeaves) {
        validateLeaveDates(newLeaves);
        assignApprovers(newLeaves);
    }
    /****************************************************************
    * Method Name: handleAfterInsert
    * @author: Durga Prasad
    * @description: Handles after insert trigger logic. It submits leave 
    *               records for approval after they are inserted.
    * @parameters: 
    * - List<Leave__c> newLeaves : List of new leave records to be processed.
    * @return: void
    ****************************************************************/
    public static void handleAfterInsert(List<Leave__c> newLeaves) {

        for(Leave__c leave: newLeaves)
        {
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setComments('Please Approve Leave');
            req.setObjectId(leave.Id);
            Approval.ProcessResult result = Approval.process(req);
            
            if (result.isSuccess()) {
                System.debug('Record submitted successfully for approval.');
            } else {
                System.debug('Failed to submit record for approval. Error: ' + result.getErrors()[0].getMessage());
            }
            
        }
            
     
    }
    
    /****************************************************************
    * Method Name: handleBeforeUpdate
    * @author: Durga Prasad
    * @description: Handles before update trigger logic. It validates leave dates 
    *               and ensures date changes follow rules.
    * @parameters: 
    * - List<Leave__c> newLeaves : List of updated leave records.
    * - Map<Id, Leave__c> oldLeaves : Map of old leave records before update.
    * @return: void
    ****************************************************************/
    public static void handleBeforeUpdate(List<Leave__c> newLeaves, Map<Id, Leave__c> oldLeaves) {
        validateLeaveDates(newLeaves);
        validateDateChanges(newLeaves, oldLeaves);
    }

  
    /****************************************************************
    * Method Name: validateLeaveDates
    * @author: Durga Prasad
    * @description: Validates leave dates, ensuring 'To Date' is not earlier than 'From Date',
    *               and checks for overlapping leaves.
    * @parameters: 
    * - List<Leave__c> leaves : List of leave records to validate.
    * @return: void
    ****************************************************************/
    private static void validateLeaveDates(List<Leave__c> leaves) {
        Set<Id> userIds = new Set<Id>();
        for (Leave__c leave : leaves) {
            userIds.add(leave.User__c);
        }
        List<Leave__c> existingLeaves = getExistingLeaves(userIds);
        for (Leave__c leave : leaves) {
            if (leave.From_Date__c > leave.To_Date__c) {
                leave.addError('The Leave To date must be greater than or equal to the Leave From date.');
            } else {
                checkOverlappingDates(leave, existingLeaves);
            }
        }
    }

    /****************************************************************
    * Method Name: getExistingLeaves
    * @author: Durga Prasad
    * @description: Retrieves existing approved leaves for specified users.
    * @parameters: 
    * - Set<Id> userIds : Set of user IDs to fetch leave records.
    * @return: List<Leave__c> : List of approved leave records.
    ****************************************************************/
    private static List<Leave__c> getExistingLeaves(Set<Id> userIds) {
        return [
            SELECT Id,Name,From_Date__c, To_Date__c, User__c
            FROM Leave__c
            WHERE User__c IN :userIds
            AND Approval_Status__c != 'Leave Cancelled'
        ];
    }

    /****************************************************************
    * Method Name: validateDateChanges
    * @author: Durga Prasad
    * @description: Validates date changes during updates, ensuring valid date ranges 
    *               and no overlaps with existing approved leaves.
    * @parameters: 
    * - List<Leave__c> newLeaves : List of updated leave records.
    * - Map<Id, Leave__c> oldLeaves : Map of old leave records before update.
    * @return: void
    ****************************************************************/
    private static void validateDateChanges(List<Leave__c> newLeaves, Map<Id, Leave__c> oldLeaves) {
        Set<Id> userIds = new Set<Id>();
        for (Leave__c leave : newLeaves) {
            userIds.add(leave.User__c);
        }
        List<Leave__c> existingLeaves = getExistingLeaves(userIds);
        for (Leave__c leave : newLeaves) {
            Leave__c oldLeave = oldLeaves.get(leave.Id);
            if (oldLeave.From_Date__c != leave.From_Date__c || oldLeave.To_Date__c != leave.To_Date__c) {
                if (leave.From_Date__c > leave.To_Date__c) {
                    leave.addError('The Leave To date must be greater than or equal to the Leave From date.');
                } else {
                    checkOverlappingDates(leave, existingLeaves);
                }
            }
        }
    }

    /****************************************************************
    * Method Name: checkOverlappingDates
    * @author: Durga Prasad
    * @description: Checks if a leave record overlaps with existing approved leaves.
    * @parameters: 
    * - Leave__c leave : Leave record to check.
    * - List<Leave__c> existingLeaves : List of approved leaves for validation.
    * @return: void
    ****************************************************************/
    private static void checkOverlappingDates(Leave__c leave, List<Leave__c> existingLeaves) {
        for (Leave__c existingLeave : existingLeaves) {
            if (existingLeave.Id != leave.Id && leave.User__c == existingLeave.User__c && 
                (
                    (leave.From_Date__c >= existingLeave.From_Date__c && leave.From_Date__c <= existingLeave.To_Date__c) ||
                    (leave.To_Date__c >= existingLeave.From_Date__c && leave.To_Date__c <= existingLeave.To_Date__c) ||
                    (leave.From_Date__c <= existingLeave.From_Date__c && leave.To_Date__c >= existingLeave.To_Date__c)
                )) {
                    leave.addError('A leave record already exists for the specified date range. Leave ID: ' + existingLeave.Name);
                    break;
            }
        }
    }

    
    /****************************************************************
    * Method Name: assignApprovers
    * @author: Durga Prasad
    * @description: Assigns approvers for leave requests based on user roles, departments, and profiles.
    * @parameters: 
    * - List<Leave__c> leaves : List of leave records to assign approvers.
    * @return: void
    ****************************************************************/
    private static void assignApprovers(List<Leave__c> leaves) {
        Set<Id> userIds = new Set<Id>();
        for (Leave__c leave : leaves) {
            userIds.add(leave.User__c);
        }

        Map<Id, User> userMap = new Map<Id, User>([
            SELECT Id, ManagerId, RSM_ZSM__c, MM__c
            FROM User
            WHERE Id IN :userIds
        ]);

        Id adminUserId = [SELECT Id FROM User WHERE Profile.Name = :Label.LeaveApprover LIMIT 1].Id;

        for (Leave__c leave : leaves) {
            User user = userMap.get(leave.User__c);
            leave.OwnerId = leave.User__c;
            if (leave.Owner_Profile_Name__c == 'Area Sales Officer' || leave.Owner_Profile_Name__c == 'Area Sales Manager' && user != null) {
                leave.Approver__c = user.RSM_ZSM__c;
            } else if ((leave.Owner_Profile_Name__c == 'Regional Sales Manager' || leave.Owner_Profile_Name__c == 'Zonal Sales Manager') &&
                       leave.Owner_Department__c != 'Whipping Cream' && user != null) {
                leave.Approver__c = user.MM__c;
            } else if ((leave.Owner_Profile_Name__c == 'Regional Sales Manager' || leave.Owner_Profile_Name__c == 'Zonal Sales Manager') && leave.Owner_Department__c == 'Whipping Cream') {
                leave.Approver__c = adminUserId;
            } else if (leave.Owner_Profile_Name__c == 'Marketing Manager' || leave.Owner_Profile_Name__c == 'Admin' || 
                       leave.Owner_Profile_Name__c == 'System Administrator' ) {
                leave.Approver__c = user.ManagerId != null ? user.ManagerId : leave.User__c;
            }
        }
    }
}