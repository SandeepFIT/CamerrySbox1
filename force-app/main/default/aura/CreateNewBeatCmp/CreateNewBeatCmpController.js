({
    doInit : function(component, event, helper) {
        helper.doInitHelper(component,event,helper);
        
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
    handleTouchMove: function(component, event, helper) {
        event.stopPropagation();
    },
    handleUserSearch: function(component, event, helper){
        var dataSrch = [];
        var matchingUsers = [];
        dataSrch = component.get('v.allUsers');
        var searchText = component.get('v.textSearch');
        if (searchText == '' || searchText == null) {
            component.set('v.matchedUsers',matchingUsers);
            component.set('v.selectedUser','');
        }
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    
                    if(matchingUsers.length <30){
                        
                        matchingUsers.push({
                            Id: dataSrch[i].Id, 
                            Name: dataSrch[i].Name
                        });
                    }else{
                        break;
                    }
                }
            }
            component.set('v.matchedUsers',matchingUsers);
        }
        
    },
    updateUser:function(component,event,helper){
        component.set('v.matchedUsers',[]); 
        var userName = event.currentTarget.dataset.name;
        var userId =   event.currentTarget.dataset.id;
        component.set('v.spinner', true);
        var action = component.get("c.checkDuplicate");
        action.setParams({
            'month':  component.get('v.selectedMonth'),
            'year': component.get('v.selectedYear'),
            'OwnerId': userId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var result = response.getReturnValue();
                if(result.duplicateExisted == 'RecordExisted')
                {
                    helper.showToast('A Beat record already exists for this User in the specified Month and Year','error');
                    component.set('v.textSearch','');
                    component.set('v.selectedUser','');
                }
                else
                {
                    component.set('v.beatTemplates',result.beatTemplates);
                    component.set('v.textSearch',userName);
                    component.set('v.selectedUser',userId);
                }
                component.set('v.spinner', false);
            }
        });
        $A.enqueueAction(action);
    },
    
    yearChangeHandler: function(component, event, helper) {
        var year = component.get("v.selectedYear");
        var currentYear = new Date().getFullYear(); // Get the current year
        
        // Validate if the selected year is current or future
        if (year < currentYear) {
            // If the selected year is in the past, clear the selection and show an error message
            component.set('v.selectedYear', ''); 
            component.set('v.selectedMonth', ''); 
            helper.showToast('Please select the current year or a future year.','error');
        } else {
            // Clear the selected month when year is changed
            component.set('v.selectedMonth', '');
        }
    },
    monthChangeHandler: function(component, event, helper) {
        var month = component.get("v.selectedMonth"); 
        var year = component.get("v.selectedYear");
        var currentDate = new Date();                 
        var currentMonth = currentDate.getMonth() + 1;
        if ( month < currentMonth) {
            component.set('v.selectedMonth', ''); 
            helper.showToast('Please select the current month or a future month.','error');
        }
        else if(month != '' && year != '') {
            var monthIndex = parseInt(month, 10) - 1; 
            var yearInt = parseInt(year, 10);   
            
            // Get the first and last day of the month
            var firstDay = new Date(yearInt, monthIndex, 1);      
            var lastDay = new Date(yearInt, monthIndex + 1, 0);  
            
            var weeks = [];
            var startDate = firstDay;
            
            var weekNumber = 1; // Initialize week number
            
            // Skip the first Sunday if it's part of the first week
            if (startDate.getDay() === 0) {
                startDate.setDate(startDate.getDate() + 1); // Move to Monday
            }
            
            // Create weeks based on the date range
            while (startDate <= lastDay) {
                var endDate = new Date(startDate);
                
                // Adjust end date to the nearest Saturday (5 days after Monday)
                endDate.setDate(startDate.getDate() + (6 - startDate.getDay())); // Add days to get to Saturday
                
                // Ensure the end date doesn't exceed the last day of the month
                if (endDate > lastDay) {
                    endDate = lastDay;
                }
                
                // Push week range into weeks array
                weeks.push({
                    'sobjectType': 'Beat_Item__c',
                    Id: null,
                    Name: 'Week ' + weekNumber + ' : ' +
                    ('0' + startDate.getDate()).slice(-2) + '/' + ('0' + (startDate.getMonth() + 1)).slice(-2) + '/' + startDate.getFullYear() +
                    ' to ' + ('0' + endDate.getDate()).slice(-2) + '/' + ('0' + (endDate.getMonth() + 1)).slice(-2) + '/' + endDate.getFullYear(),
                    Week__c: 'Week ' + weekNumber,
                    // Format dates for Salesforce (YYYY-MM-DD)
                    Start_Date__c: startDate.getFullYear() + '-' + ('0' + (startDate.getMonth() + 1)).slice(-2) + '-' + ('0' + startDate.getDate()).slice(-2),
                    End_Date__c: endDate.getFullYear() + '-' + ('0' + (endDate.getMonth() + 1)).slice(-2) + '-' + ('0' + endDate.getDate()).slice(-2),
                    Beat_Template__c: '',
                    Beat_Template_Name__c: ''
                });
                
                
                
                weekNumber++;
                
                // Move start date to the next Monday after the current week's Saturday
                startDate = new Date(endDate);
                startDate.setDate(startDate.getDate() + 2); // Move to the following Monday
                
                // Skip Sunday if it happens to fall on the new startDate
                if (startDate.getDay() === 0) {
                    startDate.setDate(startDate.getDate() + 1); // Move to the next Monday
                }
            }
            
            // Set weeks into component attribute
            component.set("v.weeks", weeks);
            component.set("v.showData", true);
        }
    },
    
    searchBeatTemplate: function (component, event, helper){
        var index = event.currentTarget.dataset.record;
        var weekName = event.currentTarget.dataset.week;  
        component.set('v.searchBeatTemplateIndex',Number(index));
        var dataSrch = [];
        var matchedBeatTemplates = [];
        dataSrch = component.get('v.beatTemplates');
        var weeks = component.get('v.weeks');
        var searchText = weeks[index].Beat_Template_Name__c;
        
        if (searchText == '' || searchText == null) {
            weeks[index].Beat_Template__c = '';
            component.set("v.weeks", weeks);
            component.set('v.matchedBeatTemplates',[]);
            
            // Retrieve current visits
            var visits = component.get("v.visits") || [];
            var deleteVisits = component.get("v.deleteVisits");
            
            // Collect visits to be keep
            var updatedVisits = [];
            for (var i = 0; i < visits.length; i++) {
                if (visits[i].Week__c == weekName) {
                    // Add visit ID to deleteVisits if it exists
                    if (visits[i].Id) {
                        deleteVisits.push(visits[i].Id);
                    }
                }
                else {
                    updatedVisits.push(visits[i]); // Keep the visit if not matching
                }
            }
            
            // Update visits and deleteVisits in component
            component.set("v.visits", updatedVisits);
            component.set("v.deleteVisits", deleteVisits);
        } 
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchedBeatTemplates.push({
                        Id: dataSrch[i].Id, 
                        Name: dataSrch[i].Name,
                        TemplateCustomes:JSON.stringify(dataSrch[i].Template_Customers__r), 
                        Icon: 'standard:default',
                        size:'small'
                    });
                }
            }
            component.set('v.matchedBeatTemplates',matchedBeatTemplates);
        }
    },
    updateBeatTemplate: function(component, event, helper) {
        var index = event.currentTarget.dataset.record;
        // Parse templateCustomers back to JSON
        var templateCustomers = JSON.parse(event.currentTarget.dataset.templatecustomers);
        
        // Parse and format start and end dates
        var startDate = new Date(event.currentTarget.dataset.weekstartdate); 
        var endDate = new Date(event.currentTarget.dataset.weekenddate);     
        var weekName = event.currentTarget.dataset.week;    
        // Retrieve existing visits
        var visits = component.get("v.visits") || [];
        
        // Days of the week mapping
        var dayMapping = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
        
        // Iterate through the week range
        while (startDate <= endDate) {
            for (var i = 0; i < templateCustomers.length; i++) {
                // Match day with template customer day using string comparison
                if (templateCustomers[i].Day__c === dayMapping[startDate.getDay()]) { 
                    // Combine date with 9:00 AM time
                    var plannedStartTime = new Date(startDate); // Clone startDate
                    plannedStartTime.setHours(9, 0, 0, 0); // Set time to 9:00 AM
                    visits.push({
                        'sobjectType': 'Visit__c',
                        'Id': null,
                        'Week__c':weekName,
                        'Status__c': 'Planned',
                        'Visit_for__c': templateCustomers[i].Customer_Type__c,
                        'AccountName__c': templateCustomers[i].Customer_Name__c,
                        'Lead__c': templateCustomers[i].Lead__c,
                        'Account1__c': templateCustomers[i].Customer__c,
                        'Planned_Start_Time__c':plannedStartTime
                    });
                }
            }
            // Move to the next day
            startDate.setDate(startDate.getDate() + 1);
        }
        
        // Update visits attribute
        component.set('v.visits', visits);
        
        // Update weeks array with template details
        var weeks = component.get('v.weeks');
        weeks[index].Beat_Template__c = event.currentTarget.dataset.id;
        weeks[index].Beat_Template_Name__c = event.currentTarget.dataset.name;
        component.set("v.weeks", weeks);
        
        // Clear matched templates
        component.set('v.matchedBeatTemplates', []);
    },
    
    showBeatTemplatePreview: function (component, event, helper) {
        component.set("v.groupedDays", []);
        var Id = event.currentTarget.dataset.id;
        component.set('v.spinner', true);
        var action = component.get("c.getTemplateCustomers");
        action.setParams({
            'Id': Id
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var result = response.getReturnValue();
                if(result.length > 0)
                {
                    // Create the list grouped by days
                    var dayList = [];
                    var dayMap = {};
                    // Iterate through records and group them
                    result.forEach(function (customer) {
                        var day = customer.Day__c; // e.g., Monday, Tuesday, etc.
                        if (!dayMap[day]) {
                            // Create a new day object
                            dayMap[day] = {
                                Name: day,
                                TemplateCustomers: []
                            };
                            dayList.push(dayMap[day]); // Push to the list
                        }
                        // Add customer to the correct day
                        dayMap[day].TemplateCustomers.push(customer);
                    });
                    
                    // Define the desired order of days
                    var dayOrder = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];

                    // Sort the dayList based on dayOrder
                    dayList.sort(function (a, b) {
                        return dayOrder.indexOf(a.Name) - dayOrder.indexOf(b.Name);
                    });
                    
                    // Set the component attributes
                    component.set("v.groupedDays", dayList);
                    component.set('v.showPreview', true);
                }
                else
                {
                    helper.showToast('No customer records were found for this beat template.','info');
                    component.set('v.showPreview', false);
                }
                component.set('v.spinner', false);
            }
        });
        $A.enqueueAction(action);
    },
    close: function (component, event, helper){
        component.set("v.groupedDays", []);
        component.set('v.showPreview', false);
    },
    cancel: function (component, event, helper) {
        var recid = component.get("v.recordId");
        if(recid== null || recid== undefined || recid== '' )
        {
            var navEvent = $A.get("e.force:navigateToList");
            navEvent.setParams({
                "listViewId": component.get('v.listId'),
                "listViewName": null,
                "scope": "Beat__c"
            });
            navEvent.fire();
            $A.get('e.force:refreshView').fire();
        }
        else
        {
            $A.get('e.force:refreshView').fire();
            var navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId":recid,
                "slideDevName": "detail"
            });
            navEvt.fire();
        }
        
    },
    saveVisits: function(component, event, helper){
        var beatId = component.get('v.recordId');
        var month = component.get('v.selectedMonth');
        var year =  component.get('v.selectedYear');
        var selectedUser =  component.get('v.selectedUser');
        if(month == ''){
            helper.showToast('Please select Month','error');
            return;
        }
        else if(year == ''){
            helper.showToast('Please select Year','error');
            return;
        }
            else if(selectedUser == '' || selectedUser == undefined || selectedUser == null){
                helper.showToast('Please select Year','error');
                return;
            }
                else
                {
                    
                    component.set('v.spinner',true);
                    /* var weeks = component.get('v.weeks');
            var beatItems = [];
            for(var i=0; i<weeks.length ;i++)
            {
                beatItems.push({
                    'sobjectType': 'Beat_Item__c',
                    'Name':weeks[i].week,
                    'Id': weeks[i].Id,
                    'Week__c':weeks[i].week,
                    'Beat_Template__c': weeks[i].templateId,
                });
            }*/
            var action = component.get("c.createBeatPlans");
            action.setParams({
                'beatId': beatId,
                'month': month,
                'year': year,
                'OwnerId': selectedUser,
                'beatItems': component.get('v.weeks'),
                'visitsList': component.get('v.visits'),
                'deleteIds': component.get('v.deleteVisits'),
                'OwnerId':selectedUser,
            })
            action.setCallback(this, function(response) { 
                var state = response.getState();
                if (state === "SUCCESS") { 
                    var retValue = response.getReturnValue();
                    component.set('v.spinner',false);
                    helper.showToast('Beat Plan created Successfully','success');
                    $A.get('e.force:refreshView').fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": retValue,
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    $A.get('e.force:refreshView').fire();
                }
                else if (response.getState() === "ERROR") {
                    var errors = response.getError();
                    //alert(JSON.stringify(errors));
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + 
                                        errors[0].message);
                        }
                    }
                }
            });
            $A.enqueueAction(action);
            
        }
    },
    
    
})