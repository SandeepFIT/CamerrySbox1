({
    loadRecords: function(component, event, helper) {
        component.set("v.noPeriodValue",true);
        console.log( 'response.getReturnValue()');
        var period = component.get("v.selPeriod");
        // Load records created in the current month
        var action = component.get("c.getLogics");
        action.setParams({"period":period});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var res=response.getReturnValue();
                //     component.set("v.opli", response.getReturnValue());
                component.set("v.opli",[]); 
                 component.set("v.clone",[]); 
                var TargetItem=[]; 
                if(res.TItemList!=undefined){
                    component.set("v.opli",res.TItemList);
                    TargetItem=res.TItemList;
                    component.set("v.noPeriodValue",false);
                }
                var LogicLis=res.LogicList;
                
                for (var i = 0; i < LogicLis.length; i++) {
                    TargetItem.push({
                        'sobjectType': 'Target_Item__c',
                        'Logic_Name__c': LogicLis[i].Name,
                        'Target_Logic__c': LogicLis[i].Id,
                        'Target_Value__c': ''
                    });
                    
                }
                
                component.set("v.opli",TargetItem);
                
                
                console.log( response.getReturnValue());
            } else {
                console.error("Error loading records: " + state);
            }
        });
        $A.enqueueAction(action);
    },
    loadExisRecords: function(component, event, helper) {
        
        var action = component.get("c.getExisPeriod");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.Targetperiods", response.getReturnValue());
                console.log( response.getReturnValue());
            } else {
                console.error("Error loading records: " + state);
            }
        });
        $A.enqueueAction(action);        
    },
    getUser: function(component, event, helper) {
        var action = component.get("c.getCurrentUser");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var currentUser = response.getReturnValue();
                component.set("v.currentUser", currentUser);
            } else {
                console.error("Error fetching current user: " + state);
            }
        });
        $A.enqueueAction(action);
        
    },
    getPeriodList : function(component, event, helper) {
        component.set('v.spinner',true);
        var action = component.get("c.getPeriods");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                console.log('resultData 53 helper'+resultData );
                component.set("v.periods", resultData);
                component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action);
    },
    updateEditedRecords: function(component, recordId, value) {
        // Update the edited records in the component attribute
        var editedRecords = component.get("v.editedRecords");
        editedRecords.push({ recordId: recordId, value: value });
        component.set("v.editedRecords", editedRecords);
    },
    
    saveEditedRecords: function(component) {
        var newRecords = component.get("v.tItems");
        var period = component.get("v.selPeriod");
        
        console.log('newRecords '+newRecords);
        var action = component.get("c.saveRecords");
        action.setParams({ "newRecords": newRecords,
                          "period":period});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                //         helper.showToast("Targets have been successfully created.","Success");
                //                          this.loadRecords(component);
                var navigateEvent = $A.get("e.force:navigateToComponent");
                navigateEvent.setParams({
                    componentDef: "c:TargetVsActualComponent"
                    
                });
                navigateEvent.fire();
                
            } else {
                console.error("Error saving records: " + state);
            }
        });
        $A.enqueueAction(action);
    },
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message
        });
        toastEvent.fire();
    }
})