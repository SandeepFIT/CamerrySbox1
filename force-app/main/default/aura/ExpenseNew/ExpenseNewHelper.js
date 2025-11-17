({
    getdates : function(component,event,helper) {
        
        var action=component.get("c.getDates");
        action.setParams({
            'RecordId' :component.get('v.recordId'),
        });
        action.setCallback(this,function(response){
            if(response.getState() == "SUCCESS"){
                var databox = response.getReturnValue();
                if(component.get('v.yesterdayExp') ==true){
                    component.set('v.Expense.Expense_Date__c',databox.yersterdaydate);
                }else{
                    component.set('v.Expense.Expense_Date__c',databox.Todaydate);
                }
                component.set('v.mindate',databox.twodaydate);
                component.set('v.listId',databox.listId);
                component.set('v.inprogress',databox.inprogressCount);
                component.set('v.planned',databox.plannedCount);
                component.set('v.ProfileName',databox.ProfileName);
                component.set('v.BackDatedEntry',databox.BackDatedEntry);
                component.set("v.perKMChargeBike", databox.PriceMaster.KM_Charge__c);
                component.set("v.perKMChargeCar", databox.PriceMaster.KM_Charge_Car__c);
                component.set("v.DAAmount", databox.DAMaster.DA_Amount__c);
                component.set("v.WithoutStayDA", databox.DAMaster.Whipping_Cream_Without_Stay__c != null &&
                                                 databox.DAMaster.Whipping_Cream_Without_Stay__c != undefined && 
                                                 databox.DAMaster.Whipping_Cream_Without_Stay__c != '' ?
                                                 databox.DAMaster.Whipping_Cream_Without_Stay__c :0
                              );
                component.set("v.WithStayDA", databox.DAMaster.Whipping_Cream_With_Stay__c != null &&
                                              databox.DAMaster.Whipping_Cream_With_Stay__c != undefined && 
                                              databox.DAMaster.Whipping_Cream_With_Stay__c != '' ?
                                              databox.DAMaster.Whipping_Cream_With_Stay__c :0);
                component.set("v.OwnerDepartment", databox.OwnerDepartment);
                               
                var userId = $A.get("$SObjectType.CurrentUser.Id");
                component.set('v.currentUserID', userId);
                
                if(databox.ApprovedId != null && databox.ApprovedId != undefined)
                {
                    component.set('v.Expense.Approver__c', databox.ApprovedId);
                    component.set('v.Approver', databox.ApprovedId); 
                }
            }
        });
        $A.enqueueAction(action);		
    },
  
    
    getDetails: function(component,event,helper) {
        var action=component.get("c.getExpenses");
        action.setParams({
            'expId' :component.get('v.recordId'),
        });
        action.setCallback(this,function(response){
            if(response.getState() == "SUCCESS"){
                var res = response.getReturnValue();
                component.set("v.OwnerDepartment", res.OwnerDepartment);
                component.set('v.expItems',res.ExlineItems);
                //alert(JSON.stringify(res.ExlineItems));
                component.set('v.DailyLogs', res.dailyLogList);
                //alert(JSON.stringify(res.dailyLogList));
                //Calculate Grand total
                var grandtotal = 0;
                for (var i = 0; i < res.ExlineItems.length; i++) {
                    if (res.ExlineItems[i].Amount__c != '') {
                        grandtotal = Number(grandtotal) + Number(res.ExlineItems[i].Amount__c);
                    }
                }
                component.set('v.GrandTotal',grandtotal);
                component.set('v.OrgFrmDate',res.ExlineItems[0].Expense__r.Expense_From_Date__c);
            }
        });
        $A.enqueueAction(action);
    },
    
    Validatefields : function(component,event,helper) {
        var isAllValid = true;
        var EXPLineItemList = component.get("v.expItems");
        var OwnerDepartment = component.get("v.OwnerDepartment");
        var ProfileName= component.get('v.ProfileName');
        //Added start
        var EXP = component.get("v.Expense");
        if(EXP.Expense_From_Date__c == '' || EXP.Expense_From_Date__c == null || EXP.Expense_To_Date__c == '' || EXP.Expense_To_Date__c == null ){
            isAllValid = false;  
            var field1Cmps = component.find('field1');
            field1Cmps.forEach(function(inputCmp) {
                inputCmp.showHelpMessageIfInvalid();
            });
            return isAllValid;
        }
       
        
        for (var i = 0; i < EXPLineItemList.length; i++) {
            if (EXPLineItemList[i].Expense_Date__c == '') {
                isAllValid = false;  
                var mgs = 'Please select an Expense Date for the Expense Item  '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
            if (EXPLineItemList[i].City__c == '' ) {
                isAllValid = false;  
                var mgs = 'Please enter the From location for Expense Item  '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
            if ( EXPLineItemList[i].Allowance_Type__c == '' ) {
                isAllValid = false;  
                var mgs = 'Please select the Allowance Type for the Expense Item '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
         
            if(EXPLineItemList[i].Allowance_Type__c == 'TA' && (EXPLineItemList[i].Mode_of_transport__c == '' || EXPLineItemList[i].Mode_of_transport__c == undefined)){
                isAllValid = false;   
                var mgs = 'Please select the mode of transport for Expense Item '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
            if(EXPLineItemList[i].Allowance_Type__c =='DA' && (OwnerDepartment =='Whipping Cream' ||
               (ProfileName !='Area Sales Officer' && ProfileName !='Area Sales Manager'))
               && (EXPLineItemList[i].Stay_Type__c == '' || EXPLineItemList[i].Stay_Type__c == undefined))
            {
                isAllValid = false;   
                var mgs = 'Please select the stay type for the Expense Item '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
            if ( EXPLineItemList[i].Amount__c == null) {
                isAllValid = false;  
                var mgs = 'Please enter the amount for the Expense Item '+ (i+1);
                helper.showToast(mgs,"error");
                return isAllValid;
            }
        }
        return isAllValid;
    },
    
    createExpense : function(component,event,helper) {
        window.scroll(0,0);
        component.set("v.spinner", true);
        var action=component.get("c.insertExpense");
        action.setParams({
            'expense' :component.get('v.Expense'),
            'items':component.get('v.expItems'),
            'delitems':component.get('v.DeleteExpLine'),
        });
        action.setCallback(this,function(response){
            if(response.getState() == "SUCCESS"){
                component.set("v.spinner", false);
                var Rdb = response.getReturnValue();
                component.set('v.Expense',Rdb.Exps);
                component.set('v.expItems',Rdb.ExpLis);
                
                component.set('v.currentsetp',"2");
                if( component.get('v.showUpdate')!=true){
                    component.set('v.showexpense',false);
                    helper.showToast("Expense Created Successfully \n Please upload bills","Success");
                }
                if( component.get('v.showUpdate')==true){
                    component.set('v.showUpdate',false);
                    component.set('v.showexpense',false);
                    helper.showToast("Expense Updated Successfully \n Please upload bills","Success");
                }
                component.set('v.showUpload',true);
                component.set('v.Isdisabled', true);
            }
        });
        $A.enqueueAction(action);		
        
    },
     
    addExpenseRecord: function(component, event, helper,index) {
        var items = component.get('v.expItems');
        if(index == -1)
        {
            items.push({
                'sObjectType': 'Expense_Line_Item__c',
                'Expense_Date__c':'',
                'Expense_Type__c':'',
                'With_Companion__c':'',
                'Colleague_Name__c':'',
                'Colleague_Name_2__c':'',
                'Allowance_Type__c':'',
                'Area_Name__c': '',
                'City__c': '',
                'Description__c': '',
                'Stay_Type__c':'',
                'Mode_of_transport__c':'',
                'Total_KM__c':null,
                'Amount__c':null,
                'Calculated_KM__c':null,
                'AddtionalKMWith20__c':0,
                'Id': null,
            });
        }
        else
        {
            
            var Area = items[index].Area_Name__c == null || items[index].Area_Name__c == undefined ? '' : items[index].Area_Name__c;
            var City = items[index].City__c == null || items[index].City__c == undefined ? '' :  items[index].City__c;
            
            items.push({
                'sObjectType': 'Expense_Line_Item__c',
                'Expense_Date__c':'',
                'Expense_Type__c':'',
                'With_Companion__c':'',
                'Colleague_Name__c':'',
                'Colleague_Name_2__c':'',
                'Allowance_Type__c':'',
                'Area_Name__c': Area,
                'City__c': City,
                'Description__c': '',
                'Stay_Type__c':'',
                'Mode_of_transport__c':'',
                'Total_KM__c':null,
                'Amount__c':null,
                'Calculated_KM__c':null,
                'AddtionalKMWith20__c':0,
                'Id': null,
            });
             
        }
        component.set("v.expItems", items);
    },
    
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message
        });
        toastEvent.fire();
    },
    
    getGrandTotal : function (component,event,helper){
        var index = event.currentTarget.dataset.record;
        var items = component.get('v.expItems');
        
        console.log(JSON.stringify(items))
        
        var grandtotal = 0;
        var TAamt = 0;
        var DAamt = 0;
        var Otamt = 0;
        
        for (var i = 0; i < items.length; i++) {
            if(items[i].Amount__c != ''){
                grandtotal = Number(grandtotal) + Number(items[i].Amount__c);
                
                if(items[i].Allowance_Type__c == 'TA'){
                    TAamt = Number(TAamt) + Number(items[i].Amount__c);
                }
                else if(items[i].Allowance_Type__c == 'DA'){
                    DAamt = Number(DAamt) + Number(items[i].Amount__c);
                }
                else if(items[i].Allowance_Type__c == 'Other'){
                    Otamt = Number(Otamt) + Number(items[i].Amount__c);
                }
            }
        }
        component.set('v.GrandTotal', Number(grandtotal));
        component.set('v.Expense.Total_Expense_Amount__c', Number(grandtotal));
        component.set('v.Expense.TA_Amount__c', Number(TAamt));
        component.set('v.Expense.DA_Amount__c', Number(DAamt));
        component.set('v.Expense.others_Amount__c', Number(Otamt));
    }
})