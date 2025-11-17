({
    getSites : function(component, event, helper) {
        
        var action=component.get("c.getSites");
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var retValue = response.getReturnValue();
                component.set('v.siteList',retValue.site);
                component.set('v.userProfile',retValue.prof);
            }
        });
        $A.enqueueAction(action);
    },
    
})