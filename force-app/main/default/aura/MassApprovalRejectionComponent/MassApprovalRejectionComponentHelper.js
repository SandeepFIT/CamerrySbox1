({
    //Method call on load of Lightning Component
    doInitHelper : function(component,event,helper){
        this.arrangeColumns(component,event,helper);
        this.getData(component,event,helper);
    },
    
    //Method to define column names and values
    arrangeColumns : function(component,event,helper){
       if(component.get('v.related')=='Lead__c'){
           component.set('v.columns',[
            {
                label : 'Name',
                fieldName : 'recordId',
                type : 'url',
                typeAttributes : {label:{fieldName:'recordName'},target:'_blank'}
            },
               {
                label : 'Lead Type',
                fieldName : 'LeadType',
                type : 'text',
                sortable : true
            },
             {
                label : 'Lead Preference',
                fieldName : 'LeadPreferance',
                type : 'text',
                sortable : true
            },
               {
                label : 'Contact Number',
                fieldName : 'Mobile',
                type : 'text',
                sortable : true
            },
               {
                label : 'Lead Category',
                fieldName : 'LeadCategory',
                type : 'text',
                sortable : true
            },{
                label : 'State',
                fieldName : 'State',
                type : 'text',
                sortable : true
            },
               {
                label : 'District',
                fieldName : 'District',
                type : 'text',
                sortable : true
            },
               {
                label : 'Route Name',
                fieldName : 'Route',
                type : 'text',
                sortable : true
            },
                           
            {
                label : 'Submitted by',
                fieldName : 'submittedBy',
                type : 'text',
                sortable : true
            },
            {
                label : 'Submitted date',
                fieldName : 'submittedDate',
                type : 'date',
                typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                sortable : true
            },
             {
                label : 'Comments',
                fieldName : 'comments',
                type : 'text',
                sortable : true
            },
        ]); 
       }
       else if(component.get('v.related')=='Expense__c'){
           component.set('v.columns',[
               {
                   label : 'Name',
                   fieldName : 'recordId',
                   type : 'url',
                   typeAttributes : {label:{fieldName:'recordName'},target:'_blank'}
               },
               {
                   label : 'Expense From',
                   fieldName : 'expenseFromDate',
                   type : 'date',
                   typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                   sortable : true
               },
               {
                   label : 'Expense To',
                   fieldName : 'expenseToDate',
                   type : 'date',
                   typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                   sortable : true
               },
               {
                   label : 'TA Amount',
                   fieldName : 'TaAmount',
                   type : 'currency',
                   typeAttributes:{minimumFractionDigits :'2',currencyCode: { fieldName: 'INR'}},
                   sortable : true
               },
               {
                   label : 'DA Amount',
                   fieldName : 'DaAmount',
                   type : 'currency',
                   typeAttributes:{minimumFractionDigits :'2',currencyCode: { fieldName: 'INR'}},
                   sortable : true
               },
               {
                   label : 'Other Amount',
                   fieldName : 'otherAmount',
                   type : 'currency',
                   typeAttributes:{minimumFractionDigits :'2',currencyCode: { fieldName: 'INR'}},
                   sortable : true
               },
               {
                   label : 'Total Expense',
                   fieldName : 'TotalExpense',
                   type : 'currency',
                   typeAttributes:{minimumFractionDigits :'2',currencyCode: { fieldName: 'INR'}},
                   sortable : true
               },
               /*{
                   label : 'Expense Type',
                   fieldName : 'expenseType',
                   type : 'text',
                   typeAttributes:{minimumFractionDigits :'2',currencyCode: { fieldName: 'INR'}},
                   sortable : true
               },*/
             {
                label : 'Expense comments',
                fieldName : 'expenseComments',
                type : 'text',
                sortable : true
            },  
            {
                label : 'Submitted by',
                fieldName : 'submittedBy',
                type : 'text',
                sortable : true
            },
            {
                label : 'Submitted date',
                fieldName : 'submittedDate',
                type : 'date',
                typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                sortable : true
            },
        ]);
       }
       else if(component.get('v.related')=='Beat__c'){
            component.set('v.columns',[
                {
                    label : 'Name',
                    fieldName : 'recordId',
                    type : 'url',
                    typeAttributes : {label:{fieldName:'recordName'},target:'_blank'}
                },
                {
                    label : 'Beat From',
                    fieldName : 'BeatStartDate',
                    type : 'date',
                    typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                    sortable : true
                },
                {
                    label : 'Beat To',
                    fieldName : 'BeatEndDate',
                    type : 'date',
                    typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                    sortable : true
                },
                {
                    label : 'Month',
                    fieldName : 'Month',
                    type : 'text',
                    sortable : true
                },
                {
                    label : 'Year',
                    fieldName : 'Year',
                    type : 'text',
                    sortable : true
                },
                {
                    label : 'Submitted by',
                    fieldName : 'submittedBy',
                    type : 'text',
                    sortable : true
                },
                {
                    label : 'Submitted date',
                    fieldName : 'submittedDate',
                    type : 'date',
                    typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                    sortable : true
                },
                {
                    label : 'Comments',
                    fieldName : 'comments',
                    type : 'text',
                    sortable : true
                },
                
            ]); 
       }
                else if(component.get('v.related')=='Leave__c'){
           component.set('v.columns',[
               {
                   label : 'Name',
                   fieldName : 'recordId',
                   type : 'url',
                   typeAttributes : {label:{fieldName:'recordName'},target:'_blank'}
               },
               {
                   label : 'Leave From',
                   fieldName : 'leaveFromDate',
                   type : 'date',
                   typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                   sortable : true
               },
               {
                   label : 'Leave To',
                   fieldName : 'leaveToDate',
                   type : 'date',
                   typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                   sortable : true
               },
               
             {
                label : 'Leave Type',
                fieldName : 'leaveType',
                type : 'text',
                sortable : true
            }, 
                {
                label : 'Total Days',
                fieldName : 'leaveDays',
                type : 'decimal',
                sortable : true
            },
            {
                label : 'Submitted by',
                fieldName : 'submittedBy',
                type : 'text',
                sortable : true
            },
            {
                label : 'Submitted date',
                fieldName : 'submittedDate',
                type : 'date',
                typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                sortable : true
            },
        ]);
       }
       else{
          component.set('v.columns',[
            {
                label : 'Name',
                fieldName : 'recordId',
                type : 'url',
                typeAttributes : {label:{fieldName:'recordName'},target:'_blank'}
            },
            {
                label : 'Related to',
                fieldName : 'relatedTo',
                type : 'text',
                sortable : true
            },
            {
                label : 'Submitted by',
                fieldName : 'submittedBy',
                type : 'text',
                sortable : true
            },
            {
                label : 'Submitted date',
                fieldName : 'submittedDate',
                type : 'date',
                typeAttributes : {year:"2-digit",month:"short",day:"2-digit"},
                sortable : true
            },
             {
                label : 'Comments',
                fieldName : 'comments',
                type : 'text',
                sortable : true
            },
        ]); 
       }
   },
              
    //Method to fetch data
    getData : function(component,event,helper){
        //show spinner till data is loaded from server
        var spinner = component.find("spinnerId");
        $A.util.toggleClass(spinner, "slds-hide");
        var toastRef = $A.get('e.force:showToast');
        var action = component.get('c.getSubmittedRecords');
        action.setCallback(this,function(response){
            var state = response.getState();
            if(state == 'SUCCESS'){
                var records = response.getReturnValue();
                records.forEach(function(record){
                   record.recordId = '/'+record.recordId;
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
            }
        });
        $A.enqueueAction(action);
    },
    
    //Method to handle sorting of records
    handleSortingOfRows : function(component,event){
        //Set field name and direction of sorting
        var sortedBy = event.getParam('fieldName');
        var sortedDirection = event.getParam('sortDirection');
        component.set('v.sortedBy',sortedBy);
        component.set('v.sortedDirection',sortedDirection);
        
        var records = component.get('v.data');
        console.log(records);
        var direction = sortedDirection == 'asc' ? 1 : -1;
        console.log(direction);
        var fieldValue = function(record){ return record[sortedBy]; }//returns the field value(field used for sorting) for each record
        records.sort(function(record1,record2){
            var fieldValue1 = fieldValue(record1);
            var fieldValue2 = fieldValue(record2);
            return direction * (fieldValue1 > fieldValue2) - (fieldValue2 > fieldValue1);//For asc,return value of -1 sorts the record,1 or 0 keeps the order intact.
        });
        console.log(records);
        component.set('v.data',records);
    },
    
    sortRecords1: function(component, event, helper, sortedBy, sortedDirection) {
        var records = component.get('v.data');
        var direction = sortedDirection === 'asc' ? 1 : -1;
        
        var compareFunction = function(record1, record2) {
            var fieldValue1 = record1[sortedBy];
            var fieldValue2 = record2[sortedBy];
            
            if (fieldValue1 < fieldValue2) {
                return -1 * direction;
            } else if (fieldValue1 > fieldValue2) {
                return 1 * direction;
            } else {
                return 0;
            }
        };
        
        records.sort(compareFunction);
        component.set('v.data', records);
    },

    
    //Method to enable or disable Approve and Reject button
    handleRowSelection : function(component,event,helper){
        //To enable or disable Approve, Reject button based on row selection
        var rowsSelected = event.getParam('selectedRows');
        console.log('rowsSelected '+rowsSelected);
        if(rowsSelected.length > 0){
            component.find('approvalButtonId').set('v.disabled',false);
            component.find('rejectButtonId1').set('v.disabled',false);
        }
        else{
            component.find('approvalButtonId').set('v.disabled',true);
            component.find('rejectButtonId1').set('v.disabled',true);
        }
    },
    
    //Method to Approve or Reject the selected records
    processSelectedRecords : function(component,event,helper,processType){
        //To approve, reject selected records based on 'processType' variable
     //   component.find('approvalButtonId').set('v.disabled',true);
       // component.find('rejectButtonId1').set('v.disabled',true);
		var res=component.get('v.Reason');
        var selectedRows = component.find('approvalRecordsTableId').get('v.selectedRows');
        console.log('selectedRows '+ selectedRows);
        var action = component.get('c.processRecords');//Calling server side method with selected records
        action.setParams({
            lstWorkItemIds : selectedRows,
            processType : processType,
            reason:res
        });
        action.setCallback(this,function(response){
            var state = response.getState();
            var toastRef = $A.get('e.force:showToast');
            if(state == 'SUCCESS'){
                var message = response.getReturnValue();
                if(message.includes('success')){
                    toastRef.setParams({
                        'type' : 'success',
                        'title' : 'Success',
                        'message' : message,
                        'mode' : 'dismissible'
                    });
                }
                else{
                   toastRef.setParams({
                        'type' : 'error',
                        'title' : 'Error',
                        'message' : message,
                        'mode' : 'sticky'
                    });
                }
                toastRef.fire();
                $A.get('e.force:refreshView').fire();
            }
        });
        $A.enqueueAction(action);
    }
})