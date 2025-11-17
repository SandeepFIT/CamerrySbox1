({
    click: function(component, event, helper) {
        var index = parseInt(event.target.dataset.index);
        var value;
        if (index != undefined && !isNaN(index)) {
            value = component.get("v.steps")[index];
            component.set("v.currentStep", value);
            component.set("v.currentIndex", index);
            helper.renderState(component);
        }
    },
    update: function(component, event, helper) {
        helper.fetchPicklistValues(component, event, helper);
    }
})