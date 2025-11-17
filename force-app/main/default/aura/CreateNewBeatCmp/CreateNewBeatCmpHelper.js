({
    doInitHelper : function(component,event,helper) {
        component.set('v.spinner', true);
        var action=component.get("c.getAllRecords");
        action.setParams({
            'beatId': component.get('v.recordId'),
        })
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var retValue = response.getReturnValue();
                component.set('v.years',retValue.years);
                
                component.set('v.allUsers',retValue.userList);
                component.set('v.listId',retValue.listviews.Id);
                var recordId = component.get('v.recordId');
                if(recordId != null && recordId != '' &&  recordId != undefined)
                {
                    component.set('v.beatTemplates',retValue.beatTemplates);
                    component.set('v.visits',retValue.visits); 
                    component.set('v.weeks',retValue.beatItems); 
                    component.set('v.selectedMonth',retValue.beat.Month__c); 
                    component.set('v.selectedYear',retValue.beat.Year__c); 
                    component.set('v.textSearch',retValue.beat.Owner_Name__c); 
                    component.set('v.selectedUser',retValue.beat.Select_Executive__c); 
                    if(retValue.EditAccess == 'Submitted for Approval' || retValue.EditAccess == 'Approved')
                    {
                        helper.showToast("Cannot edit beat as the beat is "+retValue.EditAccess,"info");
                        var recid = component.get("v.recordId");
                      
                        var navEvt = $A.get("e.force:navigateToSObject");
                        navEvt.setParams({
                            "recordId":recid,
                            "slideDevName": "detail"
                        });
                        navEvt.fire();
                          //$A.get('e.force:refreshView').fire();
                    }
                   
                    
                }
                
            }else {
                console.error("Error fetching records: " + state);
            }
            component.set('v.spinner', false);
            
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
    },
    
  
})