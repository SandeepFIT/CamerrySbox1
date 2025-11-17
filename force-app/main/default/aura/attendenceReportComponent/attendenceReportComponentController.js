({	
    doInit : function(component, event, helper){
        helper.getUsers(component,event,helper); 
        helper.getAlldataHelper(component,event,helper); 
        
    },
    //When we clicked on Search
    getData: function(component, event, helper){
        var startDate = component.get("v.startDate");
        var endDate = component.get("v.endDate");
        var startDate2 = component.get("v.startDate2");
        var endDate2 = component.get("v.endDate2");
        var UsrIds =component.get("v.users.Ids");
        var ReportType = component.get("v.ReportType");
        var selPeriod = component.get("v.selPeriod");
        component.set('v.Spinner',true);
        if (helper.validateList(component, event)) {
            var action = component.get("c.getUserData");
            action.setParams({
                'startDate': startDate,
                'endDate': endDate,
                'UsrId': UsrIds,
                'ReportType': ReportType,
                'startDate2': startDate2,
                'endDate2': endDate2,
                'Period':selPeriod
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    helper.getColumnDefinitions(component, event, helper, ReportType, result);
                    component.set('v.Spinner',false);
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors && errors.length) {
                        helper.showToast("Error", errors[0].message, "error");
                    } else {
                        helper.showToast("Error", "Unknown error occurred.", "error");
                    }
                    component.set('v.Spinner',false);
                }
            });
            $A.enqueueAction(action);
        }
        else{
            component.set('v.Spinner',false);
        }
    },
    //When we Changed the Select Report Type
    newInput:function(component, event, helper){
        var UsrIds =component.get("v.users.Ids");
        var UserList = component.get("v.users");
        if(UsrIds != '' && UsrIds != undefined)
        {
            for(var i=0 ; i < UserList.length ; i++)
            {
                if(UsrIds == UserList[i].Ids)
                {
                     component.set("v.SelectedUserName", UserList[i].userName);
                }
            }
        }
        
        
        
        var ReportType = component.get("v.ReportType");
        component.set("v.contnt",true);
        component.set('v.NoData', false); 
        if(ReportType == 'Degrowing Distributors' || ReportType == 'Top Performers')
        {
 
            var newValue = component.get("v.startDate");
            if(newValue !=null && newValue !='' && newValue !=undefined)
            {
                var dateObject = new Date(newValue);
                var month = dateObject.getMonth();
                var year = dateObject.getFullYear();  
                var lastDayOfMonth = new Date(year, month + 1, 1);
                var formattedDate = lastDayOfMonth.toISOString().split('T')[0];
                component.set('v.endDate', formattedDate);
            } 
        }
    },
    newInputEnd:function(component, event, helper){
        component.set("v.contnt",true);
        component.set('v.NoData', false); 
    },
    newInputstart2:function(component, event, helper){
        var ReportType = component.get("v.ReportType");
        component.set("v.contnt",true);
           component.set('v.NoData', false); 
        if(ReportType == 'Degrowing Distributors' || ReportType == 'Top Performers')
        {
            
            var newValue = component.get("v.startDate2");
            if(newValue !=null && newValue !='' && newValue !=undefined)
            {
                var dateObject = new Date(newValue);
                var month = dateObject.getMonth();
                var year = dateObject.getFullYear();  
                var lastDayOfMonth = new Date(year, month + 1, 1);
                var formattedDate = lastDayOfMonth.toISOString().split('T')[0];
                component.set('v.endDate2', formattedDate);
            } 
        }
    },
    //Export
    abc: function(component, event, helper){
        const ReportType = component.get("v.ReportType");
        var csv = helper.convertListToCSV(component);
        if (csv == null){
            helper.showToast("Error", "No Records to Export.", "error");
            return;
        }
        
        // Create a temporal <a> html tag to download the CSV file
        var hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURI(csv);
        hiddenElement.target = '_self';
        hiddenElement.style.borderColor = 'black';
        if(ReportType == ''){
            hiddenElement.download ='Master_Report.xls';
        }
        else{
            hiddenElement.download = ReportType + '_Report.xls';
        }
        document.body.appendChild(hiddenElement);
        
        // using click() js function to download csv file
        hiddenElement.click();
    },
    
})