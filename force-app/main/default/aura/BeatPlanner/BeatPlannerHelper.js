({
    scrollStopPropagation: function(e) {
        e.stopPropagation();
    },
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message 
        });
        toastEvent.fire(); 
    },
    getRoutes : function(component, event, helper) {
     
        component.set('v.mydata',{});
        component.set('v.searchText','');
      
        var action = component.get("c.getRouteList");
        action.setParams({'uId':  component.get('v.userId')})
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set('v.allroutes', response.getReturnValue());
              
            }
        });
        $A.enqueueAction(action);
    },
    getRoutesMasterList : function(component,helper,event){
        var selectedValue = component.get("v.SelectedRoute");
        var selType= component.get('v.selectType');
        var stlist = component.get('v.LeadDatab');
        var ccList = component.get('v.DealerDatab');
        var disList = component.get('v.DistributorDatab');
        var modrenList = component.get('v.ModernTradeDatab');
        var filteredRecords = [];
        if(selType == 'Lead'){
            if (selectedValue == '') {
                component.set('v.LeadData', stlist);
                component.set('v.LeadDatabc', stlist);
            } else {
                for (var i = 0; i < stlist.length; i++) {
                    if (stlist[i].RouteID == selectedValue) {
                        filteredRecords.push(stlist[i]);
                    }
                }
                component.set('v.LeadData', filteredRecords);
                component.set('v.LeadDatabc', filteredRecords);
            }
        }
        else if(selType == 'Dealer'){
            if (selectedValue == '') {
                component.set('v.DealerData', ccList);
                 component.set('v.DealerDatabc', ccList);
            } else {
                for (var i = 0; i < ccList.length; i++) {
                    if (ccList[i].RouteID == selectedValue) {
                        filteredRecords.push(ccList[i]);
                    }
                }
                component.set('v.DealerData', filteredRecords);
                   component.set('v.DealerDatabc', filteredRecords);
            }
        }
        else if(selType == 'Distributor'){
                if (selectedValue == '') {
                    component.set('v.DistributorData', disList);
                     component.set('v.DistributorDatabc', disList);
                } else {
                    for (var i = 0; i < disList.length; i++) {
                        if (disList[i].RouteID == selectedValue) {
                            filteredRecords.push(disList[i]);
                        }
                    }
                    component.set('v.DistributorData', filteredRecords);
                    component.set('v.DistributorDatabc', filteredRecords);
                }
            }
        else if(selType == 'Modern Trade'){
            if (selectedValue == '') {
                component.set('v.ModernTradeData', modrenList);
                component.set('v.ModernTradeDatac', modrenList);
            }else {
                for (var i = 0; i < modrenList.length; i++) {
                    if (modrenList[i].RouteID == selectedValue) {
                        filteredRecords.push(modrenList[i]);
                    }
                }
                component.set('v.ModernTradeData', filteredRecords);
                component.set('v.ModernTradeDatac', filteredRecords);
            }
        }
    }
})