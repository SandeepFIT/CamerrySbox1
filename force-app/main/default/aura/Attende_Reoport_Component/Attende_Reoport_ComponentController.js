({
    doInit : function(component, event, helper) {
        component.set('v.AttList1',{'Datecreated':'','LogId':'','DayStartedTime':'','DayEndedTime':'','LeaveStartDate':'','LeaveEndDate':''});
        helper.getUsers(component,event,helper); 
        component.set('v.columns', [
            { label: 'Date', fieldName: 'Datecreated', type: 'date', sortable: true },
            { label: 'Log ID', fieldName: 'LogId', type: 'text', sortable: true },
            { label: 'Day Started Time', fieldName: 'DayStartedTime', type: 'time', sortable: true },
            { label: 'Day Ended Time', fieldName: 'DayEndedTime', type: 'time', sortable: true },
            { label: 'Leave Start Date', fieldName: 'LeaveStartDate', type: 'date', sortable: true },
            { label: 'Leave End Date', fieldName: 'LeaveEndDate', type: 'date', sortable: true }
        ]);
    },
    
    doFiltercodeMob: function(component, event, helper) { 
        component.set("v.Spinner", true);
        if (helper.validateList(component, event)) {
            var dt=component.get('v.startdate');
            component.set("v.AttList",[]);
            component.set("v.Spinner", true);
            var action = component.get('c.attlist');
            action.setParams({
                'userId': component.get("v.users.Ids"),'Startdate':dt,'Enddate': component.get('v.Enddate') 
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var outputval=response.getReturnValue().log;
                    if(outputval !=null && outputval !='' && outputval != undefined){
                        component.set("v.contnt",false);
                        component.set("v.Spinner", false); 
                        var unm=response.getReturnValue().uName;
                        console.log(outputval);
                        component.set("v.LogList",outputval);
                        var logs=component.get('v.LogList');
                        component.set('v.UserName',unm);
                        var redata=logs;
                        var datalen=redata.length;
                        component.set("v.AttList",[]);
                        
                        var dataconnnnn=component.get("v.AttList");
                        for(var i = 0; i < length; ++i){
                            dataconnnnn.push(redata[i]);
                        }
                     

                        var dataconn=component.get("v.AttList");
                        console.log(dataconn);
                        
                        var start=0;
                        
                        var end=datalen;
                        function doSetTimeout(i) {
                            setTimeout(function() {  if(component.get('v.AttList')!=null){
                                dataconn =component.get('v.AttList');
                            }
                                                   dataconn.push(redata[i]);
                                                   const dataconnnnns = dataconn.sort((a, b) => b.Datecreated < a.Datecreated ? 1: -1);
                                                   component.set('v.AttList',dataconnnnns);
                                                  }, 2);
                        }
                        for (var i = start; i < end; ++i){
                            doSetTimeout(i);
                        }  
                        
                        
                        
                        
                    }
                    else
                    {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "type":'info',
                            "message":  'No Data found !!'
                        });
                        toastEvent.fire();
                        component.set("v.Spinner", false);
                    }
                    
                }
                else
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "type":'info',
                        "message":  'No Data found !!'
                    });
                    toastEvent.fire();
                    component.set("v.Spinner", false);
                }
                
                
            });
            
            $A.enqueueAction(action);        
            component.set("v.Spinner", false);
            
        }
      
    },
    
    abc: function(component, event, helper){
        const recordsList = component.get("v.AttList");
        var UserName=component.get("v.UserName");
        let rec = JSON.stringify(recordsList);
        console.log("hwi");
        var csv = helper.convertListToCSV(component, recordsList[0]);
     
        if (csv == null){
            return;}
        // Create a temporal <a> html tag to download the CSV file
        var hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURI(csv);
        hiddenElement.target = '_self';
        hiddenElement.style.borderColor = 'black';
        hiddenElement.download ='Attendance :'+UserName+'.xls';
        document.body.appendChild(hiddenElement);
        // using click() js function to download csv file
        hiddenElement.click();
    },
    
    newInput:function(component, event, helper){
        component.set("v.contnt",true);
    },
})