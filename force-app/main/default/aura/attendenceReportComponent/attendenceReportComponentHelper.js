({
    getUsers : function(component,helper,event){
        var action = component.get("c.getUserList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set("v.users", result);
            }
        });
        $A.enqueueAction(action);
        
    },
    getAlldataHelper : function(component,helper,event){
        var action = component.get("c.GetAllData");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set("v.ProfileName", result.ProfileName);
                component.set("v.periods", result.Periods);
                
            }
        });
        $A.enqueueAction(action);
    },
    
    validateList: function(component, event){
        component.set("v.contnt", false);
        var isValid = true;
        var dt = component.get('v.startDate');
        var Enddate = component.get('v.endDate');
        
        var dt2 = component.get('v.startDate2');
        var Enddate2 = component.get('v.endDate2');
        
        var ReportType = component.get("v.ReportType");
         var selPeriod = component.get("v.selPeriod");
        
        var UsrIds =component.get("v.users.Ids");

     
        if((dt == '' || dt==null || ((ReportType=='Top Performers' || ReportType=='Degrowing Distributors') && (dt2 == '' || dt2==null))) && (ReportType !='Target Vs Actual')){
            isValid = false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  'Please Enter the Start date'
            });
            toastEvent.fire();
            component.set("v.contnt",true);
        }
        else if((Enddate == '' ||Enddate==null || ((ReportType=='Top Performers' || ReportType=='Degrowing Distributors') && (Enddate2 == '' || Enddate2==null))) && (ReportType !='Target Vs Actual')){
            isValid = false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  'Please Enter the End date'
            });
            toastEvent.fire();
            component.set("v.contnt",true);
        }
        else if((Enddate<dt || ((ReportType=='Top Performers' || ReportType=='Degrowing Distributors') && Enddate2<dt2)) && (ReportType !='Target Vs Actual') ){
                isValid = false;
                
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type":'Error',
                    "message":  'Please Enter the correct date'
                });
            toastEvent.fire();
            component.set("v.contnt",true);
            }
        else if(( ReportType == 'Attendence' && (UsrIds =='' || UsrIds==undefined || UsrIds== null)) && (ReportType !='Target Vs Actual'))
        {
            component.set("v.contnt", true);
            isValid = false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  'Please select Executive'
            });
            toastEvent.fire();
            component.set("v.contnt",true);
        }
        else if((selPeriod =='' || selPeriod== undefined || selPeriod == null) && (ReportType =='Target Vs Actual'))
        {
            component.set("v.contnt", true);
            isValid = false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  'Please select Period'
            });
            toastEvent.fire();
            component.set("v.contnt",true);
        }
       

        return isValid;
    },
    
    getColumnDefinitions: function(component, event, helper, ReportType, result){
        var columns = [];
        var data = [];
        if( ReportType == ''){
            columns = [
                { label: 'Name', fieldName: 'userName', type: 'text' ,wrapText: true},
                { label: 'RSM Name', fieldName: 'RSMName', type: 'text' ,wrapText: true},
                { label: 'Attendance', fieldName: 'AttendanceCount', type: 'number' },
                { label: 'Leaves', fieldName: 'LeaveCount', type: 'number' },
                { label: 'Total Leads', fieldName: 'LeadsCreatedCount', type: 'number' },
                { label: 'Total Visits', fieldName: 'visitCount', type: 'number' },
                { label: 'Total Orders', fieldName: 'OrderCount', type: 'number' }
              
            ];
            data = result.masterData;
        }
        else if(ReportType == 'Lead'){
            columns = [
                { label: 'Name', fieldName: 'userName', type: 'text',wrapText: true },
                { label: 'New Leads', fieldName: 'LeadsNewCount', type: 'number' },
                { label: 'Working Leads', fieldName: 'LeadsWorkingCount', type: 'number' },
                { label: 'Follow Up Leads', fieldName: 'LeadsFollowUpCount', type: 'number' },
                { label: 'Unqualified Leads', fieldName: 'LeadsUnqualifiedCount', type: 'number' },
                { label: 'Qualified Leads', fieldName: 'LeadsQualifiedCount', type: 'number' },
                { label: 'Closed Lost Leads', fieldName: 'LeadsClosedLostCount', type: 'number' },
                { label: 'Closed Won Leads', fieldName: 'LeadsClosedWonCount', type: 'number' },
                { label: 'Converted Leads', fieldName: 'LeadsConvertedCount', type: 'number' },
                { label: 'Total Leads', fieldName: 'LeadsCreatedCount', type: 'number' },
                
            ];
            data = result.leadData;
        }
        else if(ReportType == 'Visit'){
            columns = [
                { label: 'Name', fieldName: 'userName', type: 'text',wrapText: true },
                { label: 'Planned', fieldName: 'PlannedVisitCount', type: 'number' },
                { label: 'InProgress', fieldName: 'InProgressVisitCount', type: 'number' },
                { label: 'Completed', fieldName: 'CompletedVisitCount', type: 'number' },
                { label: 'Missed', fieldName: 'MissedVisitCount', type: 'number' },
                { label: 'Total Visits', fieldName: 'TotalVisitCount', type: 'number' }
            ];
            data = result.visitData;
        }
        else if(ReportType == 'Order'){
            columns = [
                { label: 'Name', fieldName: 'userName', type: 'text',wrapText: true },
                { label: 'Order Created', fieldName: 'OrderCreatedCount', type: 'number' },
                { label: 'Order Sent To ERP', fieldName: 'OrderSentToERPCount', type: 'number' },
                { label: 'Total Orders', fieldName: 'TotalOrderCount', type: 'number' }
            ];
            data = result.orderData;
        }
        else if(ReportType == 'Attendence'){
            columns = [
                { label: 'Date', fieldName: 'Datecreated', type: 'date', sortable: true },
                { label: 'Log ID', fieldName: 'LogId', type: 'text', sortable: true },
                { label: 'Day Started Time', fieldName: 'DayStartedTime', type: 'string', sortable: true },
                { label: 'Day Ended Time', fieldName: 'DayEndedTime', type: 'string', sortable: true },
                { label: 'Leave Start Date', fieldName: 'LeaveStartDate', type: 'date', sortable: true },
                { label: 'Leave End Date', fieldName: 'LeaveEndDate', type: 'date', sortable: true }
            ];
            
            data = result.AttendanceData;
            
            // Sort the data based on Datecreated field
            if (data && data.length > 0) {
                data.sort((a, b) => {
                    return new Date(a.Datecreated) - new Date(b.Datecreated);
                });
            } 
           
        }
        else if(ReportType == 'Degrowing Distributors'){
            var startDate = component.get("v.startDate");
            var startDate2 = component.get("v.startDate2");
            
          

            columns = [
                { label: 'Distributor', fieldName: 'distributor', type: 'text', sortable: true },
                { label: result.BlockDataA, fieldName: 'GrandTotalA', type: 'decimal', sortable: true },
                { label: result.BlockDataB, fieldName: 'GrandTotalB', type: 'decimal', sortable: true },
                { label: 'Difference', fieldName: 'difference', type: 'decimal', sortable: true }
            ];
            
            data = result.combinedResults;
            // Sort the data based on difference field
            if (data && data.length > 0) {
                data.sort((a, b) => {
                    return new Date(a.difference) - new Date(b.difference);
                });  
            } 
            // Limit to the first 20 values
            if (data.length > 20) {
                data = data.slice(0, 20);
            }
            
                
        }
        else if(ReportType == 'Top Performers'){
            columns = [
                { label: 'Distributor', fieldName: 'distributor', type: 'text', sortable: true },
                { label: result.BlockDataA, fieldName: 'GrandTotalA', type: 'decimal', sortable: true },
                { label: result.BlockDataB, fieldName: 'GrandTotalB', type: 'decimal', sortable: true },
                { label: 'Grand Total', fieldName: 'TotalAmount', type: 'decimal', sortable: true }
            ];
            
            data = result.TopDistributorSalesData;
            
            // Sort the data based on difference field
            if (data && data.length > 0) {
                data.sort((a, b) => {
                    return new Date(b.TotalAmount) - new Date(a.TotalAmount);
                });  
            } 
            // Limit to the first 20 values
            if (data.length > 20) {
                data = data.slice(0, 20);
            }
            
                
        }
        else if(ReportType == 'Target Vs Actual'){
            columns = [
                { label: 'Name', fieldName: 'userName', type: 'text',wrapText: true,cellAttributes: {class: { fieldName: 'cssClass' } } },
                { label: 'Target', fieldName: 'Target', type: 'number',cellAttributes: {class: { fieldName: 'cssClass' } }  },
                { label: 'Actual', fieldName: 'Actual', type: 'number',cellAttributes: {class: { fieldName: 'cssClass' } }  },
                { label: 'Achieved Percentage ', fieldName: 'AchievedPercentage', type: 'number',cellAttributes: {class: { fieldName: 'cssClass' } }  }
            ];
           // data = result.TargetVsActualData;
            
            
            
            
            var data = result.TargetVsActualData.map(function(row) {
                return {
                    userName: row.userName,
                    Target: row.Target,
                    Actual: row.Actual,
                    AchievedPercentage: row.AchievedPercentage,
                    cssClass: (row.ProfileName === 'Regional Sales Manager' || row.ProfileName === 'Zonal Sales Manager' || row.ProfileName === 'Total') ? 'bold-cell' : ''
                   
                };
            });

            // Highlight the last row by adding a specific class
            if (data.length > 0) {
                data[data.length - 1].cssClass += ' last-row';
            }
           
                          
            component.set('v.TotalTarget', result.TotalTarget);
            component.set('v.TotalActual', result.TotalActual);
            var achievedPercentage = 0;
            if(result.TotalTarget != 0) {
                achievedPercentage = (result.TotalActual / result.TotalTarget) * 100;
            }
            
            // Format the achieved percentage to two decimal places
            achievedPercentage = achievedPercentage.toFixed(0);
            
            component.set("v.achievedPercentage", achievedPercentage);
            
        }
        
        
        
        component.set('v.columns', columns);
        component.set('v.data', data);
        if (data.length == 0) {
            component.set('v.NoData', true); 
        } 
    },
    
    convertListToCSV : function(component){
        let ReportType = component.get("v.ReportType");
        let sObjectList = component.get('v.data');
        
        if (sObjectList == null || sObjectList.length == 0){
            return null;
        }
        var columnEnd = '\t';
        var lineEnd =  '\n';
        
        // Get the CSV header from the list.
        var keys = new Set();
        sObjectList.forEach(function(record){
            Object.keys(record).forEach(function(key){
                if(sObjectList){
                    keys.add(key);
                }
                else{
                    if(key!="Id")
                        keys.add(key);
                }
            });
        });
        
        keys = Array.from(keys);
        if(ReportType == ''){
            var keys1=  ['userName','RSMName','AttendanceCount','LeaveCount','LeadsCreatedCount','visitCount', 'OrderCount'];
        }
        else if(ReportType == 'Lead'){
            var keys1=  ['userName','LeadsNewCount', 'LeadsWorkingCount', 'LeadsFollowUpCount','LeadsUnqualifiedCount','LeadsQualifiedCount','LeadsClosedLostCount','LeadsClosedWonCount','LeadsConvertedCount','LeadsCreatedCount'];
        }
        else if(ReportType == 'Visit'){
            var keys1=  ['userName','PlannedVisitCount','InProgressVisitCount', 'CompletedVisitCount','MissedVisitCount','TotalVisitCount'];
        }
        else if(ReportType == 'Order'){
            var keys1=  ['userName','OrderCreatedCount','OrderSentToERPCount','TotalOrderCount'];
        }
        else if(ReportType == 'Attendence'){
            var keys1=  ['Datecreated','LogId','DayStartedTime','DayEndedTime','LeaveStartDate','LeaveEndDate'];
        }
        else if(ReportType == 'Degrowing Distributors'){
            var keys1=  ['distributor','GrandTotalA','GrandTotalB','difference'];
        }
        else if(ReportType == 'Top Performers'){
            var keys1=  ['distributor','GrandTotalA','GrandTotalB','TotalAmount'];
        }
        else if(ReportType == 'Target Vs Actual'){
            var keys1=  ['userName','Target','Actual','AchievedPercentage'];
        }
        var csvString = '';
        csvString += keys1.join(columnEnd);
        csvString += lineEnd;
        for(var i=0; i < sObjectList.length; i++){
            var counter = 0;
            for(var sTempkey in keys) {
                var skey = keys1[sTempkey];
                if(counter > 0){
                    csvString += columnEnd;
                }
                // If the column is undefined, leave it as blank in the CSV file.
                var value = sObjectList[i][skey] === undefined ? '' : sObjectList[i][skey];
                csvString += value;
                counter++;
            }
            csvString += lineEnd;
        }
        return csvString;
    },
    
    showToast: function(title, message, type){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: title,
            message: message,
            type: type
        });
        toastEvent.fire();
    },
})