({
    doInit : function(component, event, helper) {
        component.set('v.Expense',{'Expense_From_Date__c':'',
                                   'Expense_To_Date__c':'',
                                   'TA_Amount__c':0.00 ,
                                   'DA_Amount__c':0.00,
                                   'others_Amount__c':0.00,
                                   'Total_Expense_Amount__c':0.00,
                                   'Approval_Status__c':'Not Submitted',
                                   'Comments__c':''})
        var recordId = component.get('v.recordId');
       
        var today = new Date();
        var currentMonth = today.getMonth();
        var currentYear = today.getFullYear();
        var maxDate = new Date(currentYear, currentMonth, 17);
        
        // Format the date in 'YYYY-MM-DD' format
        var formattedMaxDate = maxDate.toISOString().split('T')[0];
        
        // Set the min & Max attribute
        component.set("v.startDateMax", formattedMaxDate);
        
        helper.getdates(component,event,helper); 
        //helper.getPricePerKM(component, event);
        
        if(recordId != undefined && recordId != null){
            component.set('v.newExpense',false);
            component.set('v.disableStartDate',true);
            helper.getDetails(component,event,helper);
        }
        else{
            component.set('v.newExpense',true);
            helper.addExpenseRecord(component, event,helper,-1);
        }
        var action1 = component.get("c.getTypes");
        action1.setCallback(this, function (response) {
            var state = response.getState();
            if (state == "SUCCESS") {
                var db = response.getReturnValue();
                component.set('v.expTypes', db.ExpTypes);
                component.set('v.ModTrans', db.ModOfTrans);
                component.set('v.AllowanceTypes', db.AllwTypes);
                component.set('v.StayType', db.StayType);
            }
        });
        $A.enqueueAction(action1);
        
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
    /**to validate Start Date**/
    ValidateDate:function (component, event, helper) {
        var selectedDate = component.get('v.Expense.Expense_From_Date__c');
        var newValue = event.getParam('value'); // v.Expense.Expense_From_Date__c
        var dateObject = new Date(newValue);
        var dayOfMonth = dateObject.getDate();
        var month = dateObject.getMonth();
        var year = dateObject.getFullYear();        
        var PreviousOrgDate = component.get('v.OrgFrmDate'); 
        window.scroll(0,0);
        component.set("v.spinner", true);
        var currentDate = new Date();
        var currentMonth = currentDate.getMonth();
        var currentYear = currentDate.getFullYear();
        if(month === currentMonth && year === currentYear && dayOfMonth == 1)
        {
            
            if(PreviousOrgDate != selectedDate){
            var action=component.get("c.checkExist");
            action.setParams({
                'start' :dateObject,
            });
            action.setCallback(this,function(response){
                if(response.getState() == "SUCCESS"){
                    var result = response.getReturnValue();
                    
                    if(result.RecordExistedOrnot)
                    {
                        component.set('v.Expense.Expense_From_Date__c', '');
                        component.set('v.Expense.Expense_To_Date__c', '');
                        helper.showToast("Already a Record has been created for the Selected Date", "error");
                        component.set("v.spinner", false);
                    }
                    else{
                        var lastDayOfMonth = new Date(year, month + 1, 1);
                        var formattedDate = lastDayOfMonth.toISOString().split('T')[0];
                        component.set('v.Expense.Expense_To_Date__c', formattedDate);
                        component.set('v.DailyLogs', result.dailyLogList);
                        component.set("v.spinner", false);
                    }
                }
            });
            $A.enqueueAction(action);
        } 
        }
        else
        {
            component.set("v.spinner", false);
            component.set('v.Expense.Expense_From_Date__c', '');
            component.set('v.Expense.Expense_To_Date__c', '');
            helper.showToast("Please choose the 1st of the current month", "error");
        }
    },
    
    /**To validate Day expense Date**/
    ValidateLog1: function (component, event, helper) {
        var expDate = component.get('v.Expense.Expense_From_Date__c');
        var index = event.getSource().get("v.title");
        var expItems = component.get('v.expItems');
        var expenseDate = expItems[index].Expense_Date__c;
        var BackDatedEntry = component.get('v.BackDatedEntry');
        expItems[index].Allowance_Type__c = '';
        expItems[index].Amount__c = null;
        if(expDate=='' ||expDate==null || expDate==undefined)
        {
            helper.showToast("Please select the expense start date before choosing the expense date", "info");
            expItems[index].Expense_Date__c = '';
        }
        else
        {
          
            
            if (BackDatedEntry == null || BackDatedEntry == undefined) {
                BackDatedEntry = 1;
            }
            //alert(BackDatedEntry);
            var dialogList = component.get('v.DailyLogs');
            var matchedDialog = null;
            for (var i = 0; i < dialogList.length; i++) {
                if (dialogList[i].LogDate__c == expenseDate) {
                    matchedDialog = dialogList[i];
                    break;
                }
            }
            
            if (matchedDialog) {
                var XDaysAgo = new Date();
                XDaysAgo.setDate(XDaysAgo.getDate() - parseInt(BackDatedEntry));
                
                var expenseDateObject = new Date(expenseDate);
                
                if (expenseDateObject < XDaysAgo) {
                    helper.showToast("You are not Allowed to Add Expense for the Selected Date", "error");
                    expItems[index].Expense_Date__c = '';
                } else {
                    expItems[index].Expense_Type__c = matchedDialog.Visit_Type__c;
                    expItems[index].Vehicle_Used__c = matchedDialog.Vehicle_Used__c;
                    if (matchedDialog.With_Companion__c === 'Yes' && matchedDialog.User__c) {
                        expItems[index].With_Companion__c = matchedDialog.With_Companion__c;
                        expItems[index].Colleague_Name_2__c = matchedDialog.User__r.Name;
                        expItems[index].Colleague_Name__c = matchedDialog.User__c;
                    } else {
                        expItems[index].With_Companion__c = 'No';
                    }
                    
                    expItems[index].Calculated_KM__c = matchedDialog.Today_Day_Travelled_Distance_KM__c!=null && matchedDialog.Today_Day_Travelled_Distance_KM__c!=undefined ? matchedDialog.Today_Day_Travelled_Distance_KM__c : 0 ;
                    
                    
                    
                    
                }
            } else {
                helper.showToast("There is no Log for the Selected Date", "error");
                expItems[index].Expense_Date__c = '';
                expItems[index].Allowance_Type__c = '';
            }
        }
        component.set('v.expItems', expItems);
    },

    closeExpense: function (component, event, helper) {
        
        var navEvent = $A.get("e.force:navigateToList");
        navEvent.setParams({
            "listViewId": component.get('v.listId'),
            "listViewName": null,
            "scope": "Expense__c"
        });
        navEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
    
    gotoRecord : function (component, event, helper) {
        $A.get('e.force:refreshView').fire();
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get('v.Expense.Id'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        
    },
    
       
    dosave : function (component, event, helper) {
        
        
        try{
            if(helper.Validatefields(component, event, helper)){            
                var items = component.get('v.expItems');
                for(var i=0; i<items.length; i++){
               
                    if(items[i].Amount__c == null || items[i].Amount__c == 0 ||  items[i].Amount__c==undefined){
                        items[i].Amount__c = null;
                        if(items[i].Allowance_Type__c == 'TA' && (items[i].Mode_of_transport__c =='Car' || items[i].Mode_of_transport__c =='Bike')){
                            items[i].Total_KM__c = null;
                            helper.showToast("Distance Travelled Cannot be Zero","error");
                        }
                        else{
                          
                            helper.showToast("Amount Cannot be Zero","error");
                        }
                        component.set('v.expItems',items);
                        var field1Cmps = component.find('field1');
                        field1Cmps.forEach(function(inputCmp) {
                            inputCmp.showHelpMessageIfInvalid();
                        });
                        
                        return;
                    }
                }
                helper.createExpense(component, event, helper);
                component.set('v.IsButtondisabled',true);   //Added
            }
            else{
                var field1Cmps = component.find('field1');
                field1Cmps.forEach(function(inputCmp) {
                    inputCmp.showHelpMessageIfInvalid();
                });
            }
        }
        catch(error){
            console.error(error.message);
        }
        
    },
    
    doPrevious: function (component, event, helper) {
        component.set('v.showexpense',true);
        component.set('v.showUpdate',true);
        component.set('v.showUpload',false);
        component.set('v.Isdisabled', false);
        component.set('v.IsButtondisabled',false);   //Added
    },
    
    donext: function (component, event, helper) {
        component.set('v.showUpdate',false);
        component.set('v.showexpense',false);
        component.set('v.showUpload',true);
        component.set('v.Isdisabled', true);
    },
    
    getGrandTotal: function (component, event, helper) {
        helper.getGrandTotal(component, event, helper);
    },
    
    addRow: function(component, event, helper) { 
        var index = event.currentTarget.dataset.record;
        
        index = index == null || index == undefined ? 0 : index;
        helper.addExpenseRecord(component, event, helper,index);
    },
    
    removeRow : function(component, event, helper) {
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        var items= component.get('v.expItems');
       
        
        if( items[index].Amount__c !='' && items[index].Amount__c !=undefined){
            var total = items[index].Amount__c;
            var grandtotal = (component.get('v.GrandTotal')-total);
            component.set('v.GrandTotal',Number(grandtotal));
        }
        if(items[index].Id != null){
            var deleteExpLine = component.get("v.DeleteExpLine") || [];
            deleteExpLine.push(items[index].Id);
            component.set("v.DeleteExpLine", deleteExpLine); 
        }
        
        items.splice(index, 1);
        component.set("v.expItems", items);
        if(items.length < 1){
            helper.addExpenseRecord(component, event, helper,-1);
        }  
        helper.getGrandTotal(component, event, helper);
    },
    StayTypeChange : function(component,event,helper){
        var index =event.getSource().get("v.title");
        var expItems =component.get('v.expItems');
        expItems[index].Amount__c = null;
        
        var WithStayDA =  component.get('v.WithStayDA'); 
        var WithoutStayDA =  component.get('v.WithoutStayDA'); 
        
        if(expItems[index].Stay_Type__c== 'With Stay')
        {
            expItems[index].Amount__c = WithStayDA !=null && WithStayDA!= undefined && WithStayDA!='' ? WithStayDA:0;
        }
        else if(expItems[index].Stay_Type__c== 'Without Stay')
        {
            expItems[index].Amount__c =  WithoutStayDA !=null && WithoutStayDA!= undefined && WithoutStayDA!='' ? WithoutStayDA:0;
        }
    
        component.set('v.expItems',expItems);
        helper.getGrandTotal(component, event, helper);
    },
    
    
    RecalculateAmount: function(component,event,helper){
        var index =event.getSource().get("v.title");
        var expItems =component.get('v.expItems');
        expItems[index].Amount__c =   null;
        expItems[index].Stay_Type__c ='';
        expItems[index].Mode_of_transport__c = '';
        expItems[index].Total_KM__c =null ;
        var ProfileName= component.get('v.ProfileName');
        var OwnerDepartment =  component.get('v.OwnerDepartment'); 
        if(expItems[index].Allowance_Type__c== 'DA' && OwnerDepartment !='Whipping Cream' && (ProfileName =='Area Sales Officer' || ProfileName =='	Area Sales Manager'))
        {
            expItems[index].Amount__c = component.get('v.DAAmount'); 
        }
        else
        {
            expItems[index].Amount__c = null; 
        }
        //For Validation of same Allowance_Type__c
        var count = 0;
        for (var i = 0; i < expItems.length; i++){
            if(expItems[index].Expense_Date__c == expItems[i].Expense_Date__c && expItems[index].Allowance_Type__c == expItems[i].Allowance_Type__c){
                if(expItems[index].Allowance_Type__c =='DA'){
                    count +=1;
                }
            }
        }
        if(count>1){
            expItems[index].Allowance_Type__c = '';
            helper.showToast("DA for the Selected Date is Already Added","error");
        }
        component.set('v.expItems',expItems);
        helper.getGrandTotal(component, event, helper);
    },
    
    calculateAmount : function(component,event,helper){
        var index =event.getSource().get("v.title");
        var ppm = component.get("v.PriceperKM");
        var expItems =component.get('v.expItems'); 
        expItems[index].Amount__c =null ;
        console.log(JSON.stringify(expItems[index]));
        var modeOfTransport = expItems[index].Mode_of_transport__c; 
        var CarPerKm = component.get('v.perKMChargeCar'); 
        var BikePerKm = component.get('v.perKMChargeBike'); 
       
        var SystemCalculatedKm = expItems[index].Calculated_KM__c != null && expItems[index].Calculated_KM__c !='' 
                                expItems[index].Calculated_KM__c !=undefined ?expItems[index].Calculated_KM__c:0;
        var ExpDate=expItems[index].Expense_Date__c;
        var WithAdditonalSystemKM = SystemCalculatedKm+((20*SystemCalculatedKm)/100);
     
        var TotalKmManuallyEntered = 0;
        //For resticting User to enter more than system calculated Km
     
        for (var i = 0; i < expItems.length; i++){
            if(expItems[index].Expense_Date__c == expItems[i].Expense_Date__c && expItems[index].Allowance_Type__c =='TA' && expItems[i].Allowance_Type__c =='TA' &&
             expItems[i].Total_KM__c != undefined && expItems[i].Total_KM__c != null){
        
                TotalKmManuallyEntered =Number(TotalKmManuallyEntered) +  parseFloat(expItems[i].Total_KM__c); 
            }
        }

        if((TotalKmManuallyEntered > WithAdditonalSystemKM) /*&& WithAdditonalSystemKM != 0*/)
        {
                 
            helper.showToast("You can enter up to 20% more than the system-calculated distance for the selected day. \n Please decrease the distance traveled.","info");
            expItems[index].Total_KM__c = null ; 
            expItems[index].Amount__c = 0;
        }
        else
        {
            if(expItems[index].Mode_of_transport__c == ''){
                expItems[index].Total_KM__c =null ;
                expItems[index].Amount__c = null;
            }
            else {
                if(modeOfTransport=='Bike')
                { 
                    expItems[index].Amount__c =   expItems[index].Total_KM__c * BikePerKm;
                }
                else if(modeOfTransport=='Car')
                {
                    expItems[index].Amount__c =   expItems[index].Total_KM__c * CarPerKm;
                }
                
            }
            
        }
        
        //For Validation of same Mode of Transport for same date
        var count = 0;
        for (var i = 0; i < expItems.length; i++){
            if(expItems[index].Expense_Date__c == expItems[i].Expense_Date__c && expItems[index].Allowance_Type__c =='TA' && expItems[i].Allowance_Type__c =='TA'){
                if(expItems[index].Mode_of_transport__c == expItems[i].Mode_of_transport__c && expItems[index].Mode_of_transport__c != ''){
                    count +=1;
                }
            }
        }
        if(count>1){
            var errmgss = 'TA by '+ expItems[index].Mode_of_transport__c + ' for the Selected Date is Already Added';
            helper.showToast(errmgss,"error");
            expItems[index].Mode_of_transport__c = '';
        }
        component.set('v.expItems',expItems);
        helper.getGrandTotal(component, event, helper);
    }
})