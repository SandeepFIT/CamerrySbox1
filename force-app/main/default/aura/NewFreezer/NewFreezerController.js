({
  
    Cancel: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
 
    
    Done: function(component, event, helper) {
        var action=component.get("c.isFileUploaded");
        action.setParams({
            'FreezerId':component.get('v.FreezerRecordId'),
        });
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var result = response.getReturnValue();
                if(result)
                {
                    helper.showToast("Please upload freezer image","Warning");
                    
                }
                else
                {
                     $A.get("e.force:closeQuickAction").fire();
                }
            }else {
                console.error("Error fetching records: " + state);
            }
        });
        $A.enqueueAction(action);     
    },
    
    handleError : function(component, event, helper) {
        var error = event.getParam("error");
        var errorMessage = event.getParam("message");
        helper.showToast(errorMessage, 'Error');
    },
    handleSuccess: function(component, event, helper) {
        helper.showToast("Freezer Created Successfully, Please upload image","Success");
        var record = event.getParam("response");
        component.set('v.FreezerRecordId',record.id);
        component.set('v.fileUploadInComp',true);
    },
    
})