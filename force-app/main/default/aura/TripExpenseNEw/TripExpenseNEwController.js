({
   doInit: function (component, event, helper) {
    var operation = component.get("v.operationName");
    console.log('operationName:', operation);
    var recordId = component.get('v.recordId');
    console.log('recordId', recordId);

    // Call Apex to fetch picklist values
    var action = component.get("c.getExpenseConfig");
    action.setCallback(this, function (response) {
        if (response.getState() === "SUCCESS") {
            var data = response.getReturnValue();
            component.set("v.expTypes", data.picklists.Expense_type__c);
            component.set("v.paymentModes", data.picklists.Mode_of_payment__c);
            component.set("v.listViewId", data.listViewId);
        }
    });
    $A.enqueueAction(action);

    // Initialize with one blank expense row
    helper.addExpenseRecord(component, event, helper, -1);

    // 🔒 Disable pull-to-refresh & show-more (for Salesforce mobile)
    var detail = {
        isPullToRefreshEnabled: false,
        isPullToShowMoreEnabled: false
    };

    var updateScrollSettingsEvent = new CustomEvent("updateScrollSettings", {
        detail: detail,
        bubbles: true,
        composed: true
    });

    // Use window for Aura
    window.dispatchEvent(updateScrollSettingsEvent);
},



    closeExpense: function (component, event, helper) {
    var operation = component.get("v.operationName");
    
    if(operation === 'Mytrip') {
        // Navigate back to MyTrip page
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:myTripAura",  // your MyTrip component
            componentAttributes: {
                recordId : component.get("v.recordId")
            }
        });
        evt.fire();
    } else {
        // Default behavior → Trip Expense List
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/lightning/o/Trip_Expense_Item__c/list?filterName=Today"
        });
        urlEvent.fire();
    }
    
    $A.get('e.force:refreshView').fire();
},


    dosave: function (component, event, helper) {
        try {
            var items = component.get("v.expItems");

            // simple validation
           for (var i = 0; i < items.length; i++) {
    let missingFields = [];

    if (!items[i].Expense_date__c) {
        missingFields.push("Expense Date");
    }
    if (!items[i].Expense_type__c) {
        missingFields.push("Expense Type");
    }
    if (!items[i].Mode_of_payment__c) {
        missingFields.push("Mode of Payment");
    }
    if (!items[i].Amount__c || items[i].Amount__c <= 0) {
        missingFields.push("Amount");
    }

    if (missingFields.length > 0) {
        let message = "Row " + (i + 1)+" : "  + missingFields.join(", ") + " is missing: ";
        helper.showToast(message, "error");
        return;
    }
}
            console.log('items',items);

            // call Apex to save (you’ll need a server method)
            helper.createExpense(component, event, helper);
            
             component.set("v.showUpload", true);
             component.set('v.Isdisabled', true);
             component.set('v.showexpense',false);
        component.set("v.currentsetp", "2");
            
        } catch (err) {
            console.error(err.message);
        }
    },

    getGrandTotal: function (component, event, helper) {
        helper.getGrandTotal(component, event, helper);
    },

    addRow: function (component, event, helper) {
        var index = event.currentTarget.dataset.record;
        index = index == null || index == undefined ? 0 : index;
        helper.addExpenseRecord(component, event, helper, index);
    },

    removeRow: function (component, event, helper) {
        var index = event.currentTarget.dataset.record;
        var items = component.get("v.expItems");

        if (items[index].Amount__c) {
            var total = items[index].Amount__c;
            var grandtotal = (component.get("v.GrandTotal") - total);
            component.set("v.GrandTotal", Number(grandtotal));
        }

        items.splice(index, 1);
        component.set("v.expItems", items);

        if (items.length < 1) {
            helper.addExpenseRecord(component, event, helper, -1);
        }

        helper.getGrandTotal(component, event, helper);
    },
    doPrevious: function (component, event, helper) {
    component.set("v.showUpload", false);
   component.set("v.showexpense", true);
    component.set('v.Isdisabled', false);
   component.set('v.IsButtondisabled',false); 
    component.set("v.currentsetp", 1);
},

gotoRecord: function (component, event, helper) {
    var operation = component.get("v.operationName");
    var items = component.get("v.expItems");
    var mandatoryTypes = ["Fuel", "Service", "Tyre change", "Challan", "Other"];

    var actionChecks = [];

    items.forEach(function (exp) {
        if (mandatoryTypes.includes(exp.Expense_type__c)) {
            let action = component.get("c.isFileUploaded");
            action.setParams({ expItemId: exp.Id });
            actionChecks.push(new Promise(function (resolve, reject) {
                action.setCallback(this, function (response) {
                    if (response.getState() === "SUCCESS") {
                        let hasFile = response.getReturnValue();
                        if (!hasFile) {
                            reject("Please upload a file for " + exp.Expense_type__c + " expense");
                        } else {
                            resolve();
                        }
                    } else {
                        reject("Error while checking file upload");
                    }
                });
                $A.enqueueAction(action);
            }));
        }
    });

    // Validate all mandatory uploads
    Promise.all(actionChecks)
        .then(function () {
            //  Navigation logic same as closeExpense
            if (operation === 'Mytrip') {
                // Navigate back to MyTrip page
                var evt = $A.get("e.force:navigateToComponent");
                evt.setParams({
                    componentDef: "c:myTripAura", // Your MyTrip component
                    componentAttributes: {
                        recordId: component.get("v.recordId")
                    }
                });
                evt.fire();
            } else {
                // Default behavior → Trip Expense List
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": "/lightning/o/Trip_Expense_Item__c/list?filterName=Today"
                });
                urlEvent.fire();
            }

            // Refresh view
            $A.get('e.force:refreshView').fire();
        })
        .catch(function (errorMsg) {
            helper.showToast(errorMsg, "warning");
        });
},


     validateDate : function(component, event, helper) {
        let selectedDate = event.getSource().get("v.value");
        let today = new Date();
        let dd = String(today.getDate()).padStart(2, '0');
        let mm = String(today.getMonth() + 1).padStart(2, '0');
        let yyyy = today.getFullYear();
        let formattedToday = yyyy + '-' + mm + '-' + dd;

        if (selectedDate > formattedToday) {
            // Reset invalid future date
            event.getSource().set("v.value", null);

            // Show error toast
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Invalid Date",
                "message": "Future dates are not allowed. Please select today or a past date.",
                "type": "error"
            });
            toastEvent.fire();
        }
    }
})