({	
    doInit : function(component, event, helper){
        var action = component.get("c.getData");
        $A.enqueueAction(action);
    },
    //When we clicked on Search
    getData: function(component, event, helper){
        component.set('v.Spinner',true);
        
        var action = component.get("c.getUserData");
        action.setParams({
            'VisitDate': component.get("v.DateValue"),
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                
                helper.getColumnDefinitions(component, event, helper, '', result);
                component.set('v.Spinner',false);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors && errors.length) {
                    helper.showToast("Error", errors[0].message, "error");
                } else {
                    helper.showToast("Error", "Unknown error occurred.", "error");
                }
                component.set('v.Spinner',false);
            }
        });
        $A.enqueueAction(action);
    
        
    },
    //When we Changed the Select Report Type
    newInput:function(component, event, helper){
        component.set("v.contnt",true);
    },
    //Export
    abc: function(component, event, helper){
        const ReportType ='User Wise Average Visits';
        var csv = helper.convertListToCSV(component);
        if (csv == null){
            helper.showToast("Error", "No Records to Export.", "error");
            return;
        }
        // Create a temporal <a> html tag to download the CSV file
        var hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURI(csv);
        hiddenElement.target = '_self';
        hiddenElement.style.borderColor = 'black';
        
        hiddenElement.download = ReportType + '_Report.xls';
        
        document.body.appendChild(hiddenElement);
        
        // using click() js function to download csv file
        hiddenElement.click();
    },
    
})