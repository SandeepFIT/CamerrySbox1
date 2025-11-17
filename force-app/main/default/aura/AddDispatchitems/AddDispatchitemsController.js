({
    doInit: function (component, event, helper) {
        let tripId = component.get("v.recordId");
        
        let dispatchAction = component.get("c.getDispatchDataForTrip");
        dispatchAction.setParams({ tripId: tripId });
        
        dispatchAction.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                let dispatchRows = response.getReturnValue();
                
                // Always load all invoices for search
                let allInvoiceAction = component.get("c.getAllInvoices");
                allInvoiceAction.setCallback(this, function (res) {
                    if (res.getState() === "SUCCESS") {
                        let allInvoices = res.getReturnValue();
                        component.set("v.allInvoices", allInvoices);
                        
                        if (dispatchRows && dispatchRows.length > 0) {
                            dispatchRows.forEach(row => {
                                let matchingInvoice = allInvoices.find(inv => inv.Id === row.selectedInvoiceId);
                                row.selectedInvoiceName = matchingInvoice ? matchingInvoice.Invoice_No__c : '';
                                row.searchKeyword = matchingInvoice ? matchingInvoice.Invoice_No__c : '';
                                row.filteredInvoices = [];
                            });
                            component.set("v.inputRows", dispatchRows);
                        } else {
                            component.set("v.inputRows", [{
                                searchKeyword: '',
                                filteredInvoices: [],
                                selectedInvoiceId: '',
                                selectedInvoiceName: '',
                                showItems: true ,
                                invoiceItems: []
                            }]);
                        }
                    }
                });
                
                $A.enqueueAction(allInvoiceAction);
            } else {
                console.error("Failed to check existing dispatch", response.getError());
            }
        });
        
        $A.enqueueAction(dispatchAction);
    },
    
    handleSearchChange: function (component, event, helper) {
        let index = event.getSource().get("v.name");
        let keyword = event.getSource().get("v.value");
        let allInvoices = component.get("v.allInvoices") || [];
        let inputRows = component.get("v.inputRows");
        
        // Update the search keyword for the specific row
        inputRows[index].searchKeyword = keyword;
        
        // Filter invoices for this row
        let filtered = [];
        if (keyword && keyword.trim() !== '') {
            filtered = allInvoices.filter(inv =>
                                          inv.Invoice_No__c && inv.Invoice_No__c.toLowerCase().includes(keyword.toLowerCase())
                                         );
        }
        inputRows[index].filteredInvoices = filtered.slice(0, 5);
        
        component.set("v.inputRows", inputRows);
    },
    
    selectInvoice: function (component, event, helper) {
        let invoiceId = event.currentTarget.dataset.id;
        let index = event.currentTarget.dataset.index;
        let inputRows = component.get("v.inputRows");
        let allInvoices = component.get("v.allInvoices") || [];
        
        // Find and store the invoice
        let selectedInvoice = allInvoices.find(inv => inv.Id === invoiceId);
        
        inputRows[index].selectedInvoiceId = invoiceId;
        inputRows[index].selectedInvoiceName = selectedInvoice ? selectedInvoice.Invoice_No__c : '';
        inputRows[index].searchKeyword = selectedInvoice ? selectedInvoice.Invoice_No__c : ''; // <-- update this
        inputRows[index].filteredInvoices = [];
        
        // Fetch items for this invoice
        let action = component.get("c.getInvoiceItems");
        action.setParams({ invoiceId: invoiceId });
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                 inputRows[index].invoiceItems = response.getReturnValue();

        // 🔹 Default Dispatch Quantity = Ordered Quantity
        inputRows[index].invoiceItems.forEach(item => {
            if (!item.Dispatch_Quantity__c || item.Dispatch_Quantity__c === 0) {
                item.Dispatch_Quantity__c = item.Quantity__c;
            }
        });

        component.set("v.inputRows", inputRows);
            } else {
                console.error("Failed to get invoice items", response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    
    addRow: function (component, event, helper) {
        let inputRows = component.get("v.inputRows");
        inputRows.push({
            searchKeyword: '',
            filteredInvoices: [],
            selectedInvoiceId: '',
            showItems: true ,
            invoiceItems: []
        });
        component.set("v.inputRows", inputRows);
    },
    
    /*removeRow: function (component, event, helper) {
  let index = parseInt(event.getSource().get("v.value"), 10);
  let inputRows = component.get("v.inputRows");
  let row = inputRows[index];
    console.log('dispatch id -',row.dispatchId);

  if (row.dispatchId) {
    if (confirm("Are you sure you want to delete the Dispatch and its related items?")) {
      let action = component.get("c.deleteDispatchRecord");
      action.setParams({ dispatchId: row.dispatchId });

      action.setCallback(this, function(response) {
        if (response.getState() === "SUCCESS") {
          // Remove current dispatched row
          inputRows.splice(index, 1);
        } else {
          alert('Error deleting dispatch: ' + JSON.stringify(response.getError()));
        }
        // If no rows remain, add a blank row
        if (inputRows.length === 0) {
          inputRows.push({
            searchKeyword: '',
            filteredInvoices: [],
            selectedInvoiceId: '',
            selectedInvoiceName: '',
            invoiceItems: []
          });
        }
        component.set("v.inputRows", inputRows);
      });
      $A.enqueueAction(action);
    }
  } else {
    // No DispatchId — simple row delete
    if (inputRows.length > 1) {
      inputRows.splice(index, 1);
      component.set("v.inputRows", inputRows);
    } else {
      alert('At least one row is required.');
    }
  }
}, */
    //newly added
    removeRow: function (component, event, helper) {
        let index = parseInt(event.getSource().get("v.value"), 10);
        let inputRows = component.get("v.inputRows");
        let row = inputRows[index];
        
        // If dispatchId exists, show confirmation modal
        if (row.dispatchId) {
            component.set("v.rowToDeleteIndex", index);
            component.set("v.showDeleteModal", true);
        } else {
            // Direct delete for unsaved rows
            if (inputRows.length > 1) {
                inputRows.splice(index, 1);
                component.set("v.inputRows", inputRows);
            } else {
                // Show warning toast instead of alert
                $A.get("e.force:showToast").setParams({
                    title: "Warning",
                    message: "At least one row is required.",
                    type: "warning",
                    mode: "dismissible"
                }).fire();
            }
        }
    },
    
    confirmDelete: function (component, event, helper) {
          if (!confirm("Do you really want to delete this dispatch?")) {
        return; //  User clicked Cancel → stop here
    }
        let index = component.get("v.rowToDeleteIndex");
        let inputRows = component.get("v.inputRows");
        let row = inputRows[index];
        
        let action = component.get("c.deleteDispatchRecord");
        action.setParams({ dispatchId: row.dispatchId });
        
        action.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                inputRows.splice(index, 1);
                
                // Show success toast
                $A.get("e.force:showToast").setParams({
                    title: "Success",
                    message: "Dispatch deleted successfully.",
                    type: "success",
                    mode: "dismissible"
                }).fire();
            } else {
                let errors = response.getError();
                let message = (errors && errors[0] && errors[0].message) ? errors[0].message : "Unknown error";
                
                $A.get("e.force:showToast").setParams({
                    title: "Error",
                    message: "Error deleting dispatch: " + message,
                    type: "error",
                    mode: "sticky"
                }).fire();
            }
            
            // If all rows are deleted, add one blank row
            if (inputRows.length === 0) {
                inputRows.push({
                    searchKeyword: '',
                    filteredInvoices: [],
                    selectedInvoiceId: '',
                    selectedInvoiceName: '',
                    showItems: true ,
                    invoiceItems: []
                });
            }
            
            component.set("v.inputRows", inputRows);
            component.set("v.showDeleteModal", false);
        });
        
        $A.enqueueAction(action);
    },
    
    
    cancelDelete: function (component, event, helper) {
        component.set("v.showDeleteModal", false);
    },
    
updateDispatchQty: function(component, event, helper) {
    const inputCmp = event.getSource();
    const el = inputCmp.getElement();
    
    // Find wrapper div with data-row / data-item
    let wrapper = el ? el.closest('[data-row]') : null;
    if (!wrapper) {
        return;
    }
    
    const rowIndex = parseInt(wrapper.getAttribute('data-row'), 10);
    const itemIndex = parseInt(wrapper.getAttribute('data-item'), 10);
    const inputRows = component.get('v.inputRows') || [];
    
    if (!isNaN(rowIndex) && !isNaN(itemIndex) &&
        inputRows[rowIndex] && inputRows[rowIndex].invoiceItems &&
        inputRows[rowIndex].invoiceItems[itemIndex]) {

        // Get the new value and validate it
        let newValue = inputCmp.get('v.value');
        let maxQuantity = parseFloat(inputRows[rowIndex].invoiceItems[itemIndex].Quantity__c) || 0;
        let itemName = inputRows[rowIndex].invoiceItems[itemIndex].Name || 'Unknown Item';
        let previousValue = inputRows[rowIndex].invoiceItems[itemIndex].Dispatch_Quantity__c || 0;
        
        // Clear any existing highlights first
        if (el) {
            el.classList.remove('error-highlight');
            let actualInput = el.querySelector('input');
            if (actualInput) {
                actualInput.classList.remove('error-highlight');
            }
            
            let tableRow = el.closest('.table-row');
            if (tableRow) {
                tableRow.classList.remove('error-highlight-row');
            }
        }
        
        // Validation: Don't allow values greater than max quantity
        if (newValue && parseFloat(newValue) > maxQuantity) {
            // Reset to previous valid value
            inputCmp.set('v.value', previousValue);
            
            // Show error highlighting
            let tableRow = el.closest('.table-row');
            if (tableRow) {
                tableRow.classList.add('error-highlight-row');
            }
            
            el.classList.add('error-highlight');
            let actualInput = el.querySelector('input');
            if (actualInput) {
                actualInput.classList.add('error-highlight');
                actualInput.focus();
            }
            
            // Show error toast
            $A.get("e.force:showToast").setParams({
                title: "Invalid Quantity",
                message: "Dispatch quantity for '" + itemName + "' cannot exceed the available quantity of " + maxQuantity + ".",
                type: "error",
                mode: "sticky"
            }).fire();
            
            return; // Don't update the model
        }
        
        // Validation: Don't allow negative values
        if (newValue && parseFloat(newValue) < 0) {
            // Reset to previous valid value
            inputCmp.set('v.value', previousValue);
            
            // Show error highlighting
            let tableRow = el.closest('.table-row');
            if (tableRow) {
                tableRow.classList.add('error-highlight-row');
            }
            
            el.classList.add('error-highlight');
            let actualInput = el.querySelector('input');
            if (actualInput) {
                actualInput.classList.add('error-highlight');
                actualInput.focus();
            }
            
            $A.get("e.force:showToast").setParams({
                title: "Invalid Quantity",
                message: "Dispatch quantity cannot be negative.",
                type: "error",
                mode: "sticky"
            }).fire();
            
            return; // Don't update the model
        }
        
        // If validation passes, update the model
        inputRows[rowIndex].invoiceItems[itemIndex].Dispatch_Quantity__c = newValue;
        component.set('v.inputRows', inputRows);
    }
},
    
    cancel: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        
    },
// Enhanced saveDispatch function with better error highlighting
saveDispatch: function (component, event, helper) {
    let inputRows = component.get("v.inputRows");
    let tripId = component.get("v.recordId");

    // Clear any existing highlights first
    helper.clearAllHighlights(component);

    // Duplicate invoice check before saving
    let seenInvoices = new Map();
    for (let i = 0; i < inputRows.length; i++) {
        let invoiceId = inputRows[i].selectedInvoiceId;
        if (invoiceId) {
            if (seenInvoices.has(invoiceId)) {
                let firstIndex = seenInvoices.get(invoiceId);
                let firstInvoiceName = inputRows[firstIndex].selectedInvoiceName || "Unknown";

                $A.get("e.force:showToast").setParams({
                    title: "Duplicate Invoice",
                    message: "Invoice '" + firstInvoiceName + "' was already added first. Please remove the duplicate.",
                    type: "error",
                    mode: "sticky"
                }).fire();
                return;
            } else {
                seenInvoices.set(invoiceId, i);
            }
        }
    }

    let dispatchPayload = [];
    let hasValidationError = false;

    for (let rowIndex = 0; rowIndex < inputRows.length; rowIndex++) {
        let row = inputRows[rowIndex];
        let invoiceId = row.selectedInvoiceId;
        if (!invoiceId) continue;

        let items = row.invoiceItems || [];
        for (let itemIndex = 0; itemIndex < items.length; itemIndex++) {
            let item = items[itemIndex];
            if (item.Dispatch_Quantity__c && parseFloat(item.Dispatch_Quantity__c) > 0) {
                let invoiceName = row.selectedInvoiceName || "Unknown Invoice";

                // Validation: Dispatch Quantity ≤ Quantity
                if (parseFloat(item.Dispatch_Quantity__c) > parseFloat(item.Quantity__c)) {
                    hasValidationError = true;
                    
                    // Highlight the specific input field
                    helper.highlightErrorField(component, rowIndex, itemIndex);
                    
                    $A.get("e.force:showToast").setParams({
                        title: "Validation Error",
                        message: "Dispatch quantity for item '" + (item.Name || "Unknown") + 
                                 "' in invoice '" + invoiceName + 
                                 "' cannot exceed ordered quantity (" + item.Quantity__c + ").",
                        type: "error",
                        mode: "sticky"
                    }).fire();
                    
                    // Don't return immediately - highlight all errors first
                    continue;
                }

                dispatchPayload.push({
                    invoiceId: invoiceId,
                    invoiceItemId: item.Id,
                    dispatchQuantity: item.Dispatch_Quantity__c
                });
            }
        }
    }

    // If there were validation errors, stop the save process
    if (hasValidationError) {
        return;
    }

    if (dispatchPayload.length === 0) {
        $A.get("e.force:showToast").setParams({
            title: "Warning",
            message: "Please enter at least one valid dispatch quantity.",
            type: "warning",
            mode: "dismissible"
        }).fire();
        return;
    }

    let action = component.get("c.saveDispatchRecords");
    action.setParams({
        tripId: tripId,
        dispatchData: JSON.stringify(dispatchPayload)
    });

    action.setCallback(this, function (response) {
        if (response.getState() === "SUCCESS") {
            $A.get("e.force:showToast").setParams({
                title: "Success",
                message: "Dispatch saved successfully!",
                type: "success"
            }).fire();
            
            var navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": tripId,
                "slideDevName": "detail"
            });
            navEvt.fire();

            $A.get("e.force:closeQuickAction").fire();
        } else {
            let errors = response.getError();
            let message = (errors && errors[0] && errors[0].message) 
                ? errors[0].message 
                : "An error occurred while saving.";

            $A.get("e.force:showToast").setParams({
                title: "Error",
                message: message,
                type: "error",
                mode: "sticky"
            }).fire();

            console.error("Save failed:", errors);
        }
    });

    $A.enqueueAction(action);
},

  toggleRowItems: function (component, event, helper) {
    let index = event.getSource().get("v.value"); 
    let inputRows = component.get("v.inputRows");
    inputRows[index].showItems = !inputRows[index].showItems;
    component.set("v.inputRows", inputRows);
}

});