public without sharing class LeaveCancellatoncmpCtrl {
    @AuraEnabled
    public static String cancelLeave(Id LeaveId,string comments) {
        system.debug('LeaveId>>>.'+LeaveId);
        try {
            
            
            Leave__c Leave = [SELECT Id,	Approval_Status__c,	Cancellation_Requested__c,Leave_Cancellation__c,
                              (SELECT Id,TargetObjectId FROM ProcessInstances WHERE Status = 'Pending')
                              FROM Leave__c WHERE Id = :LeaveId LIMIT 1];
            
            
            
            system.debug('Leave'+Leave);
            //if leave Approval is approved then we are sending again for approval
            if(Leave.Approval_Status__c =='Leave Approved' )
            {
                Leave.Cancellation_Requested__c = true;
                Leave.Leave_Cancellation_Comments__c=comments;
                string userId=userInfo.getUserId();
                string prof=[select id, profile.name from user where id=:userId].profile.name;
                system.debug('string prof>>>'+ prof);
                try {
                   
                    update Leave;
                    Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                    req.setComments(comments);
                    req.setObjectId(LeaveId);
                    Approval.ProcessResult result = Approval.process(req);
                    if (result.isSuccess()) {
                        System.debug('Order cancellation approval submitted for approval successfully.');
                    } else {
                        System.debug('cancellation Approval submission failed.');
                    }
                    
                    
                    
                    
                } catch (Exception e) {
                    System.debug('Error during approval submission: ' + e.getMessage());
                    throw new AuraHandledException('Failed to submit order for approval: ' + e.getMessage());
                }
                
                
            }
            else{
                Leave.Cancellation_Requested__c = true;
                Leave.Leave_Cancellation_Comments__c=comments;
                update Leave;
              
                //If it is sent for the Leave Approval and it is not yet approved 
                //then we are recalling the Approval Process and we are cancelling the Leave directly
                if (!Leave.ProcessInstances.isEmpty())
                {  
                 
                 for (ProcessInstance instance : Leave.ProcessInstances) 
                 {
                     List<ProcessInstanceWorkitem> workItems = [SELECT Id FROM ProcessInstanceWorkitem WHERE ProcessInstanceId = :instance.Id];
                     if (!workItems.isEmpty()) {
                         for (ProcessInstanceWorkitem workItem : workItems) {
                             Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
                             req.setAction('Removed'); 
                             req.setWorkitemId(workItem.Id);
                             Approval.ProcessResult result = Approval.process(req);
                             System.debug('Approval Process Result: ' + result);
                         }
                     }
                 }
                } 
               // Leave.Leave_Cancellation__c ='Cancellation Approved';
                Leave.Approval_Status__c = 'Leave Cancelled';
                update Leave;
                
                
            
            }
            return 'Order has been successfully cancelled.';
        } catch (Exception e) {
            return 'Error: ' + e.getMessage();
        }
    }
    @AuraEnabled
    public static boolean LeaveChecking(Id LeaveId) {
        system.debug('LeaveId>>>.'+LeaveId);
        Leave__c Leave = [SELECT Id,	Approval_Status__c,	Cancellation_Requested__c,Leave_Cancellation__c,Leave_Status__c
                          FROM Leave__c WHERE Id = :LeaveId LIMIT 1];
        boolean isTrue=false;
        if(Leave.Leave_Status__c =='Submitted for Cancellation' || Leave.Leave_Status__c =='Cancellation Approved' ||
           Leave.Approval_Status__c =='Leave Cancelled')
        {
            isTrue=true;
        }
        return isTrue;
    }
}