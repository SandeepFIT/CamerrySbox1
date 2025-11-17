({
    doInit: function (component, event, helper) {
        let action = component.get("c.getParentRequestedDate");
        action.setParams({
            recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let parentDate = response.getReturnValue();
                
                // Initialize brandingItems with parent requested date
                component.set("v.brandingItems", [
                    {
                        'sobjectType': 'Branding_Request_Item__c',
                        'Description__c': '',
                        'Requested_Date__c': parentDate,
                        'UOM__c': '',
                        'Quantity__c': 0,
                        'Unit_Price__c': 0,
                        'Amount__c': 0
                    }
                ]);
            } else {
                console.error('Error fetching parent date:', response.getError());
            }
        });
        
        $A.enqueueAction(action);
    },
    
    addRow: function (component, event, helper) {
        let items = component.get("v.brandingItems");
        let defaultDate = items.length > 0 ? items[0].Requested_Date__c : '';
        
        items.push({
            'sobjectType': 'Branding_Request_Item__c',
            'Description__c': '',
            'Requested_Date__c': defaultDate,
            'UOM__c': '',
            'Quantity__c': 0,
            'Unit_Price__c': 0,
            'Amount__c': 0
        });
        
        component.set("v.brandingItems", items);
    },
    removeRow: function (component, event, helper) {
        let index = event.getSource().get("v.value");
        let items = component.get("v.brandingItems");
        
        // Don't remove if only one row is left
        if (items.length <= 1) {
            // Optional: show a toast or alert if needed
            console.warn("At least one row must remain.");
            return;
        }
        
        // Deep clone to avoid reference issues
        let newItems = JSON.parse(JSON.stringify(items));
        newItems.splice(index, 1);
        
        component.set("v.brandingItems", newItems);
    },
    
    
    
    
    recalculateAmount: function (component, event, helper) {
        let items = component.get("v.brandingItems");
        items.forEach(function (item) {
            let qty = parseFloat(item.Quantity__c) || 0;
            let price = parseFloat(item.Unit_Price__c) || 0;
            item.Amount__c = qty * price;
        });
        component.set("v.brandingItems", items);
    },
    
    saveItems: function (component, event, helper) {
        let items = component.get("v.brandingItems");
        let isValid = true;
        
        // Validate Description for all rows
        for (let i = 0; i < items.length; i++) {
            if (!items[i].Description__c || items[i].Description__c.trim() === '') {
                isValid = false;
                // Show toast for missing description
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: "Error!",
                    message: "Please enter Description in row " + (i + 1) + ".",
                    type: "error"
                });
                toastEvent.fire();
                break; // stop checking after the first error
            }
        }
        
        if (!isValid) {
            return; // Stop save if invalid
        }
        
        // Continue with save logic
        let recordId = component.get("v.recordId");
        let action = component.get("c.saveBrandingItems");
        action.setParams({
            recordId: recordId,
            items: items
        });
        
        action.setCallback(this, function (response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: "Success",
                    message: "Branding Items saved successfully.",
                    type: "success"
                });
                toastEvent.fire();
                
                let navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId,
                    "slideDevName": "detail"
                });
                navEvt.fire();
            } else {
                let errors = response.getError();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: "Error",
                    message: errors && errors[0] && errors[0].message ? errors[0].message : "Unknown error",
                    type: "error"
                });
                toastEvent.fire();
            }
        });
        
        $A.enqueueAction(action);
    },
    
    
    cancel: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        
    },
    
})