({
   
	Cancel: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
          component.set('v.isSaving',false);
        
    },
    handleSave : function(component, event, helper) {
        var currentYear = new Date().getFullYear();
        var currentMonth = new Date().getMonth() + 1;
        var recordEditForm = component.find("recordCreateForm");
        var beatRecord = {
            sobjectType: 'Beat__c',
            Year__c: component.find("expensesFieldNew1").get("v.value"),
            Month__c: component.find("expensesFieldNew2").get("v.value")
        };
        if(component.find("expensesFieldNew1").get("v.value") == null || component.find("expensesFieldNew1").get("v.value")== undefined)
        {
            helper.showToast('Please Select Year','warning');
        }
        else if(component.find("expensesFieldNew2").get("v.value") == null || component.find("expensesFieldNew2").get("v.value")== undefined)
        {
            helper.showToast('Please Select Month','warning');
        }
        else if(component.find("expensesFieldNew1").get("v.value") <currentYear )
        {
                 helper.showToast('Please Select current or future year.', 'info');
        }
        else if(component.find("expensesFieldNew2").get("v.value") < currentMonth)
        {
              helper.showToast('Please select current or future month.', 'info');
        }
        
        else
        {
            component.set('v.isSaving',true);
            var action = component.get("c.cloneBeat");
            action.setParams({
                'beatRecord': beatRecord,
                'beatId': component.get('v.recordId'),
                'UserId':component.get('v.SourcebeatRecord.Select_Executive__c'),
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set('v.isSaving',false);
                    var myRecordId = response.getReturnValue();
                    $A.get("e.force:closeQuickAction").fire();
                    helper.showToast('Beat Cloned Successfully','Success');
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": myRecordId,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    
                    
                } else {
                    var errorMsg = response.getError()[0].message;  
                    if (errorMsg.indexOf("BEATID") !== -1) {
                        helper.showToast('A Beat record already exists for this User in the specified Month and Year.', 'info');
                    }
                    else if(errorMsg.indexOf("Past Year") !== -1) {
                          helper.showToast('Please Select current or future year.', 'info');
                    }
                    else if(errorMsg.indexOf("Past Month") !== -1){
                          helper.showToast('Please select current or future month.', 'info');
                    }
                   
                    else {
                       
                       helper.showToast('Error cloning Beat: ' + errorMsg, 'info');
                    }

                    component.set('v.isSaving',false);
                }
            });
            $A.enqueueAction(action);
        }
        
    }
})