({
    getDayMasterList : function(component, event, helper) {
        
        component.set('v.spinner',true);
        component.set('v.selectType','');
        component.set('v.SelectedRoute','');
        component.set('v.searchReco','');
        component.set('v.LeadData',[]);
        component.set('v.DealerData',[]);
        component.set('v.DistributorData',[]);
        component.set('v.ModernTradeData',[]);
        component.set('v.LeadDatab',[]);
        component.set('v.DealerDatab',[]);
        component.set('v.DistributorDatab',[]);
        component.set('v.ModernTradeDatab',[]);
        component.set('v.LeadDatabc',[]);
        component.set('v.DealerDatabc',[]);
        component.set('v.DistributorDatabc',[]);
        component.set('v.ModernTradeDatac',[]);
        component.set("v.selectedList", []);
        component.set("v.selectedItems", '');
        var action = component.get("c.getTemplateData");
        action.setParams({'day':  component.get('v.Day'),
                          'beatTemplateId':  component.get('v.recordId')})
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set('v.allroutes', result.routeList);
                var lead = component.get('v.LeadData');
                var dealer = component.get('v.DealerData');
                var head = component.get('v.DistributorData');
                var modren = component.get('v.ModernTradeData');
                var selectedList = component.get("v.selectedList");
                var beatTemplateData = result.beatTemplateDataList;
                // **Sort beatTemplateData by isSelected in descending order (true first)**
                beatTemplateData.sort((a, b) => b.isSelected - a.isSelected);
                
                for(var i=0;i<beatTemplateData.length;i++){
                    if(beatTemplateData[i].masterType == 'Lead'){
                        lead.push(beatTemplateData[i]);
                    }
                    else if(beatTemplateData[i].masterType == 'Dealer'){
                        dealer.push(beatTemplateData[i]);
                    }
                    else if(beatTemplateData[i].masterType == 'Distributor'){
                        head.push(beatTemplateData[i]);
                    }
                    else if(beatTemplateData[i].masterType == 'Modern Trade'){
                        modren.push(beatTemplateData[i]);
                    }
                    if(beatTemplateData[i].isSelected){
                        if (!selectedList.includes(beatTemplateData[i].recId)) {
                            selectedList.push(beatTemplateData[i].recId);
                        }
                    }
                    
                }
                
             

                component.set('v.LeadData',lead);
                component.set('v.DealerData',dealer);
                component.set('v.DistributorData',head);
                component.set('v.ModernTradeData',modren);
                
                component.set('v.LeadDatab',lead);
                component.set('v.DealerDatab',dealer);
                component.set('v.DistributorDatab',head);
                component.set('v.ModernTradeDatab',modren);
                
                component.set('v.LeadDatabc',lead);
                component.set('v.DealerDatabc',dealer);
                component.set('v.DistributorDatabc',head);
                component.set('v.ModernTradeDatac',modren);
                
                
                
                component.set("v.selectedList", selectedList);
                component.set("v.selectedItems", selectedList.length);
                component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action);
    },
    getRoutesMasterList : function(component,helper,event){
        component.set('v.spinner',true);
        var selectedValue = component.get("v.SelectedRoute").toLowerCase(); // Convert to lowercase for case-insensitive search
        var selType = component.get('v.selectType');
        var stlist = component.get('v.LeadDatab');
        var ccList = component.get('v.DealerDatab');
        var disList = component.get('v.DistributorDatab');
        var modrenList = component.get('v.ModernTradeDatab');
        var filteredRecords = [];
        
        function filterRecords(dataList) {
            if (!selectedValue) { // If no search value, return full list
                return dataList;
            }
            return dataList.filter(record => record.route && record.route.toLowerCase().includes(selectedValue) );
        }

        if(selType == 'Lead') {
            filteredRecords = filterRecords(stlist);
            component.set('v.LeadData', filteredRecords);
            component.set('v.LeadDatabc', filteredRecords);
        }
        else if(selType == 'Dealer') {
            filteredRecords = filterRecords(ccList);
            component.set('v.DealerData', filteredRecords);
            component.set('v.DealerDatabc', filteredRecords);
        }
        else if(selType == 'Distributor') {
            filteredRecords = filterRecords(disList);
            component.set('v.DistributorData', filteredRecords);
            component.set('v.DistributorDatabc', filteredRecords);
        }
        else if(selType == 'Modern Trade') {
            filteredRecords = filterRecords(modrenList);
            component.set('v.ModernTradeData', filteredRecords);
            component.set('v.ModernTradeDatac', filteredRecords);
        }
        component.set('v.spinner',false);
 
    },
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
})