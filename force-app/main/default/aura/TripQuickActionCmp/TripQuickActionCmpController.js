({
    doInit : function(component, event, helper) {
        // Load existing trips if editing a record
        var recordId = component.get("v.recordId");
        if (recordId) {
            helper.loadExistingRecord(component, recordId);
        }
    },
 handleVehicleChange: function(component, event, helper) {
        var vehicleId = event.getSource().get("v.value");
        component.set("v.selectedVehicleId", vehicleId);
        console.log('vehicleId', vehicleId);
        
        if (vehicleId) {
            helper.validateVehicleExpiry(component, vehicleId);
        } else {
            component.set("v.vehicleTrips", []);
        }
    },
    
    handleDriverChange : function(component, event, helper) {
        var driverId = event.getSource().get("v.value");
        component.set("v.selectedDriverId", driverId);
        
        if (driverId) {
            helper.fetchTrips(component, 'Driver', driverId);
        } else {
            // Clear driver trips if driver is deselected
            component.set("v.driverTrips", []);
        }
    },
    
    handleSubmit : function(component, event, helper) {
        component.set("v.isLoading", true);
    },
    
handleSuccess: function(component, event, helper) {
    component.set("v.isLoading", false);

    // Show success toast
    $A.get("e.force:showToast").setParams({
        title: "Success",
        message: "Trip record saved successfully",
        type: "success"
    }).fire();

    //  Close the Quick Action modal
    /*var quickActionAPI = component.find("quickActionAPI");
    if (quickActionAPI) {
        quickActionAPI.closeAction();
    }*/

     var navEvent = $A.get("e.force:navigateToList");
        navEvent.setParams({
            "listViewId": component.get('v.listId'),
            "listViewName": null,
            "scope": "Trip__c"
        });
        navEvent.fire();
        $A.get('e.force:refreshView').fire();
},


handleLoad : function(component, event, helper) {
        component.set("v.isLoading", false);
    },
    
 closeval: function (component, event, helper) {
     var homeEvent = $A.get("e.force:navigateToObjectHome");
     homeEvent.setParams({
         "scope": "Trip__c"
     });
     homeEvent.fire();
 },

    gotoRecord : function (component, event, helper) {
        $A.get('e.force:refreshView').fire();
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId":component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        
    },
handleSaveClick: function(component, event, helper) {
    console.log('Entered handleSaveClick');

    // Get selected Vehicle and Driver Ids (adjust field names as per your component)
    var vehicleId = component.get("v.selectedVehicleId");
    var driverId = component.get("v.selectedDriverId");
        var recordId = component.get("v.recordId"); // Check if it's edit or new

    // Get Trip Date from form
    var fields = component.find("inputField");
    var tripDate;
     var tripName;
    var site;

    if (Array.isArray(fields)) {
        fields.forEach(function(f) {
            if (f.get("v.fieldName") === "Trip_Date__c") {
                tripDate = f.get("v.value");
            }else if (f.get("v.fieldName") === "Trip_Name__c") {
                tripName = f.get("v.value");
            } else if (f.get("v.fieldName") === "Site__c") {
                site = f.get("v.value");
            }
        });
    } else {
        var fieldName = fields.get("v.fieldName");
        if (fieldName === "Trip_Date__c") {
            tripDate = fields.get("v.value");
        } else if (fieldName === "Trip_Name__c") {
            tripName = fields.get("v.value");
        } else if (fieldName === "Site__c") {
            site = fields.get("v.value");
        }
    }
        // Validation: Check if Trip Name is filled
    if (!tripName || tripName.trim() === "") {
        $A.get("e.force:showToast").setParams({
            title: "Missing Required Field",
            message: "Please enter a Trip Name.",
            type: "error"
        }).fire();
        return; // Stop further execution
    }
    
    // Validation: Check if Site is filled
    if (!site || site.trim() === "") {
        $A.get("e.force:showToast").setParams({
            title: "Missing Required Field",
            message: "Please select a Site.",
            type: "error"
        }).fire();
        return; // Stop further execution
    }

    // Validate past date only for new record
    if (!recordId && tripDate) {
        var today = new Date();
        var selectedDate = new Date(tripDate);

        // Reset time to midnight for accurate date comparison
        today.setHours(0, 0, 0, 0);
        selectedDate.setHours(0, 0, 0, 0);

        if (selectedDate < today) {
            $A.get("e.force:showToast").setParams({
                title: "Invalid Date",
                message: "You cannot create a trip with a past date.",
                type: "error"
            }).fire();
            return; //  stop further execution
        }
    }

    if (!vehicleId || !driverId) {
        $A.get("e.force:showToast").setParams({
            title: "Error",
            message: "Please select both Vehicle and Driver.",
            type: "error"
        }).fire();
        return;
    }

    // Call Apex to check compatibility
    var action = component.get("c.isDriverCompatible");
    action.setParams({
        vehicleId: vehicleId,
        driverId: driverId
    });

    action.setCallback(this, function(response) {
        var state = response.getState();
        console.log('Apex Response:', state);

        if (state === "SUCCESS") {
            var isCompatible = response.getReturnValue();
            component.set("v.isDriverCompatible", isCompatible);
            console.log('Compatibility Result:', isCompatible);

            if (isCompatible) {
                // Compatible — proceed to submit form
                var recordEditForm = component.find("recordEditForm");
                if (recordEditForm) {
                    recordEditForm.submit();
                }
            } else {
                //  Not compatible — show error and stop
                $A.get("e.force:showToast").setParams({
                    title: "Error",
                    message: "Driver's license type is not compatible with the selected vehicle class.",
                    type: "error"
                }).fire();
            }
        } else {
            console.error('Apex Error:', response.getError());
            $A.get("e.force:showToast").setParams({
                title: "Error",
                message: "Failed to validate driver compatibility.",
                type: "error"
            }).fire();
        }
    });

    $A.enqueueAction(action);
}







})