({
    data:{
        'Trip': {}, 
        'summaryCount':{'visitCount' : 0,'InProgress' : 0,'plannedVisits' : 0, 'completedVisits' : 0,'Postponed':0},
        'offlineRecords':0
    },
    doInitHelper : function(component,event,helper,tripId) {
        component.set('v.spinner',true);
        console.log('entered upon saving dispatch');
        if (!component.get("v.selectedTripId")) {
            console.log("No trip selected yet. Opening trip selection modal.");
            component.set("v.showTripSelection", true);
        } else {
            console.log("Trip already selected with ID:", component.get("v.selectedTripId"));
            console.log("Trip selection modal will not open.");
        }

        if(!window.navigator.onLine){
            component.set('v.data',  JSON.parse( localStorage.getItem("data") ) );
            var data = JSON.parse( localStorage.getItem("data"));
            var offlinedata = 0;
            if(data == null || data == '' || data == 'null'){
                offlinedata = 0;
            }else{
                offlinedata=data.offlineRecords;
                if(offlinedata != null || offlinedata !=0 ||offlinedata !='' ){
                    component.set('v.spinner',false);
                    component.set('v.offlineCount',offlinedata);
                    component.set('v.onlineStatus',false);
                }
            }
        }else{
            var data = JSON.parse( localStorage.getItem("data"));
            var offlinedata = 0;
            if(data == null || data == '' || data == 'null'){
                offlinedata = 0;
            }else{
                offlinedata=data.offlineRecords;
            }
            if(offlinedata == null || offlinedata ==0 ||offlinedata =='' ){
                var action=component.get("c.AllRecords");
                 action.setParams({
            'tripId': tripId  // Pass trip ID to Apex
        });
                action.setCallback(this,function(response){ 
                    if(response.getState() == "SUCCESS"){ 
                        var retValue = response.getReturnValue();
                        component.set('v.isLeave',retValue.isLeave);
                        helper.data.dailyLog  = retValue.DailyLog;
                        
                        helper.data.visits  = retValue.TodaysVisits;
                        helper.data.products  = retValue.AllProducts;
                        component.set('v.FilteredProducts',retValue.AllProducts);
                        component.set('v.OrginalListProducts',retValue.AllProducts);
                        helper.data.ProductCate = retValue.ProductCategory;
                        helper.data.Dealer = retValue.Dealer;
                        helper.data.Distributor = retValue.Distributor;
                        helper.data.lead = retValue.lead;
                        helper.data.Site = retValue.Sites;
                        helper.data.ModrenTrade = retValue.ModrenTrade;
                        component.set('v.SiteList',retValue.Sites);
                        component.set('v.SchemeList',retValue.Schemes);
                        component.set('v.customerPrefList',retValue.customerPref);
                        component.set('v.Competitors',retValue.Competitors);
                        
                        helper.data.orderitems  = retValue.OrderItem;
                        helper.data.order = retValue.Orders;
                        // component.set('v.PriceBookItemsList',retValue.priceBookItems);
                        
                        /* Setting picklist values */
                        component.set('v.uoms',retValue.UOM);
                        component.set('v.complaintTypes',retValue.ComplanitTypes);
                        component.set('v.todaysPlan',retValue.TodayPlan);
                        component.set('v.TripType',retValue.TripType);
                        component.set('v.VehiclUsed',retValue.VehiclUsed);
                        component.set('v.personalTransport',retValue.ModeOfTransportPersonal);
                        component.set('v.publicTransport',retValue.ModeOfTransportPublic);
                        component.set('v.ModeOfTransport',retValue.ModeOfTransport);
                        //component.set('v.WithCompanion',retValue.WithCompanion);
                        component.set('v.compOfferList',retValue.compOfferList);
                        component.set('v.compBordDis',retValue.compBordDis);
                        component.set('v.user',retValue.User);
                        
                        // 👉 Now fetch the assigned trip
                        var tripAction = component.get("c.getTodayTripWithDispatchSummary");
                           tripAction.setParams({
            'tripId': tripId  // Pass trip ID to Apex
        });
                        tripAction.setCallback(this, function(tripResponse) {
                            component.set('v.spinner', false);
                            
                            if (tripResponse.getState() === "SUCCESS") {
                                var tripResult = tripResponse.getReturnValue();
                                
                                if (tripResult.trip) {
                                    component.set("v.currentTrip", tripResult.trip);
                                   component.set("v.selectedTripId", tripResult.trip.Id);
                                    component.set("v.tripStarted", true);
                                    
                                    var summary = tripResult.dispatchSummary || {};
                                    component.set("v.plannedCount", summary['Planned'] || 0);
                                    component.set("v.completedCount", summary['Completed'] || 0);
                                    component.set("v.inProgressCount", summary['In-Progress'] || 0);
                                    component.set("v.missedCount", summary['Missed'] || 0);
                                    
                                    component.set("v.dispatchItems", tripResult.items || []);
                                    console.log('Dispatch Items:', tripResult.items);
                                    
                                } else {
                                   
                                    component.set("v.currentTrip", null);
                                    component.set("v.tripStarted", false);
                                    component.set("v.dispatchItems", []);
                                    component.set("v.plannedCount", 0);
                                    component.set("v.completedCount", 0);
                                    component.set("v.inProgressCount", 0);
                                    component.set("v.missedCount", 0);
                                }
                                
                                // <--- ADDED LOGIC HERE: Set Daystarted based on dailyLog.Day_started_time__c
                                var dailyLog = helper.data.dailyLog;
                                if (dailyLog && dailyLog.Day_started_time__c) {
                                    component.set('v.Daystarted', true);
                                } else {
                                    component.set('v.Daystarted', false);
                                }
                                // <--- END ADDED LOGIC
                                // 
                                //  NOW CHECK TRIP MODAL
                                if (!component.get("v.selectedTripId")) {
                                    console.log("No trip selected yet. Opening trip selection modal.");
                                    component.set("v.showTripSelection", true);
                                } else {
                                    console.log("Trip already selected with ID:", component.get("v.selectedTripId"));
                                    console.log("Trip selection modal will not open.");
                                }
                                
                            
                                
                            } else {
                                helper.showToast("Error fetching trip.", "error");
                            }
                        });
                        
                        $A.enqueueAction(tripAction);
                        
                        component.set('v.visitFor',retValue.visitFor);
                        component.set('v.grpName',retValue.grpName);
                        component.set('v.isShowAllButtons',true);
                        /* End*/
                        
                        component.set('v.data',helper.data);
                        component.set('v.spinner',false);
                        localStorage.setItem("data",   JSON.stringify(helper.data)   ); 
                        var dailyData = component.get('v.data.dailyLog');
                        var todayVisit = component.get('v.data.visits');
                        if(dailyData.Id == undefined && todayVisit.length != 0){
                            component.set('v.pastVisit',true);
                        }
                        helper.visitsCount(component,event,helper);
                        
                    }else {
                        console.error("Error fetching records: " + state);
                    }
                    
                });
                $A.enqueueAction(action); 
                
            }else{
                // alert(offlinedata);
                helper.offlinedataInDoint(component, event, helper);
            }
        }
    },
    
    
    offlinedataInDoint: function(component,event,helper) {
        var data = JSON.parse( localStorage.getItem("data"));
        //JSON.parse( localStorage.getItem("data")
        if(window.navigator.onLine ){
            //alert(JSON.stringify(data.Stocks));
            var action1 =component.get("c.upsertData");
            
            action1.setParams({'visitList':  JSON.stringify(data.visits),
                               'dailylog':data.dailyLog,
                               'Competitions':JSON.stringify(data.Competitions),
                               'Stocks':JSON.stringify(data.Stocks),
                               'Ticket':JSON.stringify(data.Ticket),
                               'Payment':JSON.stringify(data.Payment),
                              })
            action1.setCallback(this,function(response){
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    helper.data.dailyLog  = retValue.DailyLog;
                    helper.data.visits  = retValue.TodaysVisits;
                    helper.data.Competitions  = [];
                    helper.data.Stocks  = [];
                    helper.data.Ticket  = [];
                    helper.data.Payment  = [];
                    //helper.data.accounts  = retValue.accounts;
                    //helper.data.products  = retValue.products;
                    component.set('v.data',helper.data);
                    component.set('v.spinner',false);
                    helper.data.offlineRecords = 0;
                    localStorage.setItem("data",   JSON.stringify(helper.data)   );
                    component.set('v.onlineStatus',true);
                    component.set('v.offlineCount',0); 
                    component.set('v.textSearch','');
                    //component.set('v.data.offlineRecords',0);
                    
                    helper.visitsCount(component,event,helper);
                    
                    //if they did Some Operation in Offline And they haven't Synced but Refreshed on that 
                    //we need to sync after syncing we are getting all the data for my visit
                    helper.doInitHelper(component, event, helper);
                    helper.showToast("Offline Data Sync finished successfully","Success");
                }
            });
            $A.enqueueAction(action1);
        }
        
    },
    
    visitsCount : function(component,event,helper){
        var data = component.get('v.data.visits');
        const propOwn = Object.getOwnPropertyNames(data);
        component.set('v.data.summaryCount.visitCount',propOwn.length-1);
        
        var count =0;
        var count1 =0;
        var count2 =0;
        var count3 =0;
        for(var i=0;i<data.length; i++){ 
            if(data[i].Status__c ==='Planned' ){
                count = count+1;
            }else if(data[i].Status__c ==='Completed'){
                count1 = count1+1;
            }else if(data[i].Status__c ==='In Progress'){
                count2 = count2+1;
            }else if(data[i].Status__c ==='Missed'){
                count3 = count3+1;
            } 
        }
        if(count2 !=0){
            for(var i=0;i<data.length; i++){ 
                if(data[i].Status__c ==='In Progress' ){
                    component.set('v.data.currentvisit',data[i]); 
                    //helper.getTodaysOrders(component,event,helper); 
                    break;
                }}
        }else if(count !=0){
            for(var i=0;i<data.length; i++){ 
                if(data[i].Status__c ==='Planned' ){
                    component.set('v.data.currentvisit',data[i]); 
                    //helper.getTodaysOrders(component,event,helper); 
                    break;
                }}
        }else{
            component.set('v.data.currentvisit','');
        }
        var ph= component.get('v.data.currentvisit.Account1__r.Phone');
        var tel = 'tel:'+ph;
        component.set('v.Phone',tel);
        component.set('v.data.summaryCount.plannedVisits',count);
        component.set('v.data.summaryCount.completedVisits',count1);
        component.set('v.data.summaryCount.InProgress',count2);
        component.set('v.data.summaryCount.Postponed',count3);
    },
    updateCurrentVisit : function(component,event,helper){
        
        if(component.get('v.data.currentvisit.Status__c')==='Completed' || component.get('v.data.currentvisit')=='' ){
            
            var data = component.get('v.data.visits');
            for(var i=0;i<data.length; i++){ 
                if(data[i].Status__c ==='Planned' ){
                    component.set('v.data.currentvisit',data[i]);
                    break;
                }
            }
        }
        if(component.get('v.data.currentvisit.Status__c')==='In Progress' ){
            
            var data = component.get('v.data.visits');
            for(var i=0;i<data.length; i++){ 
                if(data[i].Status__c ==='In Progress' ){
                    component.set('v.data.currentvisit',data[i]);
                    break;
                }
            }
            
        }
    },
    catchError : function(component,error,helper,act) {
        
        switch(error.code)
        {
            case error.TIMEOUT:
                component.set('v.StartButtonDisable',false);
                //helper.showToast("The request to get user location has aborted as it has taken too long.");
                //alert('act:'+act)
                if(act === 'Start Day'){
                    //component.set('v.clockIn',{});
                    component.set('v.spinner',false);
                    helper.showToast("Please turn on the location and start the day","info");
                    return;
                }
                else if(act === 'End Day'){
                    //component.set('v.clockOut',{});
                    component.set('v.spinner',false);
                    helper.showToast("Please turn on the location and end the day","info");
                    return;
                }
                    else if(act === 'Check In'){    
                        //component.set('v.checkedIn',{});
                        component.set('v.spinner',false);
                        helper.showToast("Please turn on the location and do check in","info");
                        return;
                    }
                        else if(act === 'Check Out'){ 
                            //component.set('v.checkedOut',{});
                            component.set('v.spinner',false);
                            helper.showToast("Please turn on the location and do check out","info");
                            return;
                        }
                
                break;
            case error.POSITION_UNAVAILABLE:
                helper.showToast("Location information is not available.");
                break;
            case error.PERMISSION_DENIED:
                helper.showToast("Permission to share location information has been denied!");
                
                break;
            default:
                helper.showToast("An unknown error occurred.");
        }
    },
    
   dailylogHandler: function(component, event, helper, Val, tripId) {
    var data = JSON.parse(JSON.stringify(component.get('v.data')));
    
    if (!window.navigator.onLine) {
        component.set('v.spinner', false);
        if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
            component.set("v.visitsView", true);
        }
    } else {
        component.set('v.spinner', true);
        component.set('v.showall', true);
        
        var action2 = component.get("c.upsertDailyLog");
        action2.setParams({
            'dailylog': data.Trip,
            'Operation': Val,
            'Companions': component.get('v.unSavedUsers'),
            'tripId': tripId
        });
        
        action2.setCallback(this, function(response) {
            if (response.getState() === "SUCCESS") {
                component.set('v.unSavedUsers', []);
                var result = response.getReturnValue();
                component.set('v.data.dailyLog', result.Dailylog);
                helper.data.dailylog = result.Dailylog;
                component.set('v.data', helper.data);
                
                if (result.IsSuccess === 'true') {
                    if (component.get('v.data.dailyLog.Day_ended_time__c') == null) {
                        component.set('v.Daystarted', true);
                        helper.showToast("Trip started", "Success");
                    } else {
                        component.set('v.Daystarted', false);
                        helper.showToast("Trip ended", "Success");
                        component.set('v.tripSummary', component.get('v.data.dailyLog'));
                        component.set('v.showSummary', true);
                    }
                    
                    // DON'T show trip selection after save - keep current trip
                    var tripAction = component.get("c.getTodayTripWithDispatchSummary");
                    tripAction.setParams({
                        'tripId': tripId
                    });
                    
                    tripAction.setCallback(this, function(tripResponse) {
                        component.set('v.spinner', false);
                        
                        if (tripResponse.getState() === "SUCCESS") {
                            var tripResult = tripResponse.getReturnValue();
                            
                            if (tripResult.trip) {
                                component.set("v.currentTrip", tripResult.trip);
                                component.set("v.selectedTripId", tripResult.trip.Id);
                                component.set("v.tripStarted", true);
                                
                                var summary = tripResult.dispatchSummary || {};
                                component.set("v.plannedCount", summary['Planned'] || 0);
                                component.set("v.completedCount", summary['Completed'] || 0);
                                component.set("v.inProgressCount", summary['In-Progress'] || 0);
                                component.set("v.missedCount", summary['Missed'] || 0);
                                
                                component.set("v.dispatchItems", tripResult.items || []);
                                
                                // Check if trip is completed
                                var isTripCompleted = tripResult.trip.Day_ended_time__c != null;
                                component.set('v.isTripCompleted', isTripCompleted);
                            }
                        } else {
                            helper.showToast("Error fetching trip.", "error");
                        }
                    });
                    
                    $A.enqueueAction(tripAction);
                } else if (result.IsSuccess === 'daystarted') {
                    helper.showToast("No Trip For Today. Please refresh and check again", "info");
                    component.set('v.spinner', false);
                } else if (result.IsSuccess === 'endstarted') {
                    helper.showToast("Trip already Ended. Please refresh and check again", "info");
                    component.set('v.spinner', false);
                } else {
                    helper.showToast("Please refresh and try again to perform action", "info");
                    component.set('v.spinner', false);
                }
            } else {
                helper.showToast("Please refresh and try again to perform action", "info");
                component.set('v.unSavedUsers', []);
                component.set('v.spinner', false);
            }
        });
        
        $A.enqueueAction(action2);
    }
},
    getLocationHandler: function(component,event,helper) {
        component.set('v.spinner',true);
        navigator.geolocation.getCurrentPosition(
            function(position) {
                component.set('v.checkedOut', position);
            },
            function(err) {
                component.set('v.spinner', false);
                window.scroll(0, 1800);
                helper.catchError(component, err, helper, 'Check Out');
            }, {
                enableHighAccuracy: true,
                maximumAge: 0,
                timeout: 40000
            }
        );
    },
    
    checkOnline : function(component, event, helper){
        
        if(!window.navigator.onLine ){
            var count = component.get('v.offlineCount');
            component.set('v.offlineCount',count+1);
            component.set('v.onlineStatus',false);
            helper.data.offlineRecords =count+1;
            component.set('v.data',  helper.data);
            window.localStorage.setItem("data",  JSON.stringify(helper.data));
            
        }
    },
    
    checkOnlineVisit : function(component, event, helper){
        
        if(!window.navigator.onLine ){
            var count = component.get('v.offlineCount');
            component.set('v.offlineCount',count+1);
            component.set('v.onlineStatus',false);
            helper.data.offlineRecords =count+1;
            component.set('v.data',  helper.data);
            window.localStorage.setItem("data",  JSON.stringify(helper.data));
            
        }
    },
    
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message
        });
        toastEvent.fire();
    },
    
    
    loadStatusOptions: function (component) {
        let action = component.get("c.getStatusPicklistValues");
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                let values = response.getReturnValue();
                let opts = [];
                for (let i = 0; i < values.length; i++) {
                    opts.push({ label: values[i], value: values[i] });
                }
                component.set("v.statusOptions", opts);
            } else {
                console.error("Failed to load picklist values");
            }
        });
        $A.enqueueAction(action);
    },
    fetchDispatchItems: function(component, recordId) {
        component.set('v.spinner', true);
        
        var action = component.get("c.getDispatchWithItems");
        action.setParams({
            dispatchId: recordId
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                
                // Default Delivered Quantity = Dispatch Quantity if not already set
                var items = result.items || [];
                items.forEach(function(item) {
                    if (!item.Received_Quantity__c || item.Received_Quantity__c === 0) {
                        item.Received_Quantity__c = item.Dispatch_Quantity__c;
                    }
                });
                
                component.set("v.selectedDispatch", result.dispatch);
                component.set("v.selecteddispatchItems", items);
                
                component.set('v.spinner', false);
            } else {
                console.error("Failed to fetch dispatch items");
                component.set('v.spinner', false);
            }
        });
        
        $A.enqueueAction(action);
    },
saveDispatch: function(component, items, dispatch, event) {
    let tripId = component.get("v.selectedTripId");
    let action = component.get("c.saveDispatchDetails");
    action.setParams({
        itemList: items,
        dispatch: dispatch
    });
    
    action.setCallback(this, function(response) {
        component.set("v.spinner", false);
        let state = response.getState();
        if (state === "SUCCESS") {
            this.showToast("Dispatch details saved successfully.", "success");
            component.set("v.dispatchItemPopup", false);
            component.set("v.visitsView", true);
           component.set('v.showall', true);
            
            // DON'T show trip selection modal - keep current trip
            // Just refresh the data for current trip
            this.doInitHelper(component, event, this, tripId);
        } else {
            console.error("Error saving dispatch items: ", response.getError());
            this.showToast("Failed to save dispatch details.", "error");
        }
    });
    
    $A.enqueueAction(action);
},

fetchTrips: function(component, event, helper) {
    var action = component.get("c.getUserTrips");
    
    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var trips = response.getReturnValue();
            component.set('v.spinner', false);
            
            if (trips && trips.length > 0) {
                let activeTripId = null;
                
                trips.forEach(trip => {
                    if (trip.Day_started_time__c && !trip.Day_ended_time__c) {
                        activeTripId = trip.Id;
                    }
                    
                    if (trip.Day_ended_time__c) {
                        trip.statusColor = 'green';  
                    } else if (!trip.Day_started_time__c) {
                        trip.statusColor = 'orange';  
                    } else {
                        trip.statusColor = 'blue';   
                    }
                });
                
                trips.sort((a, b) => {
                    if (a.Id === activeTripId) return -1;
                    if (b.Id === activeTripId) return 1;
                    return 0;
                });
                
                component.set('v.tripList', trips);
                component.set('v.showTripSelection', true);
                
                if (activeTripId) {
                    component.set('v.selectedTripId', activeTripId);
                    component.set('v.disableSelection', true);
                } else {
                    component.set('v.disableSelection', false);
                }
                
            } else {
                helper.showToast('No trips found for current user.', 'info');
            }
        } else {
            helper.showToast('Error fetching trips.', 'error');
            component.set('v.spinner', false);
        }
    });
    
    $A.enqueueAction(action);
},
    
doInit: function(component, event, helper) {
    var formFactors = $A.get("$Browser.formFactor");
    component.set('v.formFactor', formFactors);
    component.set('v.spinner', true);

    var usedid = $A.get("$SObjectType.CurrentUser.Id");
    var res = usedid.substr(10, 8);
    var d = new Date();
    var EIdFormat = res + d.getFullYear() + d.getMonth() + d.getDate() + d.getHours() + d.getMinutes();
    component.set('v.Today', d.toISOString());
    component.set('v.EIdFormat', EIdFormat);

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
     // newly added code on 23/10/25 for multiple trips
// Add this new function
// Add this new function
   handleTripSelection: function(component, event, helper) {
    var tripId = component.get('v.selectedTripId');
    
    if (!tripId || tripId === '') {
        helper.showToast('Please select a trip', 'warning');
        return;
    }
    
    var trips = (component.get("v.tripList") || []).filter(t => t);
    if (!trips.length) {
        helper.showToast('No trips found. Please refresh or try again.', 'error');
        return;
    }

    var selectedTrip = trips.find(t => t && t.Id === tripId);
    if (!selectedTrip) {
        helper.showToast('Selected trip not found', 'error');
        return;
    }

    var isActiveTrip = selectedTrip.Day_started_time__c && !selectedTrip.Day_ended_time__c;
    var isCompletedTrip = !!selectedTrip.Day_ended_time__c;

    var activeTrip = trips.find(t => t && t.Day_started_time__c && !t.Day_ended_time__c);

    if (activeTrip && tripId !== activeTrip.Id && !isCompletedTrip) {
        helper.showToast('You already have an active trip. Please end it before starting another.', 'warning');
        component.set("v.selectedTripId", activeTrip.Id);
        return;
    }

    if (isCompletedTrip) {
        helper.showToast('You cannot select a completed trip. Please select a planned trip.', 'warning');
        component.set("v.selectedTripId", activeTrip.Id);
        return;
    }

    component.set('v.isTripCompleted', isCompletedTrip);
    component.set('v.showTripSelection', false);
    component.set('v.spinner', true);

    helper.doInitHelper(component, event, helper, tripId);
},


    
    
    
})