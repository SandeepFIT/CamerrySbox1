({
    doInit: function(component, event, helper) {
        component.set('v.AttList1', [{'Distributor':'', 'Block1Sales':'', 'Block2Sales':'', 'Difference':''}]);
        // helper.getUsers(component,event,helper); 
        component.set('v.columns', [
            { label: 'Distributor', fieldName: 'distributor', type: 'text', sortable: true },
            { label: 'Block-1 Sales', fieldName: 'block1Sales', type: 'decimal', sortable: true },
            { label: 'Block-2 Sales', fieldName: 'block2Sales', type: 'decimal', sortable: true },
            { label: 'Difference', fieldName: 'difference', type: 'decimal', sortable: true },
        ]);
    },
    newInput: function(component, event, helper) {
        component.set("v.contnt", true);
    },
    fetchSalesData: function(component, event, helper) {
        var startDate1 = component.get("v.startDate1");
        var endDate1 = component.get("v.endDate1");
        var startDate2 = component.get("v.startDate2");
        var endDate2 = component.get("v.endDate2");

        var action = component.get("c.getSalesData");
        action.setParams({
            startDate1: startDate1,
            endDate1: endDate1,
            startDate2: startDate2,
            endDate2: endDate2
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
            var data = response.getReturnValue();
            alert(JSON.stringify(data));
            
            
            // Sort the data based on difference field
            if (data && data.length > 0) {
            data.sort((a, b) => {
            return new Date(a.difference) - new Date(b.difference);
            });
            } 
            component.set("v.AttList", data);
            
            } else {
                console.error("Failed with state: " + state);
            }
        });

        $A.enqueueAction(action);
    }
})