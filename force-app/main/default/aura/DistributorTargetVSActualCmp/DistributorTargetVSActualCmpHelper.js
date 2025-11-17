({
    getAllData: function(component,event,helper){
        
        component.set('v.spinner',true);
        var action = component.get('c.getData'); 
        action.setCallback(this,function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set("v.periods", result.Periods);
                component.set('v.selPeriod',result.period);
                component.set('v.users',result.userList);
                component.set('v.customerPrefList',result.customerPref);
                helper.GetTargets(component, event, helper);
              
            }
        });
        $A.enqueueAction(action);   
    },
    GetTargets: function(component,event,helper){
        component.set('v.spinner',true);
        var period = component.get('v.selPeriod');
        if(period !='' && period !=null && period !=undefined )
        {
            var action = component.get("c.getTargetActuals");
            action.setParams({'period':period});
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS" ) {
                    var resultData = response.getReturnValue();
                    //getting all target items related to one period
                    component.set("v.DistributorTargetList", resultData);
                    component.set("v.SearchDistributorTargetList", resultData);
                    component.set("v.curTargets", resultData);
                    component.set("v.exe", true);
                    component.set("v.recordEditable", true);
                    component.set('v.spinner',false);
                    component.set('v.textSearch', '');
                    component.set('v.selUser', '');
                    component.set('v.CustomerPrefrecnce', '');
                     component.set('v.subcatvalue',true); 
                }
            });
            $A.enqueueAction(action);
        }
        else
        {
            helper.showToast("Please Select Period",'info');
            component.set("v.DistributorTargetList", []);
            component.set("v.SearchDistributorTargetList", []);
            component.set("v.curTargets", []);
            component.set('v.spinner',false);
            component.set('v.textSearch', '');
            component.set('v.selUser', '');
            component.set('v.CustomerPrefrecnce', '');
        }
        
       
    },
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message
        });
        toastEvent.fire();
    },
})