({
    
    closeModel: function(component, event, helper) {
        var compEvent = component.getEvent("onclickChange"); 
        compEvent.setParams({"value" :"cancelPopup"});
        compEvent.fire();
    },
     handleError : function(component, event, helper) {
         var error = event.getParam("error");
         var errorMessage = event.getParam("message");
         
         var errorDetail = event.getParam("detail");
         if (errorDetail.includes("Use one of these records")) {
             helper.showToast('Lead already exists with same name, lead preference, contact number', 'Error');
             return;
         }
         else 
         {
             helper.showToast('Please review all the errors', 'Error');
         }
         
       
     },
    handleSuccess: function(cmp, event, helper) {
        var record = event.getParam("response");
        var myRecordId = record.id;
        var leadName = cmp.find("LeadFieldNew22").get("v.value");
        
        helper.showToast('Lead created successfully', 'Success');
        var compEvent = cmp.getEvent("onclickChange"); // Changed 'component' to 'cmp'
        compEvent.setParams({
            "value": "SaveLead",
            "Name": leadName,
            "Id": myRecordId
        });
        compEvent.fire();
    },

    
    handleLeadTypeChange : function(component, event, helper) {
        // Get the Lead Category field value
        var leadType = event.getParam("value");
        if(leadType == 'Dealer')
        {
            component.set("v.DealerLead",true)
        }
        else
        {
               component.set("v.DealerLead",false) 
        }
        
    },
    
    handleSubmit: function(component, event, helper) {
        var newFields = component.find('LeadFieldNew23');
        var leadName = component.find("LeadFieldNew22").get("v.value");
        var DistributorName = component.find("LeadFieldNew23Dis").get("v.value");
        var LeadType = component.find("LeadFieldNew23Type").get("v.value");
        if(leadName == null || leadName == '')
        {
             helper.showToast( 'Please enter all the mandatory fields','error');
        }
        else if(LeadType =='' || LeadType == null)
        {
             helper.showToast( 'Please enter all the mandatory fields','error');
        }
        else if(LeadType == 'Dealer' && DistributorName== null && DistributorName =='')
        {
            helper.showToast( 'Please enter all the mandatory fields','error');
        }
        else
        {
             // Check all fields except for "Remarks"
            for (var i = 0; i < newFields.length; i++) {
                var fieldName = newFields[i].get("v.fieldName");
                var fieldValue = newFields[i].get("v.value");
                
                
                // Check if the field is not "Remarks" and its value is null or empty
                if (fieldValue === null || fieldValue === '') {
                    helper.showToast( 'Please enter all the mandatory fields','error');
                    break;
                }
            }
        }
      
      
    }

})