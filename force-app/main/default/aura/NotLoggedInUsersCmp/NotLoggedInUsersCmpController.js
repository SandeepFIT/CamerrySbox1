({
    doInit : function(component, event, helper) {
        component.set('v.spinner', true); 
        var action1 = component.get("c.getUserData");
        action1.setParams({
            'UserId': component.get('v.SeletedUserId')
        });
        action1.setCallback(this, function(response1) {
            var state1 = response1.getState();
            if (state1 === "SUCCESS") {
                var result1 = response1.getReturnValue();
                //var selectedUserId = component.get('v.SeletedUserId');
                //component.set('v.InActiveUsers', selectedUserId); 
                component.set('v.InActiveUsers', result1.InActiveUsers); 
                
                component.set('v.users', result1.RSM_ZSM_Users);   
                component.set('v.NotloggedinUserCount', result1.NotloggedinUserCount);    
                component.set('v.NotloggedinUsers', result1.NotloggedinUsers);   
                // component.set("v.idlePeriods", result1.IdlePeriods);
                component.set('v.idlePeriods', result1.IdlePeriodslist);
                component.set('v.LastActivity', result1.LastActivityDataList);
                component.set('v.CurrentProfileName', result1.UserProfileName);
                
                component.set('v.spinner', false); 
            }
        });
        $A.enqueueAction(action1);   
    },
    refresh : function(component, event, helper) {
        component.set('v.spinner', true); 
        helper.doInithelper(component, event, helper);
    },
    openMap: function (component, event, helper) {
        const url = event.currentTarget.dataset.url; // Retrieve the URL from the wrapper element
        if (url) {
            if ($A.get("$Browser.formFactor") == 'DESKTOP') {
                window.open(url, "_blank"); // Open the URL in a new tab
            }
            else
            {
                setTimeout(() => {
                    window.location.href = url; // Use window.location.href for mobile devices
                }, 200);
            }
        } else {
            helper.showToast('You are offline!','info');
        }
    }
})