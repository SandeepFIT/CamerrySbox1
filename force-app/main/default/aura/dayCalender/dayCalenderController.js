({
	doInit : function(component, event, helper) {
        var nowdat =  component.get('v.selectedDate'); 
        var selectedDate = new Date(nowdat);
        var currentDate = new Date();
        selectedDate.setHours(0, 0, 0, 0);
        currentDate.setHours(0, 0, 0, 0);
        if(selectedDate < currentDate) 
        {
            component.set("v.RemovalDel",false);
        }
        else 
        {
             component.set("v.RemovalDel",true);
        }
       // alert(component.get('v.selectedDate'));
        component.set('v.spinner',true);
        var action=component.get("c.getApprovalStatus");
        action.setParams({'recId': component.get('v.beatId'),
                          'selectedDate': component.get('v.selectedDate')})
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var result  = response.getReturnValue();
                component.set('v.approvalStatus',result.EditAccess);
                component.set('v.swapToDateList',result.days);
                component.set('v.swapFromDayRecord',result.swapFromDay);
                var dayVisits = component.get('v.dayVisits');
                var swapAccess = 'SwapAccess';
                for(var i=0; i< dayVisits.length;i++)
                {
                    if(dayVisits[i].Status__c !='Planned')
                    {
                        swapAccess = 'NoSwapAccess';
                        break;
                    }
                }
                component.set('v.swapAccess',swapAccess);
                component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action); 
    },
    goToPreviousPage : function(component, event, helper){
        var recordId = component.get("v.beatId");
        //rt(recordId);
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": recordId
        });
        navEvt.fire();
    },
    gotToRecord : function(component, event, helper){
         
        var target = event.currentTarget;
        var dataIndex = target.dataset.index;
        var record = target.dataset.id ; 
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": record
        });
        navEvt.fire();
     
    },
    deleteAction : function(component, event, helper){
        var stst = component.get('v.approvalStatus');
      
        if(stst == 'Approved' || stst == 'Submitted for Approval'){
            helper.showToast("Cannot Delete Visit as the Beat is "+stst,"Error");
        }
        else{
            var target = event.currentTarget;
        var record = target.dataset.id ; 
        //alert(record);
        var action=component.get("c.deleteVisit");
          action.setParams({'recId': record  })
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var recordId = component.get("v.beatId");
                    //rt(recordId);
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": recordId
                    });
                    navEvt.fire();
                }
            });
            $A.enqueueAction(action);
        }
    },
    changeDate : function(component, event, helper){
        
        var action=component.get("c.getVisits");
          action.setParams({'selectDate': component.get('v.selectedDate'),
                            'beatId':component.get('v.beatId')})
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                   var data  = response.getReturnValue();
                    if(data.length >0)
                    component.set('v.dayVisits',data);
                    else
                       component.set('v.dayVisits',[]); 
                   // alert(JSON.stringify(data));
                     //component.set('v.selectedDate',data.selectedDate);
                     component.set('v.showCalender', true);
                }
            });
            $A.enqueueAction(action);
        
    },
    showSwapDays : function(component, event, helper){
        var swapAccess = component.get('v.swapAccess');
        if(swapAccess == 'NoSwapAccess')
        {
            component.set('v.showSwapDays',false);
            helper.showToast("Some visits are in 'In-progress', 'Completed', or 'Missed' status, and the day cannot be swapped.","error"); 
        }
        else
        {
            component.set('v.showSwapDays',true);
        }
       
    },
    cancelSwapDays : function(component, event, helper){
        component.set('v.showSwapDays',false);
        component.set('v.showMarkMissed',false);
    },
    getSwapToVisits : function(component, event, helper) {
        component.set('v.spinner', true);
        var dayId = component.get("v.swapToDayId");
        
        var action = component.get("c.getVisitsByDayId");
        action.setParams({ dayId: dayId });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var res = response.getReturnValue();
                component.set("v.swapTovisits", res.visitList); 
                component.set("v.swapToDayRecord", res.swapToDay); 
            } else {
                console.error('Error fetching visits:', response.getError());
            }
            component.set('v.spinner', false);
        });
        
        // Enqueue the action
        $A.enqueueAction(action);
    },
    saveSwapDays : function(component, event, helper){
        component.set('v.spinner',true);
        var fromSwapVisits = component.get('v.dayVisits'); 
        var swapFromDayRecord = component.get('v.swapFromDayRecord');
        var fromSwapDayId = swapFromDayRecord.Id;
        var fromSwapDate= swapFromDayRecord.Date__c;
        
        var toSwapVisits = component.get('v.swapTovisits');
        var swapToDayRecord = component.get('v.swapToDayRecord');
        var toSwapDayId = swapToDayRecord.Id;
        var toSwapDate=swapToDayRecord.Date__c;
        
   
        var visits = [];
        
        if(fromSwapVisits.length >0)
        {
            for (var i = 0; i < fromSwapVisits.length; i++) {
                var plannedStartTime = new Date(toSwapDate); 
                plannedStartTime.setHours(9, 0, 0, 0); 
                visits.push({
                    'sobjectType': 'Visit__c',
                    'Id': fromSwapVisits[i].Id,
                    'Day__c':toSwapDayId,
                    'Planned_Start_Time__c':plannedStartTime
                });
            }
            
        }
        if(toSwapVisits.length > 0)
        {
            for (var i = 0; i < toSwapVisits.length; i++) {
                var plannedStartTime = new Date(fromSwapDate); 
                plannedStartTime.setHours(9, 0, 0, 0); 
                visits.push({
                    'sobjectType': 'Visit__c',
                    'Id': toSwapVisits[i].Id,
                    'Day__c':fromSwapDayId,
                    'Planned_Start_Time__c':plannedStartTime
                });
            }
        }
      

        
 

        var action=component.get("c.saveSwapedVisits");
        action.setParams({ visits: visits,
                          fromSwapDayId:fromSwapDayId});
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var data  = response.getReturnValue();
                component.set('v.dayVisits',data);
                component.set('v.showSwapDays',false);
                component.set('v.spinner',false);
                helper.showToast("Days have been swapped successfully.","Success");
                var recordId = component.get("v.beatId");
                //rt(recordId);
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId
                });
                navEvt.fire();
            }
        });
        $A.enqueueAction(action);
        
        
    },
    showMarkMissed : function(component, event, helper){
        component.set('v.showMarkMissed',true);
    },
    saveVisitsAsMissed : function(component, event, helper){
        component.set('v.spinner',true);
        var swapFromDayRecord = component.get('v.swapFromDayRecord');
        var fromSwapDayId = swapFromDayRecord.Id;
        var action=component.get("c.saveVisitsMissed");
        action.setParams({ dayId: fromSwapDayId});
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var data  = response.getReturnValue();
                component.set('v.dayVisits',data);
                component.set('v.showMarkMissed',false);
                component.set('v.spinner',false);
                
                helper.showToast("Visits have been marked as missed successfully.","Success");
                var recordId = component.get("v.beatId");
                //rt(recordId);
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId
                });
                navEvt.fire();
            }
        });
        $A.enqueueAction(action);
    },
    
})