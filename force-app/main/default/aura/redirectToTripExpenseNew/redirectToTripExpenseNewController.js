({
	doInit : function(component, event, helper) {
        
    var evt = $A.get("e.force:navigateToComponent");
    evt.setParams({
        componentDef : "c:TripExpenseNEw",
        componentAttributes: {
            recordId : component.get("v.recordId"),
            sObjectName : component.get("v.sObjectName"),
            operationName: component.get("v.operationName"),
        }
    });
    evt.fire();
}
})