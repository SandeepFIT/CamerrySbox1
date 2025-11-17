({
    addExpenseRecord: function (component, event, helper, index) {
        var items = component.get("v.expItems");
        var newItem = {
            'sobjectType': 'Trip_Expense_Item__c',
            'Expense_date__c': '',
            'Expense_type__c': '',
            'Mode_of_payment__c': '',
            'Remarks__c':'',
            'Amount__c': null
        };

        if (index === -1 || items.length === 0) {
            items.push(newItem);
        } else {
            items.splice(Number(index) + 1, 0, newItem);
        }

        component.set("v.expItems", items);
    },

    getGrandTotal: function (component, event, helper) {
        var items = component.get("v.expItems");
        var total = 0;

        for (var i = 0; i < items.length; i++) {
            if (items[i].Amount__c) {
                total += parseFloat(items[i].Amount__c);
            }
        }

        component.set("v.GrandTotal", total);
    },

    showToast: function (message, type) {
        var toast = $A.get("e.force:showToast");
        toast.setParams({
            "title": type === "error" ? "Error" : "Info",
            "message": message,
            "type": type
        });
        toast.fire();
    },

   createExpense: function (component, event, helper) {
    var action = component.get("c.saveExpenses");
    action.setParams({
        recordId: component.get("v.recordId"),
        expenseLines: component.get("v.expItems")
    });

    action.setCallback(this, function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var savedItems = response.getReturnValue();
            component.set("v.expItems", savedItems); // <-- update with Ids

            helper.showToast("Expense Created Successfully \n Please upload bills", "success");

            // enable upload step now
            component.set("v.showUpload", true);
            component.set("v.Isdisabled", true);
            component.set("v.showexpense", false);
            component.set("v.currentsetp", "2");

        } else {
            var errors = response.getError();
            console.error(errors);
            helper.showToast("Error while saving", "error");
        }
    });

    $A.enqueueAction(action);
}

})