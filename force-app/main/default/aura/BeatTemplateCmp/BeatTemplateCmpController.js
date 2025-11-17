({
    doInit : function(component, event, helper) {
        var today = new Date();
        component.set("v.dateSelected", today);
        component.set('v.dateSelected','');
        var ipo = $A.get("$Browser.isIPhone");
        var andro = $A.get("$Browser.isAndroid");
        component.set('v.isAndroid',andro);
        component.set('v.isIphone',ipo);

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
        
        var recordId = component.get('v.recordId');
        if(recordId != null && recordId != '' && recordId != undefined)
        {
            component.set('v.spinner',true);
            var action = component.get("c.getBeatRecords");
            action.setParams({'recordId': recordId})
                              action.setCallback(this, function(response) {
                              var state = response.getState();
                              if (state === "SUCCESS") {
                              var result = response.getReturnValue();
                              component.set('v.TemplateName', result.Name);
                              
                              component.set('v.spinner',false);
                             }
                             });
            $A.enqueueAction(action);
        }
        
   
  
    },  
 
    handleTouchMove: function(component, event, helper) {
        event.stopPropagation();
    },
    /**When Day Selected **/
    getDayData: function (component, event, helper) {
        component.set('v.SelectedRoute','');
        component.set('v.selectType','');
        helper.getDayMasterList(component,event, helper); 
        component.set('v.showData', true);
    },
    CancelNo: function (component,event,helper)
    {
        component.set("v.ShowCancel",false);
    },
    CancelYes: function (component,event,helper){
        component.set("v.ShowCancel",false);
        component.set('v.SelectedRoute','');
        component.set('v.selectType','');
        helper.getDayMasterList(component,event, helper); 
        component.set('v.showData', true);
    },
    /**When Customer Type Selected **/
    getData: function (component, event, helper) {
        component.set('v.SelectedRoute','');
        component.set('v.searchReco','');
        helper.getRoutesMasterList(component,event, helper); 
        component.set('v.showData', true);
    },
    searchRoute: function(component, event, helper) {
        helper.getRoutesMasterList(component,helper,event);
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
                (record.name && typeof record.name === 'string' && record.name.toLowerCase().includes(searchtext)) ||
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
    addtoList :function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var dataId = event.currentTarget.dataset.value;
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
            if(drs[index].Id!=undefined && drs[index].Id!=null){
                deleteList.push(drs[index].Id);
            }
            drs[index].isSelected=false;
        }
        if(selType == 'Dealer'){
            if(ccs[index].Id!=undefined && ccs[index].Id!=null){
                deleteList.push(ccs[index].Id);
            }
            ccs[index].isSelected=false;
        }
        if(selType == 'Distributor'){
            if(Head[index].Id!=undefined && Head[index].Id!=null){
                deleteList.push(Head[index].Id);
            }
            Head[index].isSelected=false;
        }  
        if(selType == 'Modern Trade'){
            if(Modren[index].Id!=undefined && Modren[index].Id!=null){
                deleteList.push(Modren[index].Id);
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
    nextClick:function(component, event, helper){
        var selectedList = component.get('v.selectedList');
        var typ = component.get('v.selectType');
        var drs = component.get('v.LeadDatab');
        var ccs = component.get('v.DealerDatab');
        var head = component.get('v.DistributorDatab');
        var Modren = component.get('v.ModernTradeDatab'); 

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
        var templateName = component.get('v.TemplateName');
        if(templateName.trim() == '' || templateName== undefined || templateName== null)
        {
            helper.showToast('Please enter template name','error'); 
            return;
        }
        else if(component.get('v.Day') == "")
        {
            helper.showToast('Please select Day','error'); 
            return;
        }
        var BeatTemplateId = component.get('v.recordId');
        var beatTemplateRecord = {
            'sobjectType': 'Beat_Template__c',
            'Id': BeatTemplateId != null &&  BeatTemplateId != undefined && BeatTemplateId != '' ? BeatTemplateId: null,
            'Active__c': component.get('v.Active'),
            'Name': component.get('v.TemplateName'),
        };

        
        
        component.set("v.spinner",true);
        component.set("v.Saving",true);
        var action = component.get("c.createBeatPlans");
        action.setParams({
            'BeatTemplateRecord':beatTemplateRecord,
            'Leads': component.get('v.PreviewListLead'),
            'Dealers':component.get('v.PreviewListDealer'),
            'Distributors': component.get('v.PreviewListDis'),
            'ModrenTrade': component.get('v.PreviewListModren'),
            'deleteIds': component.get('v.deleteList')
        })
        action.setCallback(this, function(response) { 
            var state = response.getState();
            if (state === "SUCCESS") { 
                var beatTemplateId = response.getReturnValue();
                component.set("v.Saving",false);
                component.set("v.spinner",false);
                if(beatTemplateId == 'Beat template Existed')
                {
                    helper.showToast('Beat Template already exists with the same name.','error');
                }
                else
                {
                    helper.showToast('Beat Template created Successfully','success');
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": beatTemplateId,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    $A.get('e.force:refreshView').fire();
                }
          
            }
            else if (response.getState() === "ERROR") {
                var errors = response.getError();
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
                if(PreviewListLead[i].Id != undefined && PreviewListLead[i].Id != null){
                    deleteList.push(PreviewListLead[i].Id);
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
                if(PreviewListCC[i].Id != undefined && PreviewListCC[i].Id != null){
                    deleteList.push(PreviewListCC[i].Id);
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
                if(PreviewListDis[i].Id != undefined && PreviewListDis[i].Id != null){
                    deleteList.push(PreviewListDis[i].Id);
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
                if(PreviewListModren[i].Id != undefined && PreviewListModren[i].Id != null){
                    deleteList.push(PreviewListModren[i].Id);
                }
                break;
            }
        }
        if (removeIndex4 > -1) {
            PreviewListModren.splice(removeIndex4, 1);
        }
        component.set("v.PreviewListModren", PreviewListModren);
        
    },

})