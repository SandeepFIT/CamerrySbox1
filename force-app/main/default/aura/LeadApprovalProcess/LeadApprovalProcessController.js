({
    Approval: function(component, event, helper) {
         component.set("v.Saving", true);
        var comments = component.get('v.Comments');
        if(comments == null || comments== undefined || comments == '')
        {
            comments="Submitting record for approval."
        }
        var action = component.get("c.isFileUploaded");
        action.setParams({
            'LeadId': component.get('v.recordId'),
        });
        action.setCallback(this, function(response) {
             component.set("v.Saving", false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                
                if(result) {
                    var submitAction = component.get("c.submitForApproval");
                    submitAction.setParams({
                        'recordId': component.get('v.recordId'),
                          'comments':comments,
                    });
                    submitAction.setCallback(this, function(submitResponse) {
                        var submitState = submitResponse.getState();
                        if (submitState === "SUCCESS") {
                            $A.get("e.force:closeQuickAction").fire();
                            var navEvt = $A.get("e.force:navigateToSObject");
                            navEvt.setParams({
                                "recordId": component.get('v.recordId'),
                                "slideDevName": "detail"
                            });
                            navEvt.fire();
                            $A.get('e.force:refreshView').fire();
                         
                            helper.showToast("Approval Request Submitted Successfully","Success");
                            
                        } else {
                             $A.get("e.force:closeQuickAction").fire();
                            var errorMsg = submitResponse.getError()[0].message; 
                            helper.showToast('Error while submitting for approval: ' + errorMsg, 'info');
                           
                            //helper.showToast("Manager Not Defined, This approval request requires the next approver to be determined by the Manager field. This value is empty.", "info");
                        }
                    });
                    $A.enqueueAction(submitAction);
                } else {
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showToast("Please upload store and freezer photos prior to submission for approval","Warning");
                }
            } else if (state === "ERROR") {
                $A.get("e.force:closeQuickAction").fire();
                             
                helper.showToast("Something went wrong please try again !!","info");
               
                
            }
        });
        $A.enqueueAction(action);
    },
    Cancel: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
         component.set("v.Saving", false);
    }
 })