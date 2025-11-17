({
    doInit : function(component, event, helper) {
        component.set("v.isProcessing", true);
        var LeaveId  = component.get("v.recordId");
        var action = component.get("c.LeaveChecking");
        action.setParams({ LeaveId: LeaveId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS")
            {	
                var result = response.getReturnValue();
                if(result)
                {
                    helper.showToast('Leave submitted for cancellation or leave cancellation approved','info');
                    component.set("v.isProcessing", false);
                    $A.get("e.force:closeQuickAction").fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": LeaveId,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    $A.get('e.force:refreshView').fire();
                }
                else
                {
                    component.set("v.isProcessing", false);
                }
                
                /*
                    if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                        window.location.reload();
                    }*/
                
            } 
            else {
                component.set("v.isProcessing", false);
                component.set("v.resultMessage", "Error occurred: " + response.getError()[0].message);
                }
                
                component.set("v.isProcessing", false);
            });
        
        $A.enqueueAction(action);
        
        
        
        
    },
    orderCancel : function(component, event, helper) {
        
        var comments = component.get("v.Comments");
        if(comments == null || comments== undefined || comments == '')
        {
            helper.showToast("Please enter cancellation comments","error");
            component.set("v.Saving", false);
        }
        else
        {
            component.set("v.isProcessing", true);
            
            var LeaveId  = component.get("v.recordId");
            var action = component.get("c.cancelLeave");
            action.setParams({ LeaveId: LeaveId ,
                              comments:comments});
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {	
                    var result = response.getReturnValue();
                    helper.showToast('Leave cancellation request sent successfully','Success');
                    $A.get("e.force:closeQuickAction").fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": LeaveId,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    $A.get('e.force:refreshView').fire();
                    
                   /* if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                        window.location.reload();
                    }*/
                    
                } else {
                    component.set("v.resultMessage", "Error occurred: " + response.getError()[0].message);
                }
                
                component.set("v.isProcessing", false);
            });
            
            $A.enqueueAction(action);
        }
    },
    closeModel: function(component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
})