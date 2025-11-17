({
    //Method call on load of Lightning Component
    doInit : function(component,event,helper){
        component.set('v.fromDate',null);
        component.set('v.toDate',null);
        helper.doInitHelper(component,event,helper);
        
        var action1 = component.get("c.getUserList");
        action1.setCallback(this, function(response1) {
            var state1 = response1.getState();
            if (state1 === "SUCCESS") {
                var result1 = response1.getReturnValue();
                component.set('v.users', result1);           
            }
        });
        $A.enqueueAction(action1);   
    },
    
    //Method to handle sorting of records
    handleSortingOfRows : function(component,event,helper){
        helper.handleSortingOfRows(component,event);
    },
    
    //Method to enable or disable Approve and Reject button
    handleRowSelection : function(component,event,helper){
        helper.handleRowSelection(component,event,helper);
    },
    
    //Method to Approve the selected records
    handleApproveAction : function(component,event,helper){
        helper.processSelectedRecords(component,event,helper,'Approve');
    },
    
    //Method to Reject the selected records
    handleReject: function(component,event,helper){
        component.set('v.isModalOpen', true); 
    },
    handleRejectAction : function(component,event,helper){
        if(component.get('v.Reason')!=undefined){
            component.set("v.isModalOpen", false);
            helper.processSelectedRecords(component,event,helper,'Reject');   
        } 
        else{
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":"Error",
                "message":  "Please add Reason"
            });
            toastEvent.fire();
        }
    },
    
    update: function(component,event,helper){
        var spinner = component.find("spinnerId");
        var toastRef = $A.get('e.force:showToast');
        
        component.set('v.data',[]);
        component.set('v.totalData',[]);
        var us=component.get('v.suser');
        var ud=  component.get('v.sdate');
    
        
        var TotalTA = 0;
        var TotalDA = 0;
        var TotalOTH = 0;
        var GrandTotal = 0;
        
               
        var re= component.get('v.related');
        if(re != 'Expense__c' ){
            component.set('v.fromDate',null);
            component.set('v.toDate',null);
        }
        if(re != 'Beat__c')
        {
            component.set('v.StartDate',null);
            component.set('v.EndDate',null);

        }
          if(re != 'Leave__c')
        {
            component.set('v.fromLDate',null);
            component.set('v.toLDate',null);

        }
        if(re != 'Expense__c' && re != 'Beat__c')
        {
            component.set('v.StartDate',null);
            component.set('v.EndDate',null);
            component.set('v.fromDate',null);
            component.set('v.toDate',null);
        }
        
        
        var fd=  component.get('v.fromDate');
        var td=  component.get('v.toDate');
        var sd=  component.get('v.StartDate');
        var ed=  component.get('v.EndDate');
        var ld=  component.get('v.fromLDate');
        var md=  component.get('v.toLDate');
        
        if(re!='' || us!='' || ud!='' || fd !=null|| td!=null || ld !=null|| md!=null ){
            $A.util.toggleClass(spinner, "slds-hide");
            helper.arrangeColumns(component,event,helper);
            var action = component.get('c.getDetailss');
            action.setParams({
                'relate':re,
                'usr':us,
                'sDate':ud,
                'fromDate':fd,
                'toDate' : td,
                'startDate':sd,
                'endDate':ed,
                'lDate':ld,
                'leDate':md
            })
            action.setCallback(this,function(response){
                var state = response.getState();
                if(state == 'SUCCESS'){
                    var records = response.getReturnValue();
                    records.forEach(function(record){
                        record.recordId = '/'+record.recordId;
                        if(re == 'Expense__c'){
                            var TAamt=0;
                            var DAamt=0;
                            var Othamt=0;
                            var GrndTotal=0;
                            if (record.TaAmount !== null && record.TaAmount !== '' && record.TaAmount !== undefined && !isNaN(record.TaAmount)) {
                                TAamt = record.TaAmount;
                            }
                            if(record.DaAmount !== null && record.DaAmount !== '' && record.DaAmount !== undefined && !isNaN(record.DaAmount)){
                                DAamt = record.DaAmount;
                            }
                            if(record.otherAmount !== null && record.otherAmount !== '' && record.otherAmount !== undefined && !isNaN(record.otherAmount) ){
                                Othamt = record.otherAmount;
                            }
                            if(record.TotalExpense !== null && record.TotalExpense !== '' && record.TotalExpense !== undefined && !isNaN(record.TotalExpense)){
                                GrndTotal = record.TotalExpense;
                            }
                            TotalTA += TAamt;
                            TotalDA += DAamt;
                            TotalOTH += Othamt;
                            GrandTotal += GrndTotal;
                        }
                    });
                    $A.util.toggleClass(spinner, "slds-hide");
                    if(records.length == 0){
                        toastRef.setParams({
                            'type' : 'info',
                            'title' : 'info',
                            'message' : 'No records found for approve/reject',
                            'mode' : 'sticky'
                        });
                        toastRef.fire();
                    }
                    component.set('v.data',records);
                    
                    component.set('v.TotalTA',TotalTA.toFixed(2));
                    component.set('v.TotalDA',TotalDA.toFixed(2));
                    component.set('v.TotalOTH',TotalOTH.toFixed(2));
                    component.set('v.GrandTotal',GrandTotal.toFixed(2));
                }
                
            });
            $A.enqueueAction(action);
        }  
        else{
            helper.doInitHelper(component,event,helper);
        }
    },
    
    closeModal: function(component, event, helper) { 
        $A.get('e.force:refreshView').fire(); 
        component.set("v.isModalOpen", false);
    },
    
})