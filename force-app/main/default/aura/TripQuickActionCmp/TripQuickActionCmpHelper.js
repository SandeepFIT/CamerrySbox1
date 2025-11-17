({
    loadExistingRecord : function(component, recordId) {
    component.set("v.isLoading", true);
    var action = component.get("c.getExistingTripDetails");
    action.setParams({
        tripId: recordId
    });

    action.setCallback(this, function(response){
        component.set("v.isLoading", false);

        if (response.getState() === "SUCCESS") {
            var result = response.getReturnValue(); // This is the wrapper

            if (result && result.trip) {
                var trip = result.trip;

                // Set the selected Vehicle and Driver IDs
                if (trip.Vehicle_Master__c) {
                    component.set("v.selectedVehicleId", trip.Vehicle_Master__c);
                    this.fetchTrips(component, 'Vehicle', trip.Vehicle_Master__c);
                }
                if (trip.Assigned_To__c) {
                    component.set("v.selectedDriverId", trip.Assigned_To__c);
                    this.fetchTrips(component, 'Driver', trip.Assigned_To__c);
                }

                // Optionally, store the ListView Id in an attribute
                if (result.listViewId) {
                    component.set("v.listViewId", result.listViewId);
                }
            }
        } else {
            console.error('Error loading trip details:', response.getError());
        }
    });

    $A.enqueueAction(action);
},

    
    fetchTrips : function(component, type, recordId) {
        console.log('entered helper');
          //  Guard clause: if recordId is null/empty/undefined, exit early
    if (!recordId || recordId.trim() === '') {
        
        return;
    }
        component.set("v.isLoading", true);
        var action = component.get("c.getTrips");
        var currentRecordId = component.get("v.recordId");
        
        action.setParams({
            recordType: type,
            recordId: recordId,
            currentTripId: currentRecordId
        });
        
        action.setCallback(this, function(response){
            component.set("v.isLoading", false);
            if (response.getState() === "SUCCESS") {
                var result = response.getReturnValue();
                if (type === 'Vehicle') {
                    component.set("v.vehicleTrips", result);
                } else {
                    component.set("v.driverTrips", result);
                }
            } else {
                console.log('entered errors');
                var errors = response.getError();
                var message = 'Unknown error';
                if (errors && errors[0] && errors[0].message) {
                    message = errors[0].message;
                }
                console.error('Error fetching trips:', message);
                $A.get("e.force:showToast").setParams({
                    title: "Error",
                    message: "Error loading trips: " + message,
                    type: "error"
                }).fire();
            }
        });
        $A.enqueueAction(action);
    },
validateVehicleExpiry: function(component, vehicleId) {
        var action = component.get("c.validateVehicleExpiry");
        action.setParams({ vehicleId: vehicleId });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                
                if (result !== "OK") {
                    // 🔔 Show error toast
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title: "Vehicle Expired",
                        message: result,
                        type: "error",
                        mode: "sticky",
                        duration: 5000
                    });
                    toastEvent.fire();
                    
                    // ❌ Clear the lookup field properly
                    this.clearVehicleLookup(component);
                    
                } else {
                    // ✅ If valid, proceed to fetch trips
                    this.fetchTrips(component, "Vehicle", vehicleId);
                }
            } else {
                console.error("Error validating vehicle:", response.getError());
                
                // Show error toast
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: "Error",
                    message: "Failed to validate vehicle. Please try again.",
                    type: "error"
                });
                toastEvent.fire();
            }
        });
        
        $A.enqueueAction(action);
    },
    
    clearVehicleLookup: function(component) {
        // Clear component attributes
        component.set("v.selectedVehicleId", null);
        component.set("v.vehicleTrips", []);
        
        // Get the input field
        var lookupField = component.find("vehicleInputField");
        
        if (lookupField) {
            // Method 1: Reset the value
            lookupField.set("v.value", null);
            
            // Method 2: Reset via recordEditForm (if wrapped in one)
            // Force the field to rerender by resetting the record
            var recordEditForm = component.find("recordEditForm");
            if (recordEditForm) {
                recordEditForm.get("v.recordId", null);
            }
            
            // Method 3: DOM-level reset with delay
            window.setTimeout(
                $A.getCallback(function() {
                    try {
                        // Find the actual input element
                        var inputElement = lookupField.getElement();
                        
                        if (inputElement) {
                            // Clear the input value
                            var input = inputElement.querySelector('input');
                            if (input) {
                                input.value = '';
                                
                                // Trigger change event to notify Lightning components
                                input.dispatchEvent(new Event('change', { bubbles: true }));
                            }
                            
                            // Clear any selected pills/chips
                            var pills = inputElement.querySelectorAll('.slds-pill');
                            pills.forEach(function(pill) {
                                var closeBtn = pill.querySelector('.slds-pill__remove');
                                if (closeBtn) {
                                    closeBtn.click();
                                }
                            });
                        }
                        
                        // Re-focus the field for better UX
                        window.setTimeout(
                            $A.getCallback(function() {
                                if (inputElement) {
                                    var input = inputElement.querySelector('input');
                                    if (input) {
                                        input.focus();
                                    }
                                }
                            }),
                            100
                        );
                        
                    } catch (err) {
                        console.warn("Failed to clear lookup field:", err);
                    }
                }),
                300
            );
        }
    },
    



})