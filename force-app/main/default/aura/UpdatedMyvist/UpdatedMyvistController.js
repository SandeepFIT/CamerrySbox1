({
    doInit : function(component, event, helper) {
        var formFactors = $A.get("$Browser.formFactor");
        component.set('v.formFactor',formFactors);
        component.set('v.spinner',true);
        //component.set('v.visit',{'Status__c':'','Planned_Start_Time__c':'','EId__c':'','Revisit__c':'',"OrderCreated__c":'','AccountName__c':'','Account1__r':{"attributes":{"type":"Account"},"EId__c": ''}});
        component.set('v.visit',{'GeoLocation_checkin__Latitude__s':'','CustomerPreference__c':'','Approval_Status__c':'Approved','GeoLocation_checkin__Longitude__s':'','Clockout_Longitude__c':null,'Clockout_Latitude__c':null,'Daily_Log__c':'','Account1__c':'','Actual_End_Time__c':null,'Actual_Start_Time__c':null,'Comments__c':'','Clockin_Longitude__c':null,'ClockIn_Latitude__c':null,'Vehicle_Used__c':'','Today_plan__c':'','Visit_Type__c':'','With_Companion__c':'','Companion_name__c':'','EId__c':'','Status__c':'','Other_Visit__c':'','Planned_Start_Time__c':'','Visit_for__c':'','Lead__c':'','opportunity__c':'','Dealer__c':'','Distributor__c':'','Other_Visit__c':''});
        component.set('v.futureVisit',{'Miss_visit__c':true,'Daily_Log__c':'','Approval_Status__c':'Approved','Account1__c':'','Actual_End_Time__c':'','Actual_Start_Time__c':'','Comments__c':'','Clockin_Longitude__c':'','ClockIn_Latitude__c':'','Vehicle_Used__c':'','Today_plan__c':'','Visit_Type__c':'','With_Companion__c':'','Companion_name__c':'','EId__c':'','Status__c':'','Other_Visit__c':'','Planned_Start_Time__c':'','Visit_for__c':'','Lead__c':'','opportunity__c':'','Dealer__c':'','Distributor__c':'','Retailer__c':'','Other_Visit__c':''});
        component.set('v.account',{'Name':'','Phone':'' ,'EId__c':'','Approval_Status__c':'','Email__c':'','Alternate_Mobile__c':'','Store_Category__c':'','Grade__c':'','Distributor_Name__c':'','State__c':'','GST__c':'','District__c':'','Panchayath__c':'','City__c':'','Description':'','GeoLocation__Latitude__s':'','GeoLocation__Longitude__s':''});
        component.set('v.Payment', { 'Visit_for__c':'','Visit__c':'','Expected_Payment_Date__c':'','Account__c': '', 'Comments__c': '', 'Expected_Amount__c:': '' });
        component.set('v.Ticket', {'Visit_for__c':'','Visit__c':'', 'Account__c': '', 'Complaint_Type__c': '', 'Discription__c:': '','Id':null });
        component.set('v.disableProSelect',false);
        var usedid = $A.get("$SObjectType.CurrentUser.Id");
        var res = usedid.substr(10, 8);
        var d = new Date();
        var EIdFormat = res+d.getFullYear()+d.getMonth()+d.getDate()+ d.getHours()+d.getMinutes();
        component.set('v.Today',d.toISOString());
        component.set('v.EIdFormat',EIdFormat);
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
        // End
    }, 
    
    //==================================================================START DAY Starts=====================================================//
    showDayWarning : function(component, event, helper) {
        component.set('v.showDayWarning', true); 
    },
    startDayNo : function(component, event, helper) {
        var dailyLogFields = component.get("v.dailyLogFields");
        dailyLogFields.Todays_Plan__c = 'On tour';
        dailyLogFields.Other_Plan__c = null;
        dailyLogFields.Visit_Type__c = 'Local';
        dailyLogFields.Vehicle_Used__c = 'Personal/own';
        dailyLogFields.Mode_of_transport__c = 'Bike';
        dailyLogFields.With_Companion__c = 'No';
        dailyLogFields.User__c = null;
        component.set("v.dailyLogFields", dailyLogFields);
        component.set('v.textSearch1','');
        component.set('v.showDayWarning',false);
        component.set('v.StartButtonDisable',false);
    },
    getclockIn : function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            component.set('v.StartButtonDisable',true);
            if(! helper.dailyLogFieldValidation(component,event,helper)){
                component.set('v.showDayWarning',false);
                component.set('v.spinner',true);
                if (navigator.geolocation) {
                    navigator.geolocation.getCurrentPosition(function(positionIn){
                        // from here we calling startDayClick
                        component.set('v.clockIn',positionIn);
                    }, function(err){  
                        component.set('v.spinner',false);
                        component.set('v.StartButtonDisable',false);
                        helper.catchError(component,err,helper,'Start Day');
                    },{enableHighAccuracy:true,maximumAge:0, timeout:30000});
                }
                else {
                    component.set('v.StartButtonDisable',false);
                    helper.showToast("Geo Location is not supported","Error");
                }
            }
            component.set('v.StartButtonDisable',false);
        }
    },
    startDayClick : function(component, event, helper){
      
        var position = component.get('v.clockIn');
        var proto =  Object.getPrototypeOf(position);
        
        if(proto != Object.prototype){
            component.set('v.dailyLogFields.Clock_In_Location__Latitude__s',position.coords.latitude);
            component.set('v.dailyLogFields.Clock_In_Location__Longitude__s',position.coords.longitude);
        }
        else 
        {
            component.set('v.spinner',false);
            helper.showToast("Please turn on the location and start the day","info");
            return;
        }
        
        component.set('v.dailyLogFields.Day_started_time__c', new Date());
        var logFields = component.get('v.dailyLogFields');
        
        if(logFields.Todays_Plan__c == 'Office'){
            logFields.With_Companion__c=null;
            logFields.Other_Plan__c= null;
            logFields.Mode_of_transport__c= null;
            logFields.Vehicle_Used__c= null;
            logFields.User__c=null;
        }
        if(logFields.Todays_Plan__c == 'On tour'){
            logFields.Other_Plan__c = null;
        }
        
        component.set('v.dailyLogFields',logFields);
        component.set('v.data.dailyLog',logFields);
        component.set('v.spinner',false);
        helper.dailylogHandler(component, event, helper,'Startday');
        //helper.checkOnline(component, event, helper);
        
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
            var visits =  component.get('v.data.visits');
            component.set('v.noPending',true);
            for(var i = 0 ; i < visits.length ; i++){
                if(visits[i].Status__c == 'Planned' || visits[i].Status__c == 'In Progress'){
                    component.set('v.noPending','flase');
                    component.set('v.spinner',false);
                    helper.showToast("Please Act on planned/inprogress Visits","Warning");
                    return;
                }
            } 
            if( component.get('v.noPending')===true){
                
                if (navigator.geolocation) {
                    navigator.geolocation.getCurrentPosition(function(positionIn){
                        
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
        
        var position = component.get('v.clockOut');
        var proto =  Object.getPrototypeOf(position);
        
        if(proto != Object.prototype){
            component.set('v.data.dailyLog.Clock_Out_Location__Latitude__s',position.coords.latitude);
            component.set('v.data.dailyLog.Clock_Out_Location__Longitude__s',position.coords.longitude);
        }
        else 
        {
            component.set('v.spinner',false);
            helper.showToast("Please turn on the location and end the day","info");
            return;
        }
        component.set('v.data.dailyLog.Day_ended_time__c', new Date());
        console.log(  component.get('v.data.dailyLog'));
        
        helper.dailylogHandler(component, event, helper,'endDay');
        //helper.checkOnline(component, event, helper);
        
        
    }, 
    
   //==================================================================END DAY ENDS=====================================================//
   
   //==================================================================Visit Start=====================================================//
   
    newVisit : function (component, event, helper) {
        component.set('v.visit',{});
        var now = new Date();
        component.set("v.visit.Planned_Start_Time__c", now.toISOString());
        component.set("v.showVisit",true);
        component.set("v.isPopup",true);
        component.set('v.showVisitDropDown',true);
        component.set('v.visit.Visit_for__c','Lead');
        component.set('v.textSearch','');
        component.set('v.visitlabelFor','Lead');
        component.set('v.visitplaceholder','Search Lead....');
     
         // Check if the device is not desktop
        if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
            component.set("v.visitsView", false);
        }
        
    },
    createVisit: function (component, event, helper) {
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
        var dateValue = $A.localizationService.formatDate(component.get('v.visit.Planned_Start_Time__c'), "YYYY-MM-DD");
        var NewVisit = component.get('v.visit');    
        var visits = component.get('v.data.visits');
        var count = 0;
        for (var i = 0; i < visits.length; i++) 
        {
            if (visits[i].Status__c == 'Planned') {
                if(NewVisit.Visit_for__c == 'Lead' && visits[i].Visit_for__c == 'Lead' && visits[i].Lead__c == NewVisit.Lead__c ){
                    count = count + 1;
                    break;
                }
                else if(NewVisit.Visit_for__c != 'Other' && visits[i].Visit_for__c != 'Other' && visits[i].Account1__c == NewVisit.Account1__c){
                    count = count + 1;
                    break;
                }
            }
        }
        if (count > 0 && dateValue == today) {
            helper.showToast("Already Visit has been Planned for the selected Customer", "Warning");
        }
        else
        {
            
            if(helper.getVisitValidation(component, event, helper)){
                return;
            }else{
                component.set('v.visit.Status__c','Planned');
                var d = new Date();
                var eid = 'V'+component.get('v.EIdFormat')+d.getMilliseconds()+'T';
                component.set('v.visit.EId__c', eid);
                component.set('v.visit.With_Companion__c',helper.data.dailyLog.With_Companion__c);
                component.set('v.visit.Companion_name__c',helper.data.dailyLog.User__c);
                component.set('v.visit.Vehicle_Used__c',helper.data.dailyLog.Vehicle_Used__c);
                component.set('v.visit.Today_s_Plan__c',helper.data.dailyLog.Todays_Plan__c);
                component.set('v.visit.Visit_Type1__c',helper.data.dailyLog.Visit_Type__c); //Locaal Or Outstation 
                component.set('v.visit.Daily_Log__c',helper.data.dailyLog.Id);
                  console.log('Dailylog-'+JSON.stringify(helper.data.dailyLog)); 
                console.log('DailylogId-'+helper.data.dailyLog.Id);
                 component.set('v.visit.Approval_Status__c','Approved');
                //var visits = component.get('v.data.visits');
                visits.push(component.get('v.visit')); 
                
                component.set('v.data.visits',visits)
                component.set('v.visit',{});
                component.set('v.searchText','');
                component.set('v.showVisit',false);
              
                component.set('v.visitlabelFor','Lead');
                component.set('v.visitplaceholder','Search Lead....');
                if(dateValue == today){
                    component.set('v.data.summaryCount.plannedVisits',component.get('v.data.summaryCount.plannedVisits')+1);
                    component.set('v.data.summaryCount.visitCount',component.get('v.data.summaryCount.visitCount')+1);
                }
                //helper.saveVisit(component,event,helper);
                helper.checkHandler(component, event, helper,'newvisit');
                helper.checkOnlineVisit(component, event, helper);
                
                
            }
        }
        
    }, 
    visiForChange: function(component, event, helper) {
        component.set('v.searchVisitFor',[]);
        var visitForValue = component.get('v.visit.Visit_for__c');
        var labelMap = {
            'Lead': { label: 'Lead', placeholder: 'Search Lead....' },
            'Dealer': { label: 'Dealer', placeholder: 'Search Dealer....' },
            'Distributor': { label: 'Distributor', placeholder: 'Search Distributor....' },
            'Retailer': { label: 'Retailer', placeholder: 'Search Retailer....' },
            'Modern Trade': { label: 'Modern Trade', placeholder: 'Modern Trade....' }
        };
        component.set('v.showVisitDropDown', false);
        var selectedValue = labelMap[visitForValue];
        
        if (selectedValue) {
            component.set('v.visitlabelFor', selectedValue.label);
            component.set('v.visitplaceholder', selectedValue.placeholder);
            component.set('v.showVisitDropDown', true);
            component.set('v.textSearch', '');
        }
        component.set('v.oppSearch',[]);
    },
    handleSearchVisit: function(component, event, helper){
        component.set('v.visit.Account1__c','');
        component.set('v.visit.Lead__c','');
        helper.handleSearchVisit(component, event, helper);
    },
    updateVisitFor:function(component,event,helper){
        helper.updateVisitFor(component, event, helper);
    },
    closePopUp: function (component, event, helper) {
        component.set('v.visit',{});
        component.set('v.searchText','');
        component.set('v.searchVisitFor',[]);  
        component.set("v.showVisit",false);
        if($A.get("$Browser.formFactor") != 'DESKTOP')
        {
            component.set("v.visitsView", true);
        }
        component.set("v.isPopup",false);
    },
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
    doPostpone :function (component, event, helper) {
        let isAllValid = component.find('field').reduce(function(isValidSoFar, inputCmp){
            inputCmp.showHelpMessageIfInvalid();
            return isValidSoFar && inputCmp.checkValidity();
        },true);
        var now = new Date();
        var today = now.toISOString();
        
        var pastDate = component.get('v.futureVisit.Planned_Start_Time__c');
        if(today.split('T')[0] > pastDate.split('T')[0]){
            helper.showToast('Past date cannot be selected','warning');
            return true;
        }
        if(isAllValid == true){
            
            var currentvisit = component.get('v.data.currentvisit');
            currentvisit.Status__c =  'Missed';
            currentvisit.PostPoned_Start_Time__c =  pastDate;
            console.log(currentvisit);
            component.set('v.data.currentvisit', currentvisit );
            component.set("v.showPostpone",false);
            component.set("v.isPopup3",false);
            component.set('v.data.summaryCount.InProgress',component.get('v.data.summaryCount.plannedVisits')-1);
            component.set('v.data.summaryCount.completedVisits',component.get('v.data.summaryCount.Postponed')+1);
            helper.checkHandler(component,event,helper,'missed');
            helper.checkOnline(component, event, helper);
        }
        
    },
   
   //==================================================================Visit ENDS=====================================================//
   
   //============================================================toggele Buttons Change================================================
   
    sortByStatus: function(component, event, helper) {
        if(component.get('v.showall')){
            var visits = component.get("v.data.visits");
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
        }
    },
    navigatetovisit : function(component, event, helper) { 
        
        var target = event.currentTarget;
        var dataIndex = target.dataset.index;
        var record = target.dataset.id ; 
  
        if(record !=null && record != undefined)
        {
            var currentvisit = {};
            var visits = component.get('v.data.visits');
            for(var i=0;i<visits.length; i++){ 
                if(visits[i].EId__c  ==  record ){
                    currentvisit = visits[i];
                    
                } 
            }
            component.set('v.data.currentvisit', currentvisit);
        }
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
        var dateValue = $A.localizationService.formatDate(component.get('v.data.currentvisit.Planned_Start_Time__c'), "YYYY-MM-DD");
        if(dateValue != today){
            component.set('v.todayVisit', false);
        }
        component.set('v.showall',false); 
        
        //helper.getTodaysOrders(component,event,helper);
        
    },
    
    //===============================================================CHECK IN CHECK OUT ===============================================//
    getCheckin : function(component, event, helper) {
        
        var visits = component.get('v.data.visits');
        var count =0;
        for(var i=0;i<visits.length; i++){ 
            if(visits[i].Status__c ==='In Progress'){
                count = count+1;
                break;
            } 
        }
        if(count==0){
          
            component.set('v.spinner',true);
            if (navigator.geolocation){
              
                navigator.geolocation.getCurrentPosition(function(positionIn){
                    component.set('v.checkedIn',positionIn);
                  
                },function(err){  
                    component.set('v.spinner',false);
                    helper.catchError(component,err,helper,'Check In'); 
                },{enableHighAccuracy:true,maximumAge:18000, timeout:40000} );
                
            }
           
        }
        else {
            helper.showToast("You can't checkIn when other visit is in progress.","Warning");
        }
        
    },
    checkinClick : function(component, event, helper) {
   
        var visits = component.get('v.data.visits');
        var position = component.get('v.checkedIn');
        var proto =  Object.getPrototypeOf(position);
   
        if(visits){
            for(var i = 0; i < visits.length; i++){
                
                if(visits[i].EId__c == component.get('v.data.currentvisit.EId__c')){
                    visits[i].Actual_Start_Time__c = new Date();
                    visits[i].Status__c = 'In Progress';
                    visits[i].Daily_Log__c = helper.data.dailyLog.Id;
                    if(proto != Object.prototype){
                        visits[i].ClockIn_Latitude__c = position.coords.latitude;
                        visits[i].Clockin_Longitude__c = position.coords.longitude;
                        visits[i].GeoLocation_checkin__Latitude__s = position.coords.latitude;
                        visits[i].GeoLocation_checkin__Longitude__s = position.coords.longitude;
                    }
                    var strID = '';
                    if(visits[i].Visit_for__c == 'Lead'){
                        strID = visits[i].Lead__c;
                    }else if(visits[i].Visit_for__c == 'Dealer' || visits[i].Visit_for__c == 'Distributor' || visits[i].Visit_for__c == 'Modern Trade'){
                        strID = visits[i].Account1__c;
                    }else{
                        strID ='other';
                    }
                    var geoFenceData =({
                        'storId':strID,
                        'lat':visits[i].GeoLocation_checkin__Latitude__s,
                        'lon':visits[i].GeoLocation_checkin__Longitude__s,
                        'visitfor':visits[i].Visit_for__c,
                        'visitId':visits[i].Id
                    });
                    component.set('v.geoFenceData',geoFenceData);
                    break;
                }
            }
        }
        component.set('v.data.currentvisit.Daily_Log__c',helper.data.dailyLog.Id);
        component.set('v.data.currentvisit.Actual_Start_Time__c',new Date());
        component.set('v.data.currentvisit.Status__c','In Progress');
        component.set('v.data.summaryCount.plannedVisits',component.get('v.data.summaryCount.plannedVisits')-1);
        component.set('v.data.summaryCount.InProgress',component.get('v.data.summaryCount.InProgress')+1);
       
        //helper.data.visits = component.get('v.visit');
        helper.checkHandler(component,event,helper,'checkin');
        helper.checkOnline(component, event, helper);
        
    },
    getCheckout1 : function(component, event, helper) {
        if(window.navigator.onLine )
        {
              var action=component.get("c.isFileUploaded");
        action.setParams({
            'visitId':component.get('v.data.currentvisit.Id'),
        });
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var result = response.getReturnValue();
                if(result)
                {
                    helper.showToast("Please Upload Image before checkout","Warning");
                   
                }
                else
                {
                    var comments = component.get('v.data.currentvisit.Comments__c');
                    var Ocreated = component.get('v.data.currentvisit.OrderCreated__c') ;
                    if(comments == '' || comments == undefined || comments == null){
                        helper.showToast("Please enter a comments","Warning");
                    }else{
                        component.set('v.spinner',true);
                        window.scroll(0,0);
                        if (navigator.geolocation) {
                            
                            navigator.geolocation.getCurrentPosition(function(positionIn){  
                                component.set('v.checkedOut',positionIn);
                                
                            },function(err){
                                component.set('v.spinner',false);
                                window.scroll(0,1800);
                                helper.catchError(component,err,helper,'Check Out');
                            },{enableHighAccuracy:true,maximumAge:0, timeout:60000});
                            
                        }
                        else {
                            helper.showToast("Geo Location is not supported","Error");
                            
                        }
                    }
                }
            }
            component.set('v.spinner', false);     
        });
        $A.enqueueAction(action); 
        
     
        }
        else
        {
             var comments = component.get('v.data.currentvisit.Comments__c');
                    var Ocreated = component.get('v.data.currentvisit.OrderCreated__c') ;
                    if(comments == '' || comments == undefined || comments == null){
                        helper.showToast("Please enter a comments","Warning");
                    }else{
                        component.set('v.spinner',true);
                        window.scroll(0,0);
                        if (navigator.geolocation) {
                            
                            navigator.geolocation.getCurrentPosition(function(positionIn){  
                                component.set('v.checkedOut',positionIn);
                                
                            },function(err){
                                component.set('v.spinner',false);
                                window.scroll(0,1800);
                                helper.catchError(component,err,helper,'Check Out');
                            },{enableHighAccuracy:true,maximumAge:Infinity, timeout:60000});
                            
                        }
                        else {
                            helper.showToast("Geo Location is not supported","Error");
                            
                        }
                    }
        }
      
        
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
    
    

  
	 //=================================================INVOICE PART ===================================================================//		
    // Calculating grandtotal if quantity is updating on final screen
    calculateGrandTotal: function (component, event, helper) {
        var index = event.getSource().get("v.name");
        var proData = component.get('v.orderItemList');
        helper.calculationPart(component, event, helper,index,proData,false,proData[index].Product__c);
        var getData = component.get('v.orderItemList');
        var grandtotal = 0;
        for(var i=0;i<getData.length ;i++){
            grandtotal = grandtotal + getData[i].Total_Amount__c ;
        }
        component.set('v.GrandTotal',Math.round(grandtotal));
       
        
    },

    // On clicking on cart button after entering the quantity
    cartClickInvoice: function (component, event, helper) {
        component.set('v.searchProdName', ''); 
        component.set('v.spinner', true);
        component.set("v.orderItemList", []);
        var cartProductIds = component.get('v.cartProductIds');
        var cartItems=component.get('v.cartItems'); 
        var products = component.get("v.data.products");
        var productCatMap = component.get("v.productCatMap");
        console.log('cartProductIds== ' + cartProductIds);
        if (cartProductIds.length > 0) {
            var orderItemList=component.get('v.orderItemList');
            for(var i=0;i<cartItems.length; i++){ 
                if(cartProductIds.includes(cartItems[i].Id) && cartItems[i].Quantity__c >0){ 
                    var oit = {};
                    oit.Unit__c = cartItems[i].Unit__c;
                    oit.Quantity__c = cartItems[i].Quantity__c;
                    oit.Product__c = cartItems[i].Id;
                    oit.Unit_Price__c = cartItems[i].Distributive_Price_10__c;
                    oit.Tax_Percent__c = cartItems[i].Tax_Percent__c;
                    oit.Product_Name__c = cartItems[i].Name;
                    if(cartItems[i].Order!=undefined){
                        oit.Id = cartItems[i].Order;  
                    }   
                    orderItemList.push(oit);
                }
            } 
            component.set('v.cartProductIds',cartProductIds);
            var ld= component.get('v.cartProductIds').length;
            component.set('v.cartItems',cartItems);
            component.set('v.orderItemList',orderItemList);
        } 
        component.set('v.spinner', false);
        component.set("v.showproductCardView", false);
        component.set("v.showinvoice", true);
        
        
        var grandtotal = 0;
        var oit= component.get('v.orderItemList');
        for(var i=0;i<oit.length; i++){ 
            grandtotal = grandtotal+(oit[i].Quantity__c * oit[i].Unit_Price__c); 
        } 
        component.set('v.GrandTotal',Math.round(grandtotal));
        
        
    },
    // Saving Invoice
    saveInvoice: function(component,event,helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            
            var oitems= component.get('v.orderItemList');
            console.log('1: '+JSON.stringify(oitems))
            component.set('v.data.orderitems',oitems); 
            helper.saveInvoice(component,event,helper);
            
        }
    },
    
    
    //=================================================Payment Followup starts =========================================================//
    // Creating the Payment Followup
    createFollowup: function (component, event, helper){
        component.set("v.visitsView", false);
      
        component.set('v.Payment.Account__c', component.get('v.data.currentvisit.Account1__c'));
        component.set('v.showPaymentPopup',true);
        
    },
    //Cancelling the payment followup form
    cancelFollowup: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.showPaymentPopup',false);
        component.set('v.Payment',{});
    },
    //Saving the payment followup
    saveFollowup: function (component, event, helper){
        if(!helper.checkFollowUpValidation(component, event, helper)){
            if(!window.navigator.onLine){
                //in Data we are storing use in offline
                var payment = component.get('v.Payment');
                var PaymementFollowupOffileData = component.get('v.data.Payment');
                PaymementFollowupOffileData.push(payment);
            }
            helper.saveFollowuphelper(component, event, helper);
            helper.checkOnline(component, event, helper);
        } 
    },
    //=====================================================payment followup End=======================================================//
    
    //====================================================== Competition Start =======================================================//
    // Creating the Competition
    createCompet: function (component, event, helper) {
        component.set('v.showCompetPopup',true);
        component.set("v.visitsView", false);
        helper.GetRelatatedProductCat(component, event, helper);
        
        helper.addCompetRecord(component, event);
      
        
    },
    
    handleCompProductCat:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        component.set('v.searchCompProductCatIndex',Number(index));
        helper.handleSearchCompProductCat(component, event, helper,index);
    }, 
    UpdateCompProductCat:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var eid = event.currentTarget.dataset.id;
        var Name = event.currentTarget.dataset.productcat;
        var items = component.get('v.Competitions');
        items[index].Product_Category__c = eid;
        items[index].Product_Category_Text__c = Name;
        component.set("v.Competitions", items);
        component.set('v.searchCompProductCat',[]);
        helper.getRelatedCompProduct(component, event, helper,eid);
    },
    searchCompProduct: function (component, event, helper){
        var index = event.currentTarget.dataset.record;
        component.set('v.searchCompProIndex',Number(index));
        helper.searchCompProductVals(component, event, helper,index);
    },
    UpdateCompProduct:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var eid = event.currentTarget.dataset.id;
        var Name = event.currentTarget.dataset.name;
        var items = component.get('v.Competitions');
        items[index].Product__c = eid;
        items[index].Product_Text__c = Name;
        component.set("v.Competitions", items);
        component.set('v.searchCompProducts',[]);
    },
    //Updating Product in input text/Stock
    updateProduct: function (component, event, helper) {
        
        component.set('v.spinner', true);
        var index = event.currentTarget.dataset.record;
        var name = event.currentTarget.dataset.name;
        var stockPro = component.get('v.Stocks');
        stockPro[index].Product_categorytext__c = name;
        component.set('v.Stocks',stockPro);
        component.set('v.SrchgrpName',[]);
        component.set('v.spinner', false);
        
        
    },
    //Searching Competitor for Competition
    searchCompetitor: function (component, event, helper) {
        
        var competitors = component.get("v.Competitors");
        var items= component.get('v.Competitions');
        var index = event.currentTarget.dataset.record;
        
        component.set('v.searchIndex',Number(index));
        
        var searchText = items[index].Competitor_Name__c;
        console.log('searchText:' + searchText)
        
        var matchcompetitors = [];
        if (searchText != '') {
            
            for (var i = 0; i < competitors.length; i++) {
                
                if (competitors[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchcompetitors.push(competitors[i]);
                    
                }
            }
            console.log('matchcompetitors:' + matchcompetitors)
            if (matchcompetitors.length > 0) {
                component.set('v.matchcompetitors', matchcompetitors);
                
            }
            else 
            {
                component.set('v.matchcompetitors', []);
            }
        } else {
            component.set('v.matchcompetitors', []);
            items[index].Competitor_Name__c = '';
            items[index].Competitor__c = '';
            component.set('v.Competitions', items);
        }
    },
    //Updating Competitor in input tex
    updateCompetitor: function (component, event, helper) {
        
        component.set('v.spinner', true);
        var index = event.currentTarget.dataset.record;
        var eid = event.currentTarget.dataset.id;
        var Name = event.currentTarget.dataset.name;
        var items= component.get('v.Competitions');
        
      /*  var count = 0;
        for (var i = 0; i < items.length; i++){
            if(items[i].Competitor__c == eid){
                    count +=1;
            }
        }*/
    
       /* if(count>0)
        {
            helper.showToast('Competitor is Already Selected',"error");
            items[index].Competitor__c = '';
            items[index].Competitor_Name__c = '';
        }*/
        
        items[index].Competitor__c = eid;
        items[index].Competitor_Name__c = Name;
        
        component.set('v.Competitions', items);
        component.set('v.matchcompetitors', []);
        component.set('v.spinner', false);
        
    },
    //Adding new row for competition
    addCRow: function(component, event, helper) { 
        helper.addCompetRecord(component, event);
    },
    //Removing Competition row
    removeCRow : function(component, event, helper) {
        component.set('v.spinner',true);
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        
        var items= component.get('v.Competitions');
        
        items.splice(index, 1);
        component.set("v.Competitions", items);
        
        if(items.length < 1){
            helper.addCompetRecord(component, event);
        }
        component.set('v.spinner',false);
        
    },
    //Cancelling the Competition
    cancelCompet: function (component, event, helper){
        component.set('v.showCompetPopup',false);
        component.set('v.fileUploadInComp',false);
        component.set('v.Competitions',[]);
        component.set('v.matchcompetitors', []);
        component.set("v.visitsView", true);
        component.set('v.searchCompProductCat', []);
        component.set('v.searchCompProducts',[]);
        
    },
    //completing Comp
    DoneCompetion: function (component, event, helper){
        component.set('v.showCompetPopup',false);
        component.set('v.fileUploadInComp',false);
        component.set("v.visitsView", true);
        component.set('v.Competitions',[]);
        helper.showToast("Competitor Activity Completed Successfully","success");
    },
    //Saving the Competition
    saveCompetitions: function (component, event, helper){
          component.set('v.matchcompetitors', []);
        if(helper.ValidateCompetitions(component, event, helper)){
            if(!window.navigator.onLine){
                //in Data we are storing use in offline
                var Competitions = component.get('v.Competitions');
                var CompetitionsOffileData = component.get('v.data.Competitions');
                CompetitionsOffileData.push(Competitions);
            }
            helper.SaveCompetitionshelper(component, event, helper); 
            helper.checkOnline(component, event, helper);
        }     
    },
    //====================================================== Competition End=================================================================//
    
    //============================================================Ticket Start===============================================================//
    // Creating the Ticket
    createTicket: function (component, event, helper){
        component.set("v.visitsView", false);
        component.set('v.showTicketPopup',true);
        component.set('v.Ticket.Visit__c', component.get('v.data.currentvisit.Id'));
        component.set('v.Ticket.Visit_for__c', component.get('v.data.currentvisit.Visit_for__c'));
        component.set('v.Ticket.Account__c', component.get('v.data.currentvisit.Account1__c'));
    },
    //Cancelling the ticket form
    cancelTicket: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.showTicketPopup',false);
        component.set('v.Ticket',{});
    },
    DoneTicket: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.showTicketPopup',false);
        component.set('v.fileUploadInticket',false);
        component.set('v.Ticket',{});
        helper.showToast("Ticket Activity Completed Successfully","success");
    },
    //Saving the ticket
    saveTickets: function (component, event, helper){
        if(helper.ValidateTicket(component, event, helper))
        {
            if(!window.navigator.onLine){
                //in Data we are storing use in offline
                var Ticket = component.get('v.Ticket');
                var TicketOffileData = component.get('v.data.Ticket');
                TicketOffileData.push(Ticket);
            }
            helper.saveTicketshelper(component, event, helper);
            helper.checkOnline(component, event, helper);
        }
        
    },
    
   //========================================================== Ticket End =======================================================================//
    
  

    //=================================================================Order ======================================================//
    
    /**Order button click**/
    createOrder: function (component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {           
            component.set('v.disableProSelect',false);
            var invDate = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
            var storeId = component.get('v.data.currentvisit.Account1__c');
            var visitId = component.get('v.data.currentvisit.Id');
            component.set('v.spinner', true);
            component.set('v.ListProducts',[]);
            component.set('v.spinner', false);
            component.set("v.visitsView", false);
            component.set("v.showproductCardView", true);
            component.set("v.showorderHeader",true);
            
            /*To Set the Customer Preferance Based on the Customer Preferance(24-04-2024)
            Ice Cream --[Ice Cream, Freezer]
            Whipping Cream --[Whipping , Freezer];
            Freezer --[Freezer, Other]*/
            
            var VisitFor = component.get('v.data.currentvisit.Visit_for__c');
            var CustomerPrerenceFromAccountOrLead = VisitFor == 'Lead' ?   component.get('v.data.currentvisit.CustomerPreference__c') != null ?  component.get('v.data.currentvisit.CustomerPreference__c'):   component.get('v.data.currentvisit.Lead__r.Lead_Preference__c') :
            													   component.get('v.data.currentvisit.CustomerPreference__c') != null ? component.get('v.data.currentvisit.CustomerPreference__c'): component.get('v.data.currentvisit.Account1__r.Customer_Preference__c');
            var customerPrefList = component.get('v.customerPrefList');
            var customerPrefListModified = [];
            for(var i=0 ; i<customerPrefList.length ;i++)
            {
                  var customerPref = customerPrefList[i];
                if(CustomerPrerenceFromAccountOrLead == 'Ice Cream')
                {
                    if(customerPref == 'Ice Cream' || customerPref == 'Freezer')
                    {
                        customerPrefListModified.push(customerPref);
                    }
                    
                }
                else if(CustomerPrerenceFromAccountOrLead == 'Whipping')
                {
                    if(customerPref == 'Whipping' || customerPref == 'Freezer')
                    {
                        customerPrefListModified.push(customerPref);
                    }
                }
                else if(CustomerPrerenceFromAccountOrLead == 'Freezer')
                {
                    if(customerPref == 'Freezer' || customerPref == 'Other')
                    {
                        customerPrefListModified.push(customerPref);
                    }  
                }
            }
            component.set('v.customerPrefListModified',customerPrefListModified);
            if(VisitFor=='Modern Trade' || VisitFor=='Distributor')
            {
                helper.getAddressMaster(component,event,helper);
            }
            
        }
        
    },
   
    /** Customer Prefreance changed **/
    GetProducts:function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
           
            var visitFor = component.get('v.data.currentvisit.Visit_for__c');
            
            helper.GetProductslist(component,event,helper);
            var customerpref = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');
            if(customerpref != '' && siteval != '')
            {
               
                component.set('v.matchproducts',[]);
                component.set('v.ListProducts',[]);
                component.set('v.GrandTotal', 0);
                component.set('v.searchText2', '');
                helper.AddNewProduct(component, event, helper);
                if((visitFor == 'Distributor' || visitFor == 'Modern Trade') && (customerpref=='Whipping' || customerpref=='Ice Cream' ))
                {
                    helper.getAvailableStock(component, event, helper);
                }
            }
        }
    },

    /** when site is changes **/
    GetPrices:function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
          
            var visitFor = component.get('v.data.currentvisit.Visit_for__c');
            
            helper.getPriceBook(component,event,helper);
            var customerpref = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');
            if(customerpref != '' && siteval != '')
            {
                component.set('v.matchproducts',[]);
                component.set('v.ListProducts',[]);
                component.set('v.GrandTotal', 0);
                component.set('v.searchText2', '');
                helper.AddNewProduct(component, event, helper);
                if((visitFor == 'Distributor' || visitFor == 'Modern Trade') && (customerpref=='Whipping' || customerpref=='Ice Cream' ))
                {
                    helper.getAvailableStock(component, event, helper);
                }
            }
        }
    },

    /**Product Search **/ 
    searchProductForOrder: function (component, event, helper){
        var index = event.currentTarget.dataset.record;
       
        component.set('v.searchProductOrderIndex',Number(index));
        helper.searchOrderProductVals(component, event, helper,index);
    },


    
    /*when Product selected**/
    update2: function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            
            var index = event.currentTarget.dataset.record;
            
            var pid =event.currentTarget.dataset.id;
            var prds= component.get('v.matchproducts');
            var oitems= component.get('v.ListProducts');
            var SchemeList= component.get('v.SchemeList');
            var PriceBookItems =  component.get('v.PriceBookItem');
            var customerpref = component.get('v.CustomerPrefrecnce');
            var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
            var visitFor = data.currentvisit.Visit_for__c;
            var CustomerState = component.get('v.data.currentvisit.Account1__r.State__c');
            //stock from Api
           
               
            var count = 0;
            for (var i = 0; i < oitems.length; i++){
                if(oitems[i].Product__c == pid){
                    count +=1;
                    break;
                }
            }
            
            if(count>0)
            {
                helper.showToast('Product is Already Selected',"error");
                oitems[index].Product_Name__c = '';
                component.set('v.ListProducts',oitems); 
                component.set('v.matchproducts',[]);
                return;
            }
            
            
            component.set('v.spinner', true);
            /** for Ice Cream Products we need to add scheme and we need to get the price from Price book **/
            
            if(customerpref =='Ice Cream' || customerpref == 'Whipping')
            {
                // Scheme only applicable for Distributor,modrentrade, dealer in future they may add
                if(visitFor == 'Distributor' || visitFor == 'Modern Trade' )
                {
                  
                    if(SchemeList.length > 0)
                    {
                        
                        //When Product Selected Showing the All related Schemes to that Product as a picklist 
                        for (var j = 0; j < SchemeList.length; j++) {
                            var StateVals = SchemeList[j].State_1__c.split(';'); 
                            
                            if (SchemeList[j].Product__c === pid && (StateVals.includes(CustomerState))) {
                                var customerTypes = SchemeList[j].Customer_Type__c.split(';');
                          
                                //here we are checking for whome scheme is applicable
                                if (customerTypes.includes(visitFor) ) {
                                    // Initialize schemelist if it's not already initialized
                                    if (!oitems[index].SchemeList) {
                                        oitems[index].SchemeList = [];
                                    }
                                    oitems[index].SchemeList.push({
                                        Id: SchemeList[j].Id,
                                        Name: SchemeList[j].Name,
                                        Discount_Percentage__c:SchemeList[j].Discount_Percentage__c,
                                        Minimum_Eligible_Quantity__c:parseFloat(SchemeList[j].Minimum_Eligible_Quantity__c)
                                    });
                                }
                            }
                        }
                    }
                }
                
                if(PriceBookItems.length >0)
                {                
                    //To set the Price from Price Book for selected Product
                    for(var i=0;i<PriceBookItems.length; i++){ 
                        if(PriceBookItems[i].Product__c === pid ){
                           
                            oitems[index].Unit_price__c = PriceBookItems[i].PRICE__c;
                            
                            break;
                        }
                    } 
                }
            }
            var itemCodeToQuantityMap= component.get('v.cateMap'); 
            
            // to set Image,tax from products list
            for(var i=0;i<prds.length; i++){ 
                if(prds[i].Id === pid ){
                    oitems[index].Product__c = prds[i].Id;
                    oitems[index].Product_Code__c = prds[i].Product_Code__c;
                  //  oitems[index].Available_Stock__c = 0;
                    oitems[index].Available_Stock__c = itemCodeToQuantityMap !='' && itemCodeToQuantityMap !=null && itemCodeToQuantityMap !=undefined ? itemCodeToQuantityMap[0][oitems[index].Product_Code__c] : 0;
                    oitems[index].Product_Image_Url__c =  prds[i].Product_Image_Url__c !== undefined && prds[i].Product_Image_Url__c !== '' && prds[i].Product_Image_Url__c !== null ? prds[i].Product_Image_Url__c: '';
                    oitems[index].Tax__c = prds[i].Tax_Class__c !== undefined && prds[i].Tax_Class__c !== '' && prds[i].Tax_Class__c !== null ? parseInt(prds[i].Tax_Class__c) : 0;
                    oitems[index].Product_Name__c = prds[i].Name;
                    oitems[index].Discount__c = 0;
                    component.set('v.searchText2', '');
                    break;
                }
                
            } 
            
            component.set('v.ListProducts',oitems); 
            component.set('v.matchproducts',[]);
            component.set('v.spinner', false);
            
        }
    },
    
    /*scheme Selected**/
    SchemeDiscountAdding: function(component, event, helper) {
     
        var index = event.currentTarget.dataset.record;
        var oitems= component.get('v.ListProducts');
        var SchemeList = oitems[index].SchemeList;
        var SelectedScheme = oitems[index].Scheme__c;
        if(SelectedScheme != '')
        {
            
            
            for(var i=0;i<SchemeList.length; i++){ 
                if(SchemeList[i].Id === SelectedScheme ){
                    oitems[index].Quantity__c = SchemeList[i].Minimum_Eligible_Quantity__c;
                    oitems[index].Minmum_eligibe_Quantity__c = SchemeList[i].Minimum_Eligible_Quantity__c;
                    oitems[index].Discount_for_minimum_qant__c = SchemeList[i].Discount_Percentage__c;
                    //oitems[index].Discount__c = SchemeList[i].Discount_Percentage__c;
                    break;
                }
                
            } 
        }
        else 
        {
            oitems[index].Quantity__c = '';
            oitems[index].Discount__c = 0;
            oitems[index].Minmum_eligibe_Quantity__c =0;
            oitems[index].Discount_for_minimum_qant__c =0;
        }
        component.set('v.ListProducts',oitems);
       
        helper.getGrandTotal(component,event,helper);
        
    },
    
    /**Add New OrderLine Item **/
    addRow:function(component, event, helper) {
        component.set('v.searchText2', '');
        helper.AddNewProduct(component,event,helper);
        
    },
    removeRowOrder: function(component, event, helper) {
        
        var oitems = component.get("v.ListProducts");
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        
        var quantity = oitems[index].Quantity__c !== undefined && oitems[index].Quantity__c !== '' ? parseFloat(oitems[index].Quantity__c) : 0;
        var unitPrice = oitems[index].Unit_price__c !== undefined && oitems[index].Unit_price__c !== '' ? parseFloat(oitems[index].Unit_price__c) : 0;
        var discount = oitems[index].Discount__c !== undefined && oitems[index].Discount__c !== '' ? parseFloat(oitems[index].Discount__c) : 0;
        var tax = oitems[index].Tax__c !== undefined && oitems[index].Tax__c !== '' ? parseFloat(oitems[index].Tax__c) : 0;
        var discountAmount = (unitPrice * quantity * discount) / 100;
        var subtotal = (unitPrice * quantity) - discountAmount;
        var taxAmount = (subtotal * tax) / 100;
        var totalAmount = subtotal + taxAmount;
        var grandtotal = component.get('v.GrandTotal') - totalAmount;
         grandtotal = parseFloat(grandtotal.toFixed(2)); 
        component.set('v.GrandTotal', grandtotal);
        oitems.splice(index, 1);
        component.set("v.ListProducts", oitems);
        if(oitems.length < 1){
            component.set('v.GrandTotal', 0);
            helper.AddNewProduct(component, event,helper);
        }
         component.set('v.matchproducts',[]);
    },
    
    QuantityChangeOrd: function(component, event, helper) {
        helper.getGrandTotal(component,event,helper);
    },
    // Cancelling order from final screen
    cancel:function(component, event, helper) {
        component.set('v.isCartShow',false);
        component.set("v.orderItemList", []);
        component.set('v.GrandTotal',0.00);
        component.set("v.visitsView",true);
        component.set("v.showorder", false);
        component.set("v.showorderHeader", false);
        component.set("v.showinvoice", false);
        component.set("v.showinvoiceHeader", false);
        component.set('v.comments','');
        component.set("v.productCatMap", []);
        component.set("v.productCategory", []);
        component.set("v.searchedItemList", []);   
        component.set("v.cartItems", []);
        component.set("v.cartProductIds", []);
        component.set("v.ListProducts", []);
        component.set("v.disableCart", true);
        component.set("v.editOrder",false);
        component.set("v.showproductCardView", false);
        component.set("v.SiteName",'');
        component.set("v.CustomerPrefrecnce",'');
        
        
    },
    //save and sent erp
    saveAndSent: function(component,event,helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            component.set('v.sentToERp',true);
            var action = component.get('c.save');
            $A.enqueueAction(action); 
        }
        
    },
    
    // Saving Order
    save: function(component,event,helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            var returnval=helper.validateSave(component, event);
            
            if (returnval=='Save') {
                helper.saveOrder(component,event,helper);
            }
            else if(returnval=='CustomerPrefrecnce')
            {
                helper.showToast("Please select CustomerPrefrecnce","error");
            }
            else if(returnval=='SiteName')
            {
                helper.showToast("Please select Site","error");
            }
            else if(returnval=='Qantity')
            {
                helper.showToast("Please Enter all the Quantity Values","error");
            }
            else if(returnval=='Rate')
            {
                helper.showToast("Please Enter all the Rates","error");
            }
            else if(returnval=='Product')
            {
                helper.showToast("Please Enter all the Product Names","error");
            }
       
         

          
        }
    },
	
    //=============================================================other thins ============================================================//
    
    stockChange:function(component, event, helper){
        var grpName = component.get('v.grpName');
        var stockPro = component.get('v.Stocks');
        var index = event.getSource().get("v.name");
        var txtSrch = stockPro[index].Product_categorytext__c;
        var addGrpName = [];
        for(var i=0;i<grpName.length; i++){
            if(grpName[i].toLowerCase().includes(txtSrch.toLowerCase())) {
                addGrpName.push(grpName[i]);
            }
        }
        component.set('v.searchIndex',index);
        component.set('v.SrchgrpName',addGrpName);
    },
    closeRetailer:function(component, event, helper){
        helper.resetRetFields(component,helper);
    },
    saveRetailer:function(component, event, helper){
        var retData = component.get('v.RetFields');
        if(retData.Name == '' || retData.Area__c == '' || retData.Mobile_no__c == '') {
            helper.showToast('Fill in all fields', 'warning');
            return;
        }
        var numberPattern = /^[0-9]+$/;
        if(!numberPattern.test(retData.Mobile_no__c)) {
            helper.showToast('Enter numbers only for mobile number', 'warning');
            return;
        }
        if(retData.Mobile_no__c.length != 10) {
            helper.showToast('Enter a 10-digit mobile number only', 'warning');
            return;
        }
        helper.saveRetailer(component, event, helper);
        // helper.resetRetFields(component,helper);
    },
    handleUploadFinished:function(component, event, helper){
        var uploadedFiles = event.getParam("files");
        var names = '';
        var count = uploadedFiles.length - 1;
        for(var i=0;i<uploadedFiles.length ;i++){
            var nam;
            if(i < count ){
                nam = uploadedFiles[i].name + ', '
            }else{
                nam = uploadedFiles[i].name;
            }
            names =  names + nam;
        }
        component.set('v.ImgName',names);
    },
    
    
    ///=================================================================Stock Start==============================================================//
    // Creating the Stock
    createStock: function (component, event, helper) {
        component.set('v.Stocks',[]);
        component.set('v.showStockPopup',true);
        component.set("v.visitsView", false);
        //helper.productpicklist(component, event, helper);
        helper.GetRelatatedProductCat(component, event, helper);
        helper.addStockRecord(component, event);
      
    },
    //Adding new row for Stock
    addSRow: function(component, event, helper) { 
        helper.addStockRecord(component, event);
    },
    //Removing Stocks row
    removeSRow : function(component, event, helper) {
        component.set('v.spinner',true);
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        
        var items= component.get('v.Stocks');
        
        items.splice(index, 1);
        component.set("v.Stocks", items);
        
        if(items.length < 1){
            helper.addStockRecord(component, event);
        }
        component.set('v.spinner',false);
        
    },
   
    handleProductCat:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        component.set('v.searchProductCatIndex',Number(index));
        helper.handleSearchProductCat(component, event, helper,index);
    },
    UpdateProductCat:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var eid = event.currentTarget.dataset.id;
        var Name = event.currentTarget.dataset.productcat;
        
        var items = component.get('v.Stocks');
        items[index].Product_Category__c = eid;
        items[index].Product_categorytext__c = Name;
        component.set("v.Stocks", items);
        component.set('v.searchProductCat',[]);
        helper.getRelatedProduct(component, event, helper,eid);
        
        
    },
     
    cancelStocks: function (component, event, helper){
        component.set("v.visitsView", true);
        component.set('v.showStockPopup',false);
        component.set('v.Stocks',[]);
        component.set('v.searchProductCat',[]);
        component.set('v.searchProducts',[]);
    },

    searchProduct: function (component, event, helper){
        var index = event.currentTarget.dataset.record;
        component.set('v.searchProIndex',Number(index));
        helper.searchProductVals(component, event, helper,index);
    },
    UpdateProduct:function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var eid = event.currentTarget.dataset.id;
        var Name = event.currentTarget.dataset.name;
        var items = component.get('v.Stocks');
        items[index].Product__c = eid;
        items[index].Product_Text__c = Name;
        
        
        
        //To Restrict same Product entry
        var count = 0;
        for (var i = 0; i < items.length; i++){
            if(items[index].Product_Category__c == items[i].Product_Category__c){
                if(eid == items[i].Product__c){
                    count +=1;
                }
            }
        }
        if(count>1){
            items[index].Product__c = '';
            items[index].Product_Text__c = '';
            var mgs = Name + ' Under '+ items[index].Product_categorytext__c + ' Category is Already Added';
            helper.showToast( mgs,"error");
        }
        
        component.set("v.Stocks", items);
        component.set('v.searchProducts',[]);

    },
    
    //Saving the Stock
    saveStocks: function (component, event, helper){
        if(!helper.checkStockValidation(component, event, helper)){
            if(!window.navigator.onLine){
                //in Data we are storing use in offline
                var Stock = component.get('v.Stocks');
                var StockOffileData = component.get('v.data.Stocks');
                StockOffileData.push(Stock);
                
            }
            helper.SaveStockHelper(component, event, helper);
            helper.checkOnline(component, event, helper);
        
        }
    },

    
    //================================================================== Stock END======================================================//
    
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
  
})