({
    doInit : function(component, event, helper) {
        
       
        var formFactors = $A.get("$Browser.formFactor");
        component.set('v.formFactor',formFactors);
        component.set('v.spinner',true);
        //component.set('v.visit',{'Status__c':'','Planned_Start_Time__c':'','EId__c':'','Revisit__c':'',"OrderCreated__c":'','AccountName__c':'','Account1__r':{"attributes":{"type":"Account"},"EId__c": ''}});
        // component.set('v.visit',{'GeoLocation_checkin__Latitude__s':'','CustomerPreference__c':'','Approval_Status__c':'Approved','GeoLocation_checkin__Longitude__s':'','Clockout_Longitude__c':null,'Clockout_Latitude__c':null,'Daily_Log__c':'','Account1__c':'','Actual_End_Time__c':null,'Actual_Start_Time__c':null,'Comments__c':'','Clockin_Longitude__c':null,'ClockIn_Latitude__c':null,'Vehicle_Used__c':'','Today_plan__c':'','Visit_Type__c':'','With_Companion__c':'','Companion_name__c':'','EId__c':'','Status__c':'','Other_Visit__c':'','Planned_Start_Time__c':'','Visit_for__c':'','Lead__c':'','opportunity__c':'','Dealer__c':'','Distributor__c':'','Other_Visit__c':''});
        //component.set('v.futureVisit',{'Miss_visit__c':true,'Daily_Log__c':'','Approval_Status__c':'Approved','Account1__c':'','Actual_End_Time__c':'','Actual_Start_Time__c':'','Comments__c':'','Clockin_Longitude__c':'','ClockIn_Latitude__c':'','Vehicle_Used__c':'','Today_plan__c':'','Visit_Type__c':'','With_Companion__c':'','Companion_name__c':'','EId__c':'','Status__c':'','Other_Visit__c':'','Planned_Start_Time__c':'','Visit_for__c':'','Lead__c':'','opportunity__c':'','Dealer__c':'','Distributor__c':'','Retailer__c':'','Other_Visit__c':''});
        //component.set('v.account',{'Name':'','Phone':'' ,'EId__c':'','Approval_Status__c':'','Email__c':'','Alternate_Mobile__c':'','Store_Category__c':'','Grade__c':'','Distributor_Name__c':'','State__c':'','GST__c':'','District__c':'','Panchayath__c':'','City__c':'','Description':'','GeoLocation__Latitude__s':'','GeoLocation__Longitude__s':''});
        //component.set('v.Payment', { 'Visit_for__c':'','Visit__c':'','Expected_Payment_Date__c':'','Account__c': '', 'Comments__c': '', 'Expected_Amount__c:': '' });
        //component.set('v.Ticket', {'Visit_for__c':'','Visit__c':'', 'Account__c': '', 'Complaint_Type__c': '', 'Discription__c:': '','Id':null });
        component.set('v.disableProSelect',false);
        var usedid = $A.get("$SObjectType.CurrentUser.Id");
        var res = usedid.substr(10, 8);
        var d = new Date();
        var EIdFormat = res+d.getFullYear()+d.getMonth()+d.getDate()+ d.getHours()+d.getMinutes();
        component.set('v.Today',d.toISOString());
        component.set('v.EIdFormat',EIdFormat);
        // Check for active trip first
        var checkActiveTripAction = component.get("c.hasActiveTrip");
        checkActiveTripAction.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                var activeTripId = response.getReturnValue();
                
                if (activeTripId) {
                    // User has active trip, load it directly
                    component.set('v.selectedTripId', activeTripId);
                    component.set('v.showTripSelection', false);
                    helper.doInitHelper(component, event, helper, activeTripId);
                } else {
                    // No active trip, show selection modal
                    component.set('v.showTripSelection', true);
                    helper.fetchTrips(component, event, helper);
                }
            } else {
                helper.showToast("Error checking active trip", "error");
                component.set('v.spinner', false);
            }
        });
        $A.enqueueAction(checkActiveTripAction);
        
        // Disable Pull Refresh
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
    
    refreshPage : function(component, event, helper) {
        window.location.reload();
    },
    
    
    //==================================================================START DAY Starts=====================================================//
    showDayWarning : function(component, event, helper) {
        component.set('v.showDayWarning', true); 
    },
   startDayNo : function(component, event, helper) {
        var dailyLogFields = component.get("v.tripFields");
        dailyLogFields.Todays_Plan__c = 'On tour';
        dailyLogFields.Other_Plan__c = null;
        dailyLogFields.Trip_Type__c = 'Local';
        dailyLogFields.Vehicle_Used__c = 'Personal/own';
        dailyLogFields.Mode_of_transport__c = 'Bike';
        dailyLogFields.With_Companion__c = 'null';
        dailyLogFields.User__c = null;
        dailyLogFields.Start_Odo_Meter__c = null;
        dailyLogFields.With_Companion__c = null;
        component.set("v.tripFields", dailyLogFields);
        component.set('v.textSearch1','');
        component.set('v.showDayWarning',false);
        component.set('v.StartButtonDisable',false);
        component.set('v.unSavedUsers',[]);
    },
   getclockIn : function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
            return;
        }
        
        var action = component.get("c.isFileUploaded");
        action.setParams({
            recordId : component.get("v.currentTrip.Id"),
            titleLike: "_Starttrip"
        });
        action.setCallback(this, function(response) {
            if(response.getState() === "SUCCESS") {
                var result = response.getReturnValue();
                if(result) {
                    helper.showToast("Please upload Odometer Photo before starting the day","warning");
                    component.set('v.spinner', false);
                    return;
                } else {
                    component.set('v.StartButtonDisable',true);
                    component.set('v.showDayWarning',false);
                    component.set('v.spinner',true);
                    
                    if (navigator.geolocation) {
                        navigator.geolocation.getCurrentPosition(function(positionIn){
                            component.set('v.clockIn', positionIn);
                        }, function(err){  
                            component.set('v.spinner',false);
                            component.set('v.StartButtonDisable',false);
                            helper.catchError(component, err, helper, 'Start Day');
                        }, {enableHighAccuracy:true, maximumAge:0, timeout:30000});
                    } else {
                        component.set('v.StartButtonDisable',false);
                        helper.showToast("Geo Location is not supported","Error");
                    }
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    
   startDayClick : function(component, event, helper){
        var position = component.get('v.clockIn');
        var proto =  Object.getPrototypeOf(position);
        
        if(proto != Object.prototype){
            component.set('v.tripFields.Clock_In_Location__Latitude__s',position.coords.latitude);
            component.set('v.tripFields.Clock_In_Location__Longitude__s',position.coords.longitude);
        } else {
            component.set('v.spinner',false);
            helper.showToast("Please turn on the location and start the day","info");
            return;
        }
        
        component.set('v.tripFields.Day_started_time__c', new Date());
        
        var tripFields = component.get('v.tripFields');
        if(!tripFields.Start_Odo_Meter__c){
            component.set('v.spinner', false);
            helper.showToast("Please enter Start Odometer Reading before starting the day","warning");
            return;
        }
        
        tripFields.Start_Odo_Meter__c = component.get("v.tripFields.Start_Odo_Meter__c");
        
        if(tripFields.With_Companion__c == 'Yes'){
            tripFields.Companion_with__c = component.get("v.tripFields.Companion_with__c");
        } else {
            tripFields.Companion_with__c = null;
        }
        
        tripFields.Other_Plan__c = null;
        tripFields.Mode_of_transport__c= null;
        tripFields.Vehicle_Used__c= null;
        tripFields.User__c=null;
        tripFields.Todays_Plan__c = null;
        
        component.set('v.dailyLogFields',tripFields);
        component.set('v.data.Trip',tripFields);
        
        component.set('v.spinner',false);
        component.set("v.showDayWarning", false);
        component.set("v.showChecklist", true); 
    },
    
    closeChecklist : function(component, event, helper) {
        component.set("v.showDayWarning", true); 
        component.set("v.showChecklist", false);
    },
    
    /*saveChecklist : function(component, event, helper) {
        var tripId = component.get('v.selectedTripId');
        console.log('before dailyloghandler : '+tripId);
        var brakeOil = component.get("v.tripFields.Checked_Brake_Oil__c");
        var tyresChecked = component.get("v.tripFields.Tyres_Checked__c");
        
        if(brakeOil !== 'Yes' || tyresChecked !== 'Yes'){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error",
                "message": "Please check tyres and brake oil before starting Trip.",
                "type": "error",
                "mode": "dismissible"
            });
            toastEvent.fire();
            return;
        }
        
        var tripFields = component.get("v.tripFields");
        tripFields.Checked_Brake_Oil__c = brakeOil;
        tripFields.Tyres_Checked__c = tyresChecked;
        component.set("v.tripFields", tripFields);
        component.set('v.data.Trip.Status__c', 'In-Progress');
        
        helper.dailylogHandler(component, event, helper,'Startday',tripId);
        component.set("v.showChecklist", false);
    },*/
    saveChecklist : function(component, event, helper) {
        var tripId = component.get('v.selectedTripId');
        console.log('before dailyloghandler : ' + tripId);
        
        // Get all checklist values
        var brakeOil = component.get("v.tripFields.Checked_Brake_Oil__c");
        var tyresChecked = component.get("v.tripFields.Tyres_Checked__c");
        var engineOil = component.get("v.tripFields.Engine_Oil_Checked__c");
        var wiperFluid = component.get("v.tripFields.Wiper_Fluid_Checked__c");
        var uniformChecked = component.get("v.tripFields.Uniform_Checked__c");
        var verifyVehicleInvoice = component.get("v.tripFields.Verify_Vehicle_Number_with_Invoice__c");
        
        // Validation: all must be "Yes"
        if (
            brakeOil !== 'Yes' ||
            tyresChecked !== 'Yes' ||
            engineOil !== 'Yes' ||
            wiperFluid !== 'Yes' ||
            uniformChecked !== 'Yes' ||
            verifyVehicleInvoice !== 'Yes'
        ) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error",
                "message": "Please ensure all checklist items are checked 'Yes' before starting the Trip.",
                "type": "error",
                "mode": "dismissible"
            });
            toastEvent.fire();
            return;
        }
        
        // Set checklist values to tripFields
        var tripFields = component.get("v.tripFields");
        tripFields.Checked_Brake_Oil__c = brakeOil;
        tripFields.Tyres_Checked__c = tyresChecked;
        tripFields.Engine_Oil_Checked__c = engineOil;
        tripFields.Wiper_Fluid_Checked__c = wiperFluid;
        tripFields.Uniform_Checked__c = uniformChecked;
        tripFields.Verify_Vehicle_Number_with_Invoice__c = verifyVehicleInvoice;
        
        component.set("v.tripFields", tripFields);
        
        // Update trip status and proceed
        component.set('v.data.Trip.Status__c', 'In-Progress');
        helper.dailylogHandler(component, event, helper, 'Startday', tripId);
        
        // Close modal
        component.set("v.showChecklist", false);
    },
    
    textSearch1 : function(component, event, helper) {
        var searchText= component.get('v.textSearch1');
        
        if(searchText =='' || searchText ==null || searchText ==undefined){
            //alert('in Else');
            var dailyLogData = component.get('v.dailyLogFields');
            dailyLogData.User__c = null;
            component.set('v.dailyLogFields',dailyLogData);
        }
    },
    
    //Companinon Things
    openCamera:function (component, event, helper) {
        
        if(!window.navigator.onLine){
            helper.showToast("Currently Offilne","Info");
        }else{ 
            
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": "https://fit-fls-dev-ed.my.salesforce-sites.com/upload/upload?id="+component.get('v.data.currentvisit.Id')
            });
            urlEvent.fire();
            if( component.get("v.showPhotos")==true){
                component.set("v.showPhotosButtonLable",'Show Photos');
                component.set("v.showPhotos",false);
            } 
        }
    },
    handleSearchCompanion: function(component, event, helper){
        helper.StartPageDropdownList(component, event, helper);
    },
    getAllCompanion: function(component, event, helper){
        helper.StartPageDropdownList(component, event, helper);
    },
    handleBlur: function(component, event, helper){
        setTimeout(function() {
            component.set('v.searchcompanion',[]);
            component.set('v.searchVisitFor',[]);
            component.set('v.searchOppData', []);
        }, 300);
    },
    updateCompanion: function (component, event, helper){
        helper.updateCompanion(component, event, helper); 
    },
    handleRemoveRightRecord: function(component, event, helper) {
        
        var userIdToRemove = event.currentTarget.dataset.id;
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        var unsavedUsers = component.get("v.unSavedUsers");
        unsavedUsers.splice(index, 1);  
        component.set("v.unSavedUsers", unsavedUsers);
    },
    
    //==================================================================START DAY ends=====================================================//
    
    //=================================================================END DAY starts=======================================================//
    showEndDayWarning : function(component, event, helper) {
        component.set('v.showEndDay', true); 
        if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
            component.set("v.visitsView", false);
        }
    },
    EndDayNo : function(component, event, helper) {
        component.set('v.showEndDay',false);
        if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
            component.set("v.visitsView", true);
        }
    },
    getclockOut : function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            component.set('v.spinner',true);
            component.set('v.showEndDay',false);
            if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                component.set("v.visitsView", true);
            }
            /* var visits =  component.get('v.data.visits');
            component.set('v.noPending',true);
            for(var i = 0 ; i < visits.length ; i++){
                if(visits[i].Status__c == 'Planned' || visits[i].Status__c == 'In Progress'){
                    component.set('v.noPending','flase');
                    component.set('v.spinner',false);
                    helper.showToast("Please Act on planned/inprogress Visits","Warning");
                    return;
                }
            }  */
            
            if( component.get('v.noPending')===true){
                
                if (navigator.geolocation) {
                    navigator.geolocation.getCurrentPosition(function(positionIn){
                        console.log('positionIn-------->',positionIn)
                        component.set('v.clockOut',positionIn);
                        
                    },function(err){  
                        component.set('v.spinner',false);
                        helper.catchError(component,err,helper,'End Day');
                        
                        // helper.catchError(err,helper); 
                    },{enableHighAccuracy:true,maximumAge:0, timeout:30000} );
                    
                }
            }else{
                component.set('v.spinner',false);
            }
        }
        
    }, 
    endDayClick : function(component, event, helper) {
        var tripId = component.get("v.currentTrip.Id");
        var position = component.get('v.clockOut');
        var proto =  Object.getPrototypeOf(position);
        console.log('position----------',position);
        
        if(proto != Object.prototype){
            
            component.set('v.data.Trip.Clock_Out_Location__Latitude__s',position.coords.latitude);
            component.set('v.data.Trip.Clock_Out_Location__Longitude__s',position.coords.longitude);
        }
        else 
        {
            component.set('v.spinner',false);
            helper.showToast("Please turn on the location and end the day","info");
            return;
        }
        
        
        var endOdoMeter = component.get('v.endOdoMeter');
        if(!endOdoMeter || endOdoMeter === '' || isNaN(endOdoMeter)){
            component.set('v.spinner', false);
            helper.showToast("Please enter End Odometer Reading", "error");
            return;
        }
        var dispatchItems = component.get("v.dispatchItems");
        var hasPlanned = dispatchItems && dispatchItems.some(function(item) {
           return item.Status__c === 'Planned' || item.Status__c === 'In-Progress';
        });
        if(hasPlanned){
            component.set('v.spinner', false);
            helper.showToast("You cannot end the trip while a dispatch is still Planned", "error");
            return;
        }
        
        var action = component.get("c.getStartOdometer");
        action.setParams({
            tripId :component.get("v.currentTrip.Id"),
            titleLike: "_EndTrip"
        });
        
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === "SUCCESS"){
                var result = response.getReturnValue();
                var startOdo = result.startOdo;
                var hasEndTripFile = result.hasEndTripFile;
                
                var endOdoMeter = component.get('v.endOdoMeter');
                // ️ Warn if End Odometer <= Start Odometer
                if(endOdoMeter <= startOdo){ 
                    component.set('v.spinner', false);
                    helper.showToast("End Odometer must be greater than Start Odometer ("+ startOdo +")", "error");
                    return;
                }
                //  If file not uploaded, block save 
                if(!hasEndTripFile){
                    component.set('v.spinner', false);
                    helper.showToast("End Odometer image upload is mandatory", "error");
                    return;
                }
                
                
                // Proceed to save
                component.set('v.data.Trip.Day_ended_time__c', new Date());
                component.set('v.data.Trip.End_Odo_Meter_Reading__c', endOdoMeter);
                component.set('v.data.Trip.Status__c', 'Completed');
                helper.dailylogHandler(component, event, helper, 'endDay',tripId);
                
            } else {
                component.set('v.spinner', false);
                helper.showToast("Error fetching Start Odometer", "error");
            }
        });
        $A.enqueueAction(action);
    },
closeSummary: function(component, event, helper) {
    // Set the summary view to false and enable the trip selection view
    component.set("v.showSummary", false);
    component.set("v.visitsView", true);

    // Reset all component states to their initial values
    component.set("v.currentTrip", null);
    component.set("v.tripStarted", false);
     component.set("v.isShowAllButtons", false);
    component.set("v.selectedTripId", '');
     component.set("v.showall", false);
    component.set("v.dispatchItems", []);
    component.set("v.Daystarted", false);  // Ensures the "Start Trip" button will show again
    component.set("v.isTripCompleted", false);
    component.set("v.selecteddispatchItems", []);
    //component.set('v.currentDispatchList', []);
    component.set("v.selectedDispatch", null);
    component.set("v.showTripSelection", true);
    component.set("v.plannedCount",0);
    component.set("v.completedCount",0);
    component.set("v.inProgressCount",0);
    component.set("v.missedCount",0);

    // Clear cached localStorage
    localStorage.removeItem("data");
    
    // Reset the 'data' object to its original state
    component.set('v.data', {
        'Trip': {},
        'summaryCount': {'visitCount': 0, 'InProgress': 0, 'plannedVisits': 0, 'completedVisits': 0, 'Postponed': 0},
        'offlineRecords': 0
    });
    helper.data.dailyLog = {};
     // Reset the trip fields to their initial values (null or default values)
    var dailyLogFields = component.get("v.tripFields");
    dailyLogFields.Todays_Plan__c = null;
    dailyLogFields.Other_Plan__c = null;
    dailyLogFields.Trip_Type__c = 'Local'; // You can keep the default value here
    dailyLogFields.Vehicle_Used__c = 'Personal/own'; // You can keep the default value here
    dailyLogFields.Mode_of_transport__c = 'Bike'; // You can keep the default value here
    dailyLogFields.With_Companion__c = null;
    dailyLogFields.User__c = null;
    dailyLogFields.Start_Odo_Meter__c = null;
    dailyLogFields.With_Companion__c = null; // Duplicate, no need to set twice
    component.set("v.tripFields", dailyLogFields);
    // Re-initialize component by calling doInit to fetch fresh data
    helper.doInit(component, event, helper);
},


    
    //==================================================================END DAY ENDS=====================================================//
    
    //===========================================================misses visit========================================================//
    PostPoneClick : function(component, event, helper) {
        const today = new Date()
        today.setDate(today.getDate() + 1)
        var tomorrow = $A.localizationService.formatDate(today, "YYYY-MM-DD");
        component.set('v.Today',tomorrow);
        component.set("v.showPostpone",true);
        component.set("v.isPopup3",true);
        
    },
    closePostpone: function (component, event, helper) {
        component.set('v.data.currentvisit.PostPoned_Start_Time__c',null);
        component.set('v.data.currentvisit.Missed_PostPone_Reason__c',null);
        component.set("v.showPostpone",false);
        component.set("v.isPopup3",false);
        
    },
    doPostpone : function (component, event, helper) {
        var currentDispatch = component.get('v.currentDispatch');
          // Validate Missed Reason
    var reasonField = component.find("field");
    if (!reasonField.get("v.value") || reasonField.get("v.value").trim() === "") {
        reasonField.setCustomValidity("Please enter a missed reason before saving.");
        reasonField.reportValidity();
        helper.showToast("Please enter a missed reason before saving.", "error");
        return; // Stop execution
    } else {
        reasonField.setCustomValidity(""); // clear previous error if any
        reasonField.reportValidity();
    }
        
        // Mark as missed
        currentDispatch.Status__c = 'Missed';
        
        // Capture Date & Time
        currentDispatch.Missed_Date_And_Time__c = new Date().toISOString(); 
        
        // Capture Geo Location
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(function(position) {
                currentDispatch.Missed__Latitude__s  = position.coords.latitude;
                currentDispatch.Missed__Longitude__s = position.coords.longitude;
                
                // Save in component
                component.set('v.currentDispatch', currentDispatch);
                component.set("v.showPostpone", false);
                component.set("v.isPopup3", false);
                component.set('v.spinner', false);
                // Call Apex to save
                var action = component.get("c.updateDispatch");
                action.setParams({ dispatch: currentDispatch });
                console.log('------------------');
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    console.log('⚡ Apex Response State: ' + state);
                    if (state === "SUCCESS") {
                        console.log('=================================');
                        component.set('v.spinner', true);
                        helper.showToast('Dispatch marked as missed.', 'success');
                        $A.get('e.force:refreshView').fire();
                    } else if (state === "ERROR") {
                        var errors = response.getError();
                        console.error('❌ Apex Error:', errors);
                        helper.showToast('Failed to update dispatch: ' + (errors && errors[0] && errors[0].message), 'error');
                    } else {
                        console.warn('⚠️ Unexpected state: ', state);
                    }
                });
                $A.enqueueAction(action);
                
            }, function(error) {
                helper.showToast("Unable to capture location. Please enable GPS.", "error");
            }, { enableHighAccuracy: true, timeout: 30000 });
        } else {
            helper.showToast("Geolocation not supported on this device.", "error");
        }
    },
    
    
    //==================================================================Visit ENDS=====================================================//
    
    //============================================================toggele Buttons Change================================================
    
  sortByStatus: function(component, event, helper) {
    if (component.get('v.showall')) {
        var data = component.get("v.data");
        if (data && data.visits && Array.isArray(data.visits)) {
            var visits = data.visits;
            visits.sort(function(a, b) {
                var statusOrder = {
                    "In Progress": 0,
                    "Planned": 1,
                    "Completed": 2,
                    "Missed": 3
                };
                return statusOrder[a.Status__c] - statusOrder[b.Status__c];
            });
            component.set("v.data.visits", visits);
        } else {
            console.warn('No Trips found to sort.');
        }
    }
},

    navigatetovisit : function(component, event, helper) { 
        var target = event.currentTarget;
        var recordId = target.dataset.id;
        console.log('recordId',recordId);
        
        
        if (recordId) {
            var selectedVisit = null;
            var visits = component.get('v.dispatchItems');
            console.log('visits: ' + JSON.stringify(visits));

            
            for (var i = 0; i < visits.length; i++) {
                if (visits[i].Id === recordId) {
                    selectedVisit = visits[i];
                    break;
                }
            }
            console.log('-------------');
            
            if (selectedVisit) {
                component.set('v.currentDispatch', selectedVisit);
                component.set('v.currentDispatchList', [selectedVisit]); // 🔥 show only selected
                component.set('v.showall', false); // 🔥 hide the full list
            }
            
            // Date logic
            var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
            
            console.log('Trip_Date__c raw:', selectedVisit.Trip__r.Trip_Date__c);
            if (selectedVisit.Trip__r.Trip_Date__c) {
                var tripDate = new Date(selectedVisit.Trip__r.Trip_Date__c);
                var visitDate = $A.localizationService.formatDate(tripDate, "YYYY-MM-DD");
                console.log('Formatted Trip Date:', visitDate);
                
                var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
                //component.set('v.todayVisit', visitDate === today);
                component.set('v.todayVisit', true);
            } else {
                console.warn('Trip_Date__c is null or invalid');
                component.set('v.todayVisit', false);
            }
        }
    },
    
    
    //===============================================================CHECK IN CHECK OUT ===============================================//
  	//View Items
    getCheckin: function(component, event, helper) {
        var visits = component.get('v.currentDispatchList');
        component.set('v.spinner', true);
        var recordId = visits[0].Id; // Assuming there's at least one visit
        component.set("v.dispatchItemPopup", true);
        component.set('v.spinner', true);
        helper.fetchDispatchItems(component, recordId);
        component.set("v.visitsView", false);
        component.set('v.spinner', false);
    },
    //Check in click
    makeCheckin : function(component, event, helper) {
        var currentDispatch = component.get('v.currentDispatch');
        var visits = component.get('v.dispatchItems');
        console.log('visits=======>'+visits);
        
        if (!currentDispatch) {
            helper.showToast("No dispatch found to check in.", "error");
            return;
        }
        
        // 1. Check if another dispatch is already In-Progress
        var inProgress = visits.some(function(d) {
            return d.Status__c === 'In-Progress' && d.Id !== currentDispatch.Id;
        });
        
        if (inProgress) {
            helper.showToast(" You can't check in while another Dispatch is in progress.", "warning");
            return;
        }
        
        component.set('v.spinner',true);
        if (navigator.geolocation){
            
            navigator.geolocation.getCurrentPosition(function(positionIn){
                component.set('v.checkedIn',positionIn);
                
            },function(err){  
                component.set('v.spinner',false);
                helper.catchError(component,err,helper,'Check In'); 
            },{enableHighAccuracy:true,maximumAge:0, timeout:40000} );
            
        }
        
        
    },
    
    checkinClick : function(component, event, helper) {
        var position = component.get('v.checkedIn');
        var proto =  Object.getPrototypeOf(position);
        var currentDispatch = component.get('v.currentDispatch');
        
        // Update Dispatch fields
        if(proto != Object.prototype){
            currentDispatch.Status__c = 'In-Progress';
            currentDispatch.check_In_Time_And_Date__c = new Date().toISOString();
            currentDispatch.Checkin_Location__Latitude__s = position.coords.latitude;
            currentDispatch.Checkin_Location__Longitude__s = position.coords.longitude;
        }
        
        component.set('v.currentDispatch', currentDispatch);
        
        // Call Apex to persist
        var action = component.get("c.updateDispatch");
        action.setParams({ dispatch: currentDispatch });
        
        action.setCallback(this, function(response) {
             component.set("v.spinner", true);// hide spinner after response
            
            var state = response.getState();
            if (state === "SUCCESS") {
                helper.showToast("Dispatch checked in successfully!", "success");
                
                // 3. Open popup and fetch items
                var recordId = currentDispatch.Id;
                component.set("v.dispatchItemPopup", true);
                component.set("v.visitsView", false);
                helper.fetchDispatchItems(component, recordId);
                 component.set("v.spinner", false);
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error('Apex Error:', errors);
                helper.showToast("Failed to check in: ", "error");
            }
        });
        $A.enqueueAction(action);

    },
    
    getCheckout: function(component, event, helper) {
        
        var comments = component.get('v.data.currentvisit.Comments__c');
        if (comments == '' || comments == undefined || comments == null) {
            helper.showToast("Please enter a comment", "Warning");
        }
        else
        {
            if (window.navigator.onLine) {
                var action = component.get("c.isFileUploaded");
                action.setParams({
                    'visitId': component.get('v.data.currentvisit.Id'),
                });
                action.setCallback(this, function(response) {
                    if (response.getState() == "SUCCESS") {
                        var result = response.getReturnValue();
                        if (result) {
                            helper.showToast("Please upload image to checkout", "Warning");
                        } else {
                            component.set('v.spinner', true);
                            
                            if (navigator.geolocation) {
                                window.scroll(0, 0);
                                helper.getLocationHandler(component, event, helper);
                            } else {
                                helper.showToast("Geo Location is not supported", "Error");
                            }
                        }
                    }
                    component.set('v.spinner', false);
                });
                $A.enqueueAction(action);
            } 
            else 
            {
                
                component.set('v.spinner', true);
                if (navigator.geolocation) {
                    window.scroll(0, 0);
                    helper.getLocationHandler(component, event, helper);
                    
                } else {
                    helper.showToast("Geo Location is not supported", "Error");
                }
            }
        }
    },
    
    checkoutClick : function(component, event, helper) {
        
        var visits = component.get('v.data.visits');
        var cv = component.get('v.data.currentvisit');
        var position = component.get('v.checkedOut');
        var proto =  Object.getPrototypeOf(position);
        if(visits){
            for(var i = 0; i < visits.length; i++){
                
                if(visits[i].EId__c == component.get('v.data.currentvisit.EId__c')){
                    visits[i].Actual_End_Time__c = new Date();
                    visits[i].Status__c = 'Completed';
                    // visits[i].TA_DA_Applicable__c = cv.TA_DA_Applicable__c;
                    if(proto != Object.prototype){
                        visits[i].Clockout_Latitude__c = position.coords.latitude;
                        visits[i].Clockout_Longitude__c = position.coords.longitude;
                    }
                    visits[i].Comments__c = cv.Comments__c;
                    visits[i].OrderCreated__c = cv.OrderCreated__c;
                    break;
                }
            }
        }
        //component.set('v.spinner',true);
        component.set('v.showPhotos',false);
        component.set('v.data.currentvisit.Actual_End_Time__c',new Date());
        component.set('v.data.currentvisit.Status__c','Completed');
        component.set('v.data.summaryCount.InProgress',component.get('v.data.summaryCount.InProgress')-1);
        component.set('v.data.summaryCount.completedVisits',component.get('v.data.summaryCount.completedVisits')+1);
        
        helper.checkHandler(component,event,helper,'checkout');
        helper.checkOnline(component, event, helper);
        
        
    },
    
    //===========================================================ImagePopup Starts========================================================//
    OpenImagePopUp : function(component, event, helper) 
    {
        component.set("v.imageUrl", "https://media.gettyimages.com/id/157472912/photo/ice-cream-composition-on-a-bowl.jpg?s=2048x2048&w=gi&k=20&c=Puq9KCZvIgad2mKvESyTqwxgepXBqCj7ma4HDs8ttxY=");
        component.set("v.ImagePopup", true);
    },
    closePopup : function(component, event, helper) 
    {
        component.set("v.ImagePopup", false);
        // Close the popup
        component.set("v.imageUrl", "");
    },
    //============================================================================= ImagePopup ENds===========================================//
    
    //=======================================================================Sync=============================================================//
    syncNow : function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast("No internet connection, Please turn on the internet connection and tap on sync button","info");
        }else{
            
            if(component.get('v.data.offlineRecords') == 0){
                helper.showToast("No offline data to sync","info");
            }else{
                component.set('v.spinner',true);
                helper.offlinedata(component, event, helper); 
            }
            
        }     
        
    },  
    //=========================================================================sync End==========================================================//
    
    
    //===========================================================LOCATION UPDATE starts==========================================================//
    locationUpdateNo : function(component, event, helper){
        component.set('v.spinner',true);
        component.set('v.NewVisitButtonDisable',false);
        component.set('v.showLocationUpdate',false);
        helper.doInitHelper(component,event,helper);
        //component.set('v.spinner',false);
    },
    locationUpdateYes : function(component, event, helper){
        component.set('v.spinner',true);
        component.set('v.NewVisitButtonDisable',false);
        component.set('v.showLocationUpdate',false);
        helper.updateCheckInStoreLocation(component,event,helper,'checkin');
        //component.set('v.spinner',false);
    },
    //============================================================LOCATION UPDATE ends============================================================//
    
    onClickLead: function(component, event, helper){
        var message = event.getParam("value");
        var Id =event.getParam("Id");
        var Name =event.getParam("Name");
        if(message == "cancelPopup"){
            component.set('v.isNewCreateLead',false);
            
        }
        else if(message == "SaveLead"){
            component.set('v.textSearch',Name);
            component.set('v.visit.Lead__c',Id);
            component.set('v.visit.AccountName__c',Name);
            component.set('v.isNewCreateLead',false);
        }
    }, 
    getOutstand: function(component, event, helper){
        if(!window.navigator.onLine ){
            helper.showToast('You are offline!','info');
        }
        else
        {
            
            
            component.set('v.outstandingList','');
            component.set('v.Totaloutstanding','');
            component.set("v.visitsView", false);
            component.set('v.outstandPopup',true);
            component.set('v.spinner',true);
            var acc=component.get('v.data.currentvisit.Account1__c');
            
            var action=component.get("c.getOutstandings");
            action.setParams({'prtyId':  acc
                             })
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    component.set('v.outstandingList',retValue.outstanding);
                    component.set('v.Totaloutstanding',retValue.TotalOutstanding);
                    component.set('v.spinner',false);
                    
                }
            });
            $A.enqueueAction(action);
        }
        
    },
    
    cancelOutstand: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.outstandPopup',false);
    },
    openDispatchItemPopup: function(component, event, helper) {
        // component.set("v.visitsView", false);
        // Get clicked item from aura:id if needed, or pass item directly in list iteration
        var recordId = event.target.getAttribute("data-id");
        console.log('recordId',recordId);
        // Get the full dispatch item list from the component
        var dispatchItems = component.get("v.dispatchItems");
        console.log('dispatchItems',dispatchItems);
        
        // Find the selected item from the list
        var selected = dispatchItems.find(function(item) {
            return item.Id === recordId;
        });
        
        console.log('Selected Item:', selected);
        
        console.log('recordId',recordId);
        component.set("v.selectedDispatchItem", selected);
        
        console.log('selected',selected);
        
        //component.set("v.dispatchItemPopup", true);
        //helper.fetchDispatchItems(component, recordId);
    },
    cancelDispatchItems: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.dispatchItemPopup',false);
        
    },
   saveDispatchItems: function(component, event, helper) {
    component.set("v.spinner", true);
    
    let items = component.get("v.selecteddispatchItems");
    let dispatch = component.get("v.selectedDispatch");
    dispatch.Status__c = 'Completed';
    
    //  Step 1: Validate return fields & quantities
    let returnItems = []; // collect only items with Reason_For_Return__c
    for (let i = 0; i < items.length; i++) {
        let itm = items[i];

      
        // Delivered Qty > Dispatch Qty validation
        if (itm.Received_Quantity__c > itm.Dispatch_Quantity__c) {
            component.set("v.spinner", false);
            
            // Mark this row as invalid
            itm.hasError = true;
            component.set("v.selecteddispatchItems", items); // refresh view
            
            helper.showToast(
                "Delivered Quantity cannot be greater than Dispatch Quantity for item: " + itm.Product_Name__c,
                "error"
            );
            return;
        } else {
            itm.hasError = false; // reset if valid
        }


        if (itm.Reason_For_Return__c) {
            returnItems.push(itm); // only these need file check

            if (!itm.Returned_Quantity__c || itm.Returned_Quantity__c <= 0) {
                component.set("v.spinner", false);
                 itm.hasError = true;
                helper.showToast("Returned Quantity is required for item: " + itm.Product_Name__c, "error");
                return;
            }
             //  Returned Qty > Dispatch Qty check
            if (itm.Returned_Quantity__c > itm.Dispatch_Quantity__c) {
                component.set("v.spinner", false);
                itm.hasError = true;
                helper.showToast(
                    "Returned Quantity cannot be greater than Dispatch Quantity for item: " + itm.Product_Name__c,
                    "error"
                );
                return;
            }
            if (!itm.Remarks__c || itm.Remarks__c.trim() === '') {
                component.set("v.spinner", false);
                 itm.hasError = true;
                helper.showToast("Remarks are required for item: " + itm.Product_Name__c, "error");
                return;
            }
        }
    }
    
    //  Step 2: If no return items, skip file check and directly save
    if (returnItems.length === 0) {
        helper.saveDispatch(component, items, dispatch, event);
        return;
    }
    
    //  Step 3: Check if files uploaded for returned items
    let itemIds = returnItems.map(itm => itm.Id);
    let fileCheckAction = component.get("c.checkFilesForItems");
    fileCheckAction.setParams({ itemIds: itemIds });
    
    fileCheckAction.setCallback(this, function(resp) {
        let state = resp.getState();
        if (state === "SUCCESS") {
            let fileStatusMap = resp.getReturnValue();
            
            for (let i = 0; i < returnItems.length; i++) {
                let itm = returnItems[i];
                if (!fileStatusMap[itm.Id]) {
                    component.set("v.spinner", false);
                     itm.hasError = true;
                    helper.showToast("File upload is mandatory for returned item: " + itm.Product_Name__c, "error");
                    return;
                }
            }
            
            //  Proceed with save
            helper.saveDispatch(component, items, dispatch, event);
            
        } else {
            component.set("v.spinner", false);
            console.error("Error checking files: ", resp.getError());
            helper.showToast("Failed to validate file uploads.", "error");
        }
    });
    
    $A.enqueueAction(fileCheckAction);
},

    
    
    
    openTripExpense: function (component, event, helper) {
        $A.createComponent(
            "c:redirectToTripExpenseNew", // your component name
            {
                "recordId": component.get("v.currentTrip.Id"),
                 "operationName": 'Mytrip'
                // or v.currentDispatch.Id if trip Id is stored there
            },
            function (content, status) {
                if (status === "SUCCESS") {
                    var modalBody;
                    modalBody = content;
                    component.find("overlayLib").showCustomModal({
                        header: "Add Expense Items",
                        body: modalBody,
                        showCloseButton: true,
                        closeCallback: function () {
                            console.log("Modal closed");
                        }
                    });
                }
            }
        );
    },
    handleReasonChange : function(component, event, helper) {
        console.log('hi');
        var selectedReason = event.getSource().get("v.value");
        console.log('entered');
        var index = event.getSource().get("v.name"); // use indexVar as name in lightning:select
        console.log('entered1',index);
        var items = component.get("v.selecteddispatchItems");
        console.log('entered',items);
        items[index].Reason_For_Return__c = selectedReason;
        console.log('selectedReason',selectedReason);
        console.log('Selected Reason:', selectedReason, '→ Record Id:', items[index].Id);
        
        // toggle boolean
        if(selectedReason === 'Shortage' || selectedReason === 'Damage' || selectedReason === 'Distributor returned'){
            items[index].showReturnFields = true;
        } else {
            items[index].showReturnFields = false;
            items[index].Returned_Quantity__c = null;
            items[index].Remarks__c = '';
            items[index].Received_Quantity__c = items[index].Dispatch_Quantity__c;
        }
        component.set("v.selecteddispatchItems", items);
    },
    handleReturnQtyChange: function(component, event, helper) {
    var index = event.getSource().get("v.name"); // get index from aura:iteration
    var items = component.get("v.selecteddispatchItems");
    var item = items[index];

    var returnedQty = parseFloat(item.Returned_Quantity__c) || 0;
    var dispatchQty = parseFloat(item.Dispatch_Quantity__c) || 0;

   
        item.Received_Quantity__c = dispatchQty - returnedQty;
    

    items[index] = item;
    component.set("v.selecteddispatchItems", items);
},
    goToNextStep: function(component, event, helper) {
    component.set("v.currentStep", 2);
},

goToPreviousStep: function(component, event, helper) {
    component.set("v.currentStep", 1);
},
      // newly added code on 23/10/25 for multiple trips
// Add this new function
// Add this new function

    
    showTripSelectionModal: function(component, event, helper) {
        component.set("v.showTripSelection", true);
        helper.fetchTrips(component, event, helper);
    },
    // Add to your controller:
handleTripSelectionCard: function(component, event, helper) {
    var selectedId = event.currentTarget.getAttribute('data-id');
    component.set('v.selectedTripId', selectedId);
  //helper.handleTripSelection(component, event, helper);

},
    handleTripSelection: function(component, event, helper) {
        
        helper.handleTripSelection(component, event, helper);
    },

handleCancel: function(component, event, helper) {
    component.set('v.showTripSelection', false);
    component.set('v.selectedTripId', null);
     component.set("v.visitsView", true);
        //$A.get('e.force:refreshView').fire();
}

    


    
    
})