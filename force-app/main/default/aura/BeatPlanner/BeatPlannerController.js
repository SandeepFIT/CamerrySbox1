({
    handleTouchMove: function(component, event, helper) {
        event.stopPropagation();
    },
    doInit : function(component, event, helper) {
        component.set('v.userId', component.get('v.beatRecord.Select_Executive__c'));
        var today = new Date();
        component.set("v.dateSelected", today);
        component.set('v.dateSelected','');
        var ipo = $A.get("$Browser.isIPhone");
        var andro = $A.get("$Browser.isAndroid");
        component.set('v.isAndroid',andro);
        component.set('v.isIphone',ipo);
        helper.getRoutes(component, event, helper);
        
        
        // To Disable Pull Refresh
        var detail = {};
        detail["isPullToRefreshEnabled"] = false;
        detail["isPullToShowMoreEnabled"] = false;
        var updateScrollSettingsEvent = new CustomEvent("updateScrollSettings", {
            detail: detail,
            bubbles: true,
            composed: true
        });
        dispatchEvent(updateScrollSettingsEvent);
        
    },  
    updateUserId: function(component, event, helper) {
        component.set('v.userId', component.get('v.beatRecord.Select_Executive__c')); 
    },
    /**When Date is Selected**/
    getTodaysData:function(component, event, helper){
        var StartDate = component.get('v.beatRecord.Start_Date__c');
        var EndDate =  component.get('v.beatRecord.End_Date__c');
        var nowdat = component.get('v.dateSelected');
        var Month = component.get('v.beatRecord.Month_Name__c');
        var Year = component.get('v.beatRecord.Year__c');

        var selectedDate = new Date(nowdat);
        var currentDate = new Date();
        selectedDate.setHours(0, 0, 0, 0);
        currentDate.setHours(0, 0, 0, 0);
        
        var jsDate = new Date(nowdat);
        jsDate.setDate(jsDate.getDate() + 1);
        var nextDay = jsDate.toISOString().slice(0, 10);
        component.set("v.nextDayDate", nextDay);
        component.set('v.selectType','');
        component.set('v.LeadData',[]);
        component.set('v.DealerData',[]);
        component.set('v.DistributorData',[]);
        component.set('v.ModernTradeData',[]);
        component.set('v.selectedList',[]);
        component.set('v.selectedItems','');
        component.set('v.spinner',true);
        component.set("v.ButtonAccess", false);
        
        if(nowdat <=EndDate &&  nowdat >= StartDate )
        {
            if(selectedDate >= currentDate) 
            {
                  component.set('v.spinner',true);
                var action = component.get("c.getTodaysData1");
                action.setParams({
                    'beatId': component.get('v.recordId'),
                    'selectedDate': component.get('v.dateSelected'),
                    'UserID': component.get('v.userId'),
                })
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        component.set("v.ButtonAccess", true);
                        var result = response.getReturnValue();
                        var drs = component.get('v.LeadData');
                        var ccs = component.get('v.DealerData');
                        var head = component.get('v.DistributorData');
                        var modren = component.get('v.ModernTradeData');
                        var selectedList = component.get("v.selectedList");
                        for(var i=0;i<result.length;i++){
                            if(result[i].MasterType == 'Lead'){
                                drs.push(result[i]);
                            }
                            else if(result[i].MasterType == 'Dealer'){
                                ccs.push(result[i]);
                            }
                            else if(result[i].MasterType == 'Distributor'){
                                head.push(result[i]);
                            }
                            else if(result[i].MasterType == 'Modern Trade'){
                                modren.push(result[i]);
                            }
                            if(result[i].isSelected){
                                if (!selectedList.includes(result[i].recId)) {
                                    selectedList.push(result[i].recId);
                                }
                            }
                            
                        }
                        //alert(JSON.stringify(modren));
                        
                        component.set('v.LeadData',drs);
                        component.set('v.DealerData',ccs);
                        component.set('v.DistributorData',head);
                        component.set('v.ModernTradeData',modren);
                        
                        component.set('v.LeadDatab',drs);
                        component.set('v.DealerDatab',ccs);
                        component.set('v.DistributorDatab',head);
                        component.set('v.ModernTradeDatab',modren);
                        
                        component.set('v.LeadDatabc',drs);
                        component.set('v.DealerDatabc',ccs);
                        component.set('v.DistributorDatabc',head);
                        component.set('v.ModernTradeDatac',modren);
                        
                        
                        
                        component.set("v.selectedList", selectedList);
                        component.set("v.selectedItems", selectedList.length);
                          component.set('v.spinner',false);
                        
                    }
                });
                $A.enqueueAction(action);
                
                
            }
            else
            {
                
                 component.set('v.spinner',false);
                helper.showToast('Please select the future date', 'info');
                component.set('v.dateSelected','');
                component.set('v.selectType','');
                component.set('v.LeadData',[]);
                component.set('v.DealerData',[]);
                component.set('v.DistributorData',[]);
                component.set('v.ModernTradeData',[]);
                component.set('v.selectedList',[]);
                component.set('v.selectedItems','');
            }
            
        }
        else
        {
         
             component.set('v.spinner',false);
            helper.showToast('Please Select the Date in '+Month+' '+Year,'info');
            component.set('v.dateSelected','');
            component.set('v.selectType','');
            component.set('v.LeadData',[]);
            component.set('v.DealerData',[]);
            component.set('v.DistributorData',[]);
            component.set('v.ModernTradeData',[]);
            component.set('v.selectedList',[]);
            component.set('v.selectedItems','');
        }
       
       
    },
    /**When Visit Type Selected **/
    getData: function (component, event, helper) {
       /* var drs = component.get('v.LeadData');
        var ccs = component.get('v.DealerData'); 
        var headoff = component.get('v.DistributorData');  
        var Modren = component.get('v.ModernTradeData');  
        var selType= component.get('v.selectType');
        var selectedList = component.get("v.selectedList");*/
        /*
        var userName = component.get("v.allroutes.Name"); 
        if(  userName != 'choose' && userName != '' && userName != undefined && userName != null ){
            helper.getRoutesMasterList(component,event, helper); 
        }
         
        if(selType == 'Lead'){
            //to get Desired Route Leads
          
            //to set selected Items Count
            for(var i=0;i<drs.length;i++){
                if(drs[i].isSelected){
                    if (!selectedList.includes(drs[i].recId)) {
                        selectedList.push(drs[i].recId);
                        component.set("v.selectedItems", selectedList.length);
                    }
                }
            }
        }
        else if(selType == 'Dealer'){
            var userName = component.get("v.allroutes.Name"); 
            if(  userName != 'choose' && userName != '' && userName != undefined && userName != null ){
                helper.getRoutesMasterList(component,event, helper); 
            }
            for(var i=0;i<ccs.length;i++){
                if(ccs[i].isSelected){
                    if (!selectedList.includes(ccs[i].recId)) {
                        selectedList.push(ccs[i].recId);
                        component.set("v.selectedItems", selectedList.length);
                    }
                }
            }       
        }
        else if(selType == 'Distributor'){
            var userName = component.get("v.allroutes.Name"); 
            if(  userName != 'choose' && userName != '' && userName != undefined && userName != null ){
                helper.getRoutesMasterList(component,event, helper); 
            }
            for(var i=0;i<headoff.length;i++){
                if(headoff[i].isSelected){
                    if (!selectedList.includes(headoff[i].recId)) {
                        selectedList.push(headoff[i].recId);
                        component.set("v.selectedItems", selectedList.length);
                    }
                }
            }       
        }
        else if(selType == 'Modern Trade'){
            var userName = component.get("v.allroutes.Name"); 
            if(  userName != 'choose' && userName != '' && userName != undefined && userName != null ){
                helper.getRoutesMasterList(component,event, helper); 
            }
            for(var i=0;i<Modren.length;i++){
                if(Modren[i].isSelected){
                    if (!selectedList.includes(Modren[i].recId)) {
                        selectedList.push(Modren[i].recId);
                        component.set("v.selectedItems", selectedList.length);
                    }
                }
            }       
        }*/
        component.set('v.SelectedRoute','');
        helper.getRoutesMasterList(component,event, helper); 
        component.set('v.showData', true);
        
        
    },
    addtoList :function(component, event, helper){
        var targetVal = event.currentTarget;
        var index = event.currentTarget.dataset.record;
        var dataId = targetVal.dataset.value;
        var drs = component.get('v.LeadData');
        var ccs = component.get('v.DealerData');
        var head = component.get('v.DistributorData'); 
        var Modren = component.get('v.ModernTradeData');   
        var selectedList = component.get("v.selectedList");
        if (selectedList === null) {
            selectedList = [];
        }
        if (!selectedList.includes(dataId)) {
            selectedList.push(dataId);
            component.set("v.selectedItems", selectedList.length);
        }
        //alert(selectedList);
        var selType = component.get('v.selectType');
        if (selType === 'Lead')
            drs[index].isSelected = true;
        if (selType === 'Dealer')
            ccs[index].isSelected = true;
        if (selType === 'Distributor')
            head[index].isSelected = true;
        if (selType === 'Modern Trade')
            Modren[index].isSelected = true;
        
        component.set('v.LeadData', drs);
        component.set('v.DealerData', ccs);
        component.set('v.DistributorData', head);
        component.set('v.ModernTradeData', Modren);
        var seList = component.get('v.selectedItems');
        if (seList > 0) {
            component.set('v.selected', true);
        }
        
    },
    removefromList :function(component, event, helper){
        var targetVal = event.currentTarget;
        var index = event.currentTarget.dataset.record;
        var dataId = targetVal.dataset.value;
        var drs = component.get('v.LeadData');
        var ccs = component.get('v.DealerData');
        var Head = component.get('v.DistributorData');
        var Modren = component.get('v.ModernTradeData');
        
        var deleteList = component.get('v.deleteList');
        var selectedList = component.get("v.selectedList");
        var indexToRemove = selectedList.indexOf(dataId);
        if (indexToRemove !== -1) {
            selectedList.splice(indexToRemove, 1);
            component.set("v.selectedItems", selectedList.length);
        }
        var selType= component.get('v.selectType');
        if(selType == 'Lead'){
            // alert(JSON.stringify(drs));
            if(drs[index].visitId!=undefined){
                deleteList.push(drs[index].visitId);
            }
            drs[index].isSelected=false;
        }
        if(selType == 'Dealer'){
            if(ccs[index].visitId!=undefined){
                deleteList.push(ccs[index].visitId);
            }
            ccs[index].isSelected=false;
        }
        if(selType == 'Distributor'){
            if(Head[index].visitId!=undefined){
                deleteList.push(Head[index].visitId);
            }
            Head[index].isSelected=false;
        }  
        if(selType == 'Modern Trade'){
            if(Modren[index].visitId!=undefined){
                deleteList.push(Modren[index].visitId);
            }
            Modren[index].isSelected=false;
        }  
        component.set('v.LeadData',drs);
        component.set('v.DealerData',ccs);
        component.set('v.DistributorData',Head);
        component.set('v.ModernTradeData',Modren);
        component.set('v.selectedList', selectedList);
        var seList = component.get('v.selectedItems');
        //alert(component.get('v.selectedItems'));
        if(seList > 0){
            component.set('v.selected',true);
        }
        else
        {
            component.set('v.selected',false);
        }
        
    },
    showVisits:function(component, event, helper){
        var targetVal = event.currentTarget;
        var index = event.currentTarget.dataset.record;
        var dataId = targetVal.dataset.value;
        var customerTypeval = targetVal.dataset.customerType;  
       
        component.set('v.spinner',true);
        var action = component.get("c.getScheduledVisits");
        action.setParams({'beatId': component.get('v.recordId'),
                          'dat': component.get('v.dateSelected'),
                          'recId':dataId,
                          'customerType':customerTypeval,
                         })
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                console.log(result)
                component.set("v.visitsData", response.getReturnValue());
                component.set('v.spinner',false);
                component.set('v.showInfo',true);
            }
        });
        $A.enqueueAction(action);
    },
    close:function(component, event, helper){
        component.set('v.showInfo',false);
    },
    nextClick:function(component, event, helper){
        var selectedList = component.get('v.selectedList');
        var typ = component.get('v.selectType');
        var drs = component.get('v.LeadDatab');
        var ccs = component.get('v.DealerDatab');
        var head = component.get('v.DistributorDatab');
        var Modren = component.get('v.ModernTradeData'); 
       
        if (selectedList.length > 0) {
            var sel = [];
            var sel2 = [];
            var sel3 = [];
            var sel4 = [];
            
            for(var i=0;i<drs.length;i++){
                if (selectedList.includes(drs[i].recId)) {
                    sel.push(drs[i]);
                }
            }
            component.set('v.PreviewListLead',sel); 
            
            for(var i=0;i<ccs.length;i++){
                if (selectedList.includes(ccs[i].recId)) {
                    sel2.push(ccs[i]);
                }
            }
            component.set('v.PreviewListDealer',sel2); 
            
            for(var i=0;i<head.length;i++){
                if (selectedList.includes(head[i].recId)) {
                    sel3.push(head[i]);
                }
            }
            component.set('v.PreviewListDis',sel3);
            
            for(var i=0;i<Modren.length;i++){
                if (selectedList.includes(Modren[i].recId)) {
                    sel4.push(Modren[i]);
                }
            }
            component.set('v.PreviewListModren',sel4); 
             
            if(sel.length > 0) 
                component.set('v.showAcc',true);
            if(sel2.length > 0)
                component.set('v.showCCs',true);
            if(sel3.length > 0)
                component.set('v.showHead',true);
            if(sel4.length > 0)
                component.set('v.showModren',true);
            
            component.set('v.showFields',false);
            component.set('v.showData',false);
            component.set('v.showPreview',true);
        }
        component.set('v.selected',false);
    },
    saveVisits: function(component, event, helper){
        if(component.get('v.daySelected') == ""){
            helper.showToast('Please select Day','error');
            
        }
        component.set("v.Saving",true);
        var action = component.get("c.createBeatPlans");
        action.setParams({
            'beatId': component.get('v.recordId'),
            'dat': component.get('v.dateSelected'),
            'Leads': component.get('v.PreviewListLead'),
            'Dealers':component.get('v.PreviewListDealer'),
            'Distributors': component.get('v.PreviewListDis'),
            'ModrenTrade': component.get('v.PreviewListModren'),
            'deleteIds': component.get('v.deleteList'),
            'OwnerId':component.get('v.userId'),
        })
        action.setCallback(this, function(response) { 
            var state = response.getState();
            if (state === "SUCCESS") { 
                component.set("v.Saving",false);
                helper.showToast('Visit Plan added Successfully','success');
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": component.get('v.recordId'),
                    "slideDevName": "detail"
                });
                navEvt.fire();
                $A.get('e.force:refreshView').fire();
            }
            else if (response.getState() === "ERROR") {
                var errors = response.getError();
                //alert(JSON.stringify(errors));
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                }
            }
        });
        $A.enqueueAction(action);
    },
    closePopup : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        $A.get('e.force:refreshView').fire();
    },
    Back: function (component, event, helper) {
        component.set("v.showPreview", false);
        component.set("v.showFields", true);
        component.set("v.showData", true);
        component.set('v.selected',true);
    },
    remove: function (component, event, helper){
        //alert('yes');
        var targetVal = event.currentTarget;
        var index = event.currentTarget.dataset.record;
        var recId = targetVal.dataset.value;
        var PreviewListLead = component.get('v.PreviewListLead');
        var PreviewListCC = component.get('v.PreviewListDealer');
        var PreviewListDis = component.get('v.PreviewListDis');
        var PreviewListModren = component.get('v.PreviewListModren');
        
        var selectedList = component.get('v.selectedList');
        var deleteList = component.get('v.deleteList');
        var recIndex = selectedList.indexOf(recId); 
        if (recIndex > -1) {
            selectedList.splice(recIndex, 1); 
        }
        component.set('v.selectedList', selectedList);
        component.set('v.selectedItems', selectedList.length);
        
        //==================Removing lead from  Preview==============
        var removeIndex = -1;
        for (var i = 0; i < PreviewListLead.length; i++) {
            if (PreviewListLead[i].recId === recId) {
                removeIndex = i;
                PreviewListLead[i].isSelected=false;
                if(PreviewListLead[i].visitId != undefined){
                    deleteList.push(PreviewListLead[i].visitId);
                }
                break;
            }
        }       
        if (removeIndex > -1) {
            PreviewListLead.splice(removeIndex, 1);
        }
        component.set("v.PreviewListLead", PreviewListLead);
        //==================Removing Dealer from Preview========
        var removeIndex2 = -1;
        for (var i = 0; i < PreviewListCC.length; i++) {
            if (PreviewListCC[i].recId === recId) {
                removeIndex2 = i;
                PreviewListCC[i].isSelected=false;
                //  alert(PreviewListCC[i].visitId)
                if(PreviewListCC[i].visitId != undefined){
                    deleteList.push(PreviewListCC[i].visitId);
                }
                break;
            }
        }
        if (removeIndex2 > -1) {
            PreviewListCC.splice(removeIndex2, 1);
        }
        component.set("v.PreviewListDealer", PreviewListCC);
        //====================Removing distributor from Preview=======
        var removeIndex3 = -1;
        for (var i = 0; i < PreviewListDis.length; i++) {
            if (PreviewListDis[i].recId === recId) {
                removeIndex3 = i;
                PreviewListDis[i].isSelected=false;
                //  alert(PreviewListCC[i].visitId)
                if(PreviewListDis[i].visitId != undefined){
                    deleteList.push(PreviewListDis[i].visitId);
                }
                break;
            }
        }
        if (removeIndex3 > -1) {
            PreviewListDis.splice(removeIndex3, 1);
        }
        component.set("v.PreviewListDis", PreviewListDis);
        //====================Removing ModrenTrade from Preview=======
        var removeIndex4 = -1;
        for (var i = 0; i < PreviewListModren.length; i++) {
            if (PreviewListModren[i].recId === recId) {
                removeIndex4 = i;
                PreviewListModren[i].isSelected=false;
                //  alert(PreviewListCC[i].visitId)
                if(PreviewListModren[i].visitId != undefined){
                    deleteList.push(PreviewListModren[i].visitId);
                }
                break;
            }
        }
        if (removeIndex4 > -1) {
            PreviewListModren.splice(removeIndex4, 1);
        }
        component.set("v.PreviewListModren", PreviewListModren);
        
    },
    searchRecords: function (component, event) {
        var typ = component.get('v.selectType');
        var searchtext = component.get('v.searchReco').toLowerCase();
        
        //alert(JSON.stringify(component.get('v.LeadDatab')));
        var stlist = [];
        if (typ === 'Lead') {
            stlist = component.get('v.LeadDatabc');
        } else if (typ === 'Dealer') {
            stlist = component.get('v.DealerDatabc');
        }else if (typ === 'Distributor') {
            stlist = component.get('v.DistributorDatabc');
        }else if (typ === 'Modern Trade') {
            stlist = component.get('v.ModernTradeDatac');
        }
        
        
        var searchRes = stlist.filter(function (record) {
            return (
                (record.Name && typeof record.Name === 'string' && record.Name.toLowerCase().includes(searchtext)) ||
                (record.city && typeof record.city === 'string' && record.city.toLowerCase().includes(searchtext))
            );
        });
        if (searchtext !== '') {
            if (typ === 'Lead') {
                component.set('v.LeadData', searchRes);
            } else if (typ === 'Dealer') {
                component.set('v.DealerData', searchRes);
            }
            else if (typ === 'Distributor') {
                component.set('v.DistributorData', searchRes);
            }
            else if (typ === 'Modern Trade') {
                component.set('v.ModernTradeData', searchRes);
            }
                    
        }
        else {
            if (typ === 'Lead') {
                component.set('v.LeadData', stlist);
            } 
            else if (typ === 'Dealer') {
                component.set('v.DealerData', stlist);
            }
         	else if (typ === 'Distributor') {
                    component.set('v.DistributorData', stlist);
            }     
            else if (typ === 'Modern Trade') {
                    component.set('v.ModernTradeData', stlist);
            } 
        }
        
    },  
    selectRoute:function(component, event, helper){
        var selectedValue = component.get("v.SelectedRoute");
        console.log(selectedValue);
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
    },
    searchRouteVal: function(component, event, helper) {
        var routes = component.get('v.allroutes');
        var searchText = component.get('v.searchRoute');
        var matchRoutes = [];
        
        if (searchText != '') {
            for (var i = 0; i < routes.length; i++) {
                if (routes[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) !== -1) {
                    if (matchRoutes.length < 50) {
                        matchRoutes.push(routes[i]);
                    } else {
                        break;
                    }
                }
            }
            
            if (matchRoutes.length > 0) {
                component.set('v.matchRoutes', matchRoutes);
            }
        } else {
            component.set('v.matchRoutes', []);
        }
        
    },
    updateRoute: function(component, event, helper) {
        component.set('v.allroutes.Name', event.currentTarget.dataset.id);
        var selectedRouteId = component.get('v.allroutes.Name');
        var routes = component.get('v.matchRoutes');
        
        for (var i = 0; i < routes.length; i++) {
            if (routes[i].Id === selectedRouteId) {
                component.set('v.searchRoute', routes[i].Name);
                break;
            }
        }
        
        component.set('v.matchRoutes', []);
        helper.getRoutesMasterList(component,event, helper); 
    }
})