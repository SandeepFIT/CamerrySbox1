({
    doInit : function(component, event, helper) {
        var w = window.innerWidth;
        var h = window.innerHeight;
        var fh=parseInt(h)-(parseInt(h)*0.14);
        var fch = parseInt(fh)/5;
        var wch = parseInt(w)/7;
        component.set('v.height',fch+'px');
        component.set('v.width',wch+'px');

        var action=component.get("c.getvisitList");
        action.setParams({'recId': component.get('v.recordId')  })
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var data  = response.getReturnValue();
                component.set('v.visitList',data.visitList);
                component.set('v.approvalStatus',data.beat.Approval_Status__c);
                component.set('v.beat',data.beat);
                component.set('v.skipList',data.skipDays);
            }
        });
        $A.enqueueAction(action); 
    },
    navigateToChild : function(component, event, helper) {
        var target = event.currentTarget;
        var dataIndex = target.dataset.index;
        var record = target.dataset.id ; 
        var daysRecords = component.get('v.visitList');
        component.set('v.dayVisits',daysRecords[dataIndex].Visits__r);
        component.set('v.selectedDate',daysRecords[dataIndex].Date__c);
        
        
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:dayCalender",
            componentAttributes: {
                dayVisits: component.get('v.dayVisits'),
                selectedDate: component.get('v.selectedDate'),
                beatId:component.get('v.recordId')
            }
        });
        evt.fire();
        
    },
    redirectToRecord: function(component, event, helper) {
        var target = event.currentTarget;
        var dataIndex = target.dataset.index;
        var record = target.dataset.id ; 
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": record
        });
        navEvt.fire();
    },
   
    
})