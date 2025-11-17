({
    fetchLastAutoNumber: function(component) {
        var action = component.get("c.getLastAutoNumber");
        action.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                var start = response.getReturnValue();
                component.set("v.lastAutoNumber", start);
                component.set("v.endNumber", start + (component.get("v.recordCount") || 0));
            }
        });
        $A.enqueueAction(action);
    }
})