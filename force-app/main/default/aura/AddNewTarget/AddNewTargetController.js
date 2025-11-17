({
    doInit: function(component, event, helper) {
        
        // Load records created in the current month
        helper.getUser(component,event,helper);
        helper.getPeriodList(component, event, helper);
        //   helper.loadRecords(component,event,helper);
        helper.loadExisRecords(component,event,helper);
        
        
        
    },
    periodHandler: function(component, event, helper) {
        helper.loadRecords(component,event,helper);
    },
    
    cloneHandler: function(component, event, helper) {
        var cl=component.get("v.clonePeriod");
        if(cl!='' && cl!=undefined ){
            component.set("v.cloneVar",true);
            
        }
        else{
            component.set("v.cloneVar",false); 
             component.set("v.clone", []);
        }
        var action = component.get("c.getTargetItems");
        action.setParams({'period':component.get('v.clonePeriod')});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //       component.set("v.clone", response.getReturnValue());
                console.log( response.getReturnValue());
                var res=response.getReturnValue();
                component.set("v.clone",[]); 
                var TargetItem=[]; 
                if(res.TItemList!=undefined){
                    component.set("v.clone",res.TItemList);
                    TargetItem=res.TItemList;
                }
                var LogicLis=res.LogicList;
                
                for (var i = 0; i < LogicLis.length; i++) {
                    TargetItem.push({
                        'sobjectType': 'Target_Item__c',
                        'Logic_Name__c': LogicLis[i].Name,
                        'Target_Logic__c': LogicLis[i].Id,
                        'Target_Value__c': ''
                    });
                    
                }
                
                component.set("v.clone",TargetItem);
                
            } else {
                console.error("Error loading records: " + state);
            }
        });
        $A.enqueueAction(action);  
        
    },
    handleInputChange: function(component, event, helper) {
        // Handle changes to the Credit Balance field
        var recordId = event.getSource().get("v.auraId");
        var value = event.getSource().get("v.value");
        
        // Store the changes in a list
        helper.updateEditedRecords(component, recordId, value);
    },
    
    saveChanges: function(component, event, helper) {
        // Save the changes to the server
        helper.saveEditedRecords(component);
    },
    save: function(component, event, helper) {
        var cl= component.get("v.cloneVar");
        var newRecords;
        if(cl== true){
            newRecords = component.get("v.clone"); 
            var TargetItem=[];
            component.set("v.tItems", []);
            for (var i = 0; i < newRecords.length; i++) {
                //   alert('out '+newRecords[i].Id);
                if(newRecords[i].Target_Value__c>0 && newRecords[i].Target_Value__c!=undefined){
                    TargetItem.push({
                        'sobjectType': 'Target_Item__c',
                        'Target_Logic__c': newRecords[i].Target_Logic__c,
                        'Target_Value__c': newRecords[i].Target_Value__c
                    });
                }
            }
            
            
        }
        else{     
            newRecords = component.get("v.opli");
            
            console.log('82 newRecords '+JSON.stringify(newRecords));
            var TargetItem=[];
            component.set("v.tItems", []);
            for (var i = 0; i < newRecords.length; i++) {
                //   alert('out '+newRecords[i].Id);
                if(newRecords[i].Target_Value__c>0 && newRecords[i].Target_Value__c!=undefined){
                    TargetItem.push({
                        'sobjectType': 'Target_Item__c',
                        'Id':newRecords[i].Id,
                        'Target_Logic__c': newRecords[i].Target_Logic__c,
                        'Target_Value__c': newRecords[i].Target_Value__c
                    });
                }
            }
        }
        component.set("v.tItems",TargetItem);
        console.log('97 newRecords '+JSON.stringify(newRecords));   
                helper.saveEditedRecords(component);
        
    },
    cancel: function(component, event, helper) {
        
        var navigateEvent = $A.get("e.force:navigateToComponent");
        navigateEvent.setParams({
            componentDef: "c:TargetVsActualComponent"
            
        });
        navigateEvent.fire();
    },
    removeNewObject:function(component, event, helper) {
        var tList = component.get("v.clone");
        var target = event.currentTarget;
        var dataIndex = target.dataset.index;
        tList.splice(dataIndex, 1);
        component.set("v.clone", tList);
        
        
    }
    
})