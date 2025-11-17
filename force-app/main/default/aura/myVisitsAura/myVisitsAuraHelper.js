({
    data:{'visits':[],
          'dailyLog': {}, 
          'accounts':[],'currentvisit':{},
          'products':{},
          'OrderProduct':[],
          'ProductCate':{},
          'orderitems':[],
          'Competitions':[],
          'Stocks':[],
          'Ticket':[],
          'Dealer':[],
          'Payment':[],
          'Retailer':[],
          'Distributor':[],
          'Opportunity':[],
          'ModrenTrade':[],
          'lead':[],
          'Site':[],
          'order':{},
          'invoices':[],
          'summaryCount':{'visitCount' : 0,'InProgress' : 0,'plannedVisits' : 0, 'completedVisits' : 0,'Postponed':0},
          'offlineRecords':0
         },
    doInitHelper : function(component,event,helper) {
       
        component.set('v.spinner',true);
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
                        component.set('v.VisitType',retValue.VisitType);
                        component.set('v.VehiclUsed',retValue.VehiclUsed);
                        component.set('v.personalTransport',retValue.ModeOfTransportPersonal);
                        component.set('v.publicTransport',retValue.ModeOfTransportPublic);
                        component.set('v.ModeOfTransport',retValue.ModeOfTransport);
                        component.set('v.WithCompanion',retValue.WithCompanion);
                        component.set('v.compOfferList',retValue.compOfferList);
                        component.set('v.compBordDis',retValue.compBordDis);
                        component.set('v.user',retValue.User);
                      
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
    
    offlinedata: function(component,event,helper) {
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
                   
                    component.set('v.showall',true);
                    helper.visitsCount(component,event,helper);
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
   
    dailylogHandler : function(component,event,helper,Val) {  
    
        var data = JSON.parse( JSON.stringify(component.get('v.data') ) );
        if(!window.navigator.onLine ){
            component.set('v.spinner',false);
            if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                component.set("v.visitsView", true);
            }
        }else{
            component.set('v.spinner',true);
            component.set('v.showall',true);
            var action2 = component.get("c.upsertDailyLog");
            action2.setParams({'dailylog':  data.dailyLog,
                               'Operation':  Val,
                               'Companions':component.get('v.unSavedUsers')
                              });
            action2.setCallback(this,function(response){
                if(response.getState() == "SUCCESS"){
                    component.set('v.unSavedUsers',[]);
                    var result = response.getReturnValue();
                    component.set('v.data.dailyLog',result.Dailylog);
                    helper.data.dailylog = result.Dailylog;
                    component.set('v.data', helper.data);
                    
                    if(result.IsSuccess=='true')
                    {
                        //localStorage.setItem("data",JSON.stringify(helper.data));
                        if(component.get('v.data.dailyLog.Day_ended_time__c	')==null){
                            helper.showToast("Day started ","Success");
                        }else{
                            helper.showToast("Day ended","Success");
                        }
                        component.set('v.spinner',false);
                        //it used When Before Starting the Day if Visits Existed from Missed visit
                        // then it will be Add the dialy log to that existed visits 
                        if(component.get('v.pastVisit')){
                            helper.createPastVisit(component,event,helper);
                        }
                    }
                    else if(result.IsSuccess=='daystarted')
                    {
                        helper.showToast("Day already started. Please refresh and check again","info");
                        component.set('v.spinner',false);
                    }
                    else if(result.IsSuccess =='endstarted'){
                        helper.showToast("Day already Ended. Please refresh and check again","info");
                        component.set('v.spinner',false);
                    }
                    else
                    {
                        helper.showToast("Please refresh and try again to perform action","info");
                        component.set('v.spinner',false);
                    }
                  
                    
                }
                else
                {
                    helper.showToast("Please refresh and try again to perform action","info");
                    component.set('v.unSavedUsers',[]);
                    component.set('v.spinner',false);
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
    createPastVisit:function(component,event,helper){
        component.set('v.pastVisit',false);
        var dailyLogData = helper.data.dailylog;
        var visitData = component.get('v.data.visits'); 
        var visit =[];     
        for(var i=0;i<visitData.length ; i++){
            if(visitData[i].Miss_visit__c){
                var vs = ({
                    'Daily_Log__c':dailyLogData.Id,
                    'Id':visitData[i].Id,
                    'Vehicle_Used__c':dailyLogData.Today_plan__c,
                    'Visit_Type1__c':dailyLogData.Visit_Type__c,
                    'Miss_visit__c':false,
                    'With_Companion__c':dailyLogData.With_Companion__c,
                    'Companion_name__c':dailyLogData.User__c,
                    'Status__c':'Planned',
                });
                visit.push(vs);
            }
            
        }
        if(visit.length != 0){
            helper.data.visits = visit;
            helper.checkHandler(component,event,helper,'');
        }
    },
    dailyLogFieldValidation:function(component,event,helper){
        var dailyLogData = component.get('v.dailyLogFields');
        var companions = component.get("v.unSavedUsers");
        if(dailyLogData.Todays_Plan__c == 'On tour' || dailyLogData.Todays_Plan__c == 'Other'){
            if(dailyLogData.With_Companion__c == 'Yes'){
                if(companions == null || companions.length ==0 || companions == undefined){
                    helper.showToast("Please enter companion Name","error");
                    return true;
                }
            }
              if(dailyLogData.Todays_Plan__c == 'Other'){
                if(dailyLogData.Other_Plan__c == null || dailyLogData.Other_Plan__c == ''){
                    helper.showToast("Enter Other Plan","error");
                    return true;
                }
            }
        }
        return false;
    },
    checkHandler : function(component,event,helper, reqType) {
    
        var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
        var geoFenceData =  JSON.stringify(component.get('v.geoFenceData') );
        //var data = component.get('v.visit');
        if(!window.navigator.onLine){
            localStorage.setItem("data",   JSON.stringify(data)); 
            window.scroll(0,1800);
            component.set('v.spinner',false);
            if(reqType=='checkout'){
                helper.showToast("Successfully checked out","Success");
                component.set('v.showall','true');
                component.set('v.checkout','false');
            }else if(reqType=='checkin'){
                helper.updateCurrentVisit(component,event,helper);
                helper.showToast("Successfully checked in","Success");
            }else if(reqType=='newvisit'){
                if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                    component.set("v.visitsView", true);
                }
                component.set('v.visit',{});
                component.set('v.showall',false);
                component.set('v.showall',true);
                helper.updateCurrentVisit(component,event,helper);
                helper.showToast("Visit Created Successfully","Success");

            }else if(reqType=='missed'){
                helper.showToast("You missed this visit ","info");
                
            }
        }else{
            component.set('v.spinner',true);
            var action1 =component.get("c.upsertVisits");
            action1.setParams({
                'visitList':  JSON.stringify(data.visits) ,
                'visitFunction':reqType,
                'geoFence':geoFenceData
            });
            action1.setCallback(this,function(response){
                //helper.data.visits = response.getReturnValue().TodaysVisits;
                if(response.getState() == "SUCCESS"){
                    var retVal = response.getReturnValue().isSuccess;
                    if(retVal){
                        helper.data.visits = response.getReturnValue().TodaysVisits;
                        component.set('v.data',  helper.data)
                        localStorage.setItem("data", JSON.stringify(helper.data));
                        //alert(JSON.stringify(response.getReturnValue().TodaysVisits));
                        
                        console.log('get',response.getState());
                        window.scroll(0,1800);
                        component.set('v.spinner',false);
                        if(reqType=='checkout'){
                            helper.showToast("Successfully checked out","Success");
                            component.set('v.showall','true');
                        }else if(reqType=='checkin'){
                            helper.showToast("Successfully checked in","Success");
                            helper.updateCurrentVisit(component,event,helper);
                        }else if(reqType=='newvisit'){  
                            if ($A.get("$Browser.formFactor") !== 'DESKTOP') {
                                component.set("v.visitsView", true);
                            }
                            component.set('v.visit',{});
                            component.set('v.showall',false);
                            component.set('v.showall',true);
                            helper.updateCurrentVisit(component,event,helper);
                            helper.showToast("Visit Created Successfully","Success");
                        }else if(reqType=='missed'){
                            helper.showToast("You missed this visit ","info");
                            component.set('v.showall',false);
                            component.set('v.showall',true);
                            helper.createMissVisit(component,event,helper);
                            
                        }
                        else if(reqType == '')
                        {
                            component.set('v.showall',false);
                            component.set('v.showall',true);
                        }
                        
                        //var showAll = component.get('v.showall');
                        //component.set('v.showall', !showAll);
                    }else{
                        component.set('v.spinner',false);
                        component.set('v.showLocationUpdate',true);
                      
                    }
                    
                    
                } 
            });
            $A.enqueueAction(action1);
            
            
        }
        
    },
    updateStoreLocation: function(component,event,helper, reqType){
        var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
        
        var action =component.get("c.updateGeolocation");
        //action1.setParams({'visitList':  JSON.stringify(data.visits)  });
        action.setParams({
            'geoFence':  JSON.stringify(component.get('v.geoFenceData')),
            'visitList':  JSON.stringify(data.visits) ,
        });
        action.setCallback(this,function(response){
            helper.data.visits = response.getReturnValue();
            if(response.getState() == "SUCCESS"){
                helper.showToast("Updated checkin location","Success");
                var retValue = response.getReturnValue();
                helper.data.visits = retValue.TodaysVisits;
                component.set('v.spinner',false);
            } 
            else if (response.getState() == "ERROR") {
                component.set('v.spinner',false);
                var errors = response.getError();
                console.log(errors);
            }
        });
        $A.enqueueAction(action);
    },
    
    createMissVisit:function(component,event,helper){
        var future = component.get('v.futureVisit');
        var currentVisit = component.get('v.data.currentvisit');
        var d = new Date();
        var eid = 'V'+component.get('v.EIdFormat')+d.getMilliseconds()+'T';
        //alert(eid);
        var futureVisit = ({
            'EId__c':eid,
            'Miss_visit__c':true,
            'Status__c':'Planned',
            'Account1__c':currentVisit.Account1__c == undefined? '' : currentVisit.Account1__c ,
            'Visit_for__c':currentVisit.Visit_for__c,
            'lead__c':currentVisit.Lead__c == undefined? '' : currentVisit.Lead__c,
            'Other_Visit__c':currentVisit.Other_Visit__c == undefined? '' : currentVisit.Other_Visit__c,
            'Planned_Start_Time__c' : future.Planned_Start_Time__c,
            'Approval_Status__c':'Approved'
        });
        var action1 =component.get("c.upsertVisits");
        
        action1.setParams({'visitList':  '['+JSON.stringify(futureVisit) + ']',
                           'visitFunction':'missVisit',
                           'geoFence':''
                          });
        action1.setCallback(this,function(response){
            helper.data.visits = response.getReturnValue().TodaysVisits;
            if(response.getState() == "SUCCESS"){
                var retValue = response.getReturnValue();
                component.set('v.data',  helper.data)
                localStorage.setItem("data", JSON.stringify(helper.data));
                helper.visitsCount(component, event, helper);
                
                console.log('In 329 Line>> Success');
            } 
        });
        $A.enqueueAction(action1);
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
    addProductRecord: function(component, event,visitId,StoreId) {
        var productList = component.get("v.orderItemList");
        productList.push({
            'sobjectType': 'Order_Item__c',
            'Product__c': '',
            'Quantity__c': '',
            'Unit_Price__c': '',
            'Tax_Percent__c': '',
            'Total_Amount__c':'',
            'Product_Name__c':''
        });
        component.set("v.orderItemList", productList);
    },     
  
    addStockRecord: function(component, event) {
        var items = component.get('v.Stocks');
        items.push({
            'sObjectType': 'Dealer_stock__c',
            'Visit__c':component.get('v.data.currentvisit.Id'),
            'Visit_for__c':component.get('v.data.currentvisit.Visit_for__c'),
            'Account__c':component.get('v.data.currentvisit.Account1__c'),
            'Product_Category__c': '',
            'Product__c':'',
            'Product_Text__c':'',
            'Product_categorytext__c':'',
            'Quantity__c': '',
            'UOM__c': 'Nos',
            'Comments__c': '',
            
            
            
            [component.get('v.data.currentvisit.Visit_for__c')]: component.get('v.data.currentvisit.Account1__r.Name')
        });
        component.set("v.Stocks", items);
        
        
    },

    saveInvoice : function(component,event,helper) {  
        
        var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
        if(component.get('v.data.offlineRecords') == 0){
            component.set('v.spinner', true);
            
            var orderList = component.get('v.orderItemList')
            console.log('2: '+orderList.length);
            var action=component.get("c.upsertInvoiceItem");
            action.setParams({'orderItemList':component.get('v.orderItemList'),
                              'storeId':data.currentvisit.Account1__c,
                              'visitId':data.currentvisit.Id,
                             });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    
                    var ret=response.getReturnValue();
                    console.log(ret);
                    
                    component.set("v.orderItemList", []);
                    component.set('v.cartProductIds',[]);
                    component.set('v.deleteOrderList',[]);
                    component.set('v.cartItems',[]);
                    component.set('v.GrandTotal',0.00); 
                    component.set("v.visitsView",true);
                    component.set("v.showinvoice",false);
                    component.set("v.showinvoiceHeader",false);
                    component.set('v.comments','');
                    
                    helper.showToast("Invoice saved successfully","success");
                    
                }
                else if (response.getState() == "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                component.set('v.spinner', false);     
            });
            $A.enqueueAction(action); 
        }else{
            helper.showToast('Please sync the offline records!','error');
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
    StartPageDropdownList : function(component, event, helper){
        var usr = component.get('v.user');
        var searchText = component.find("companionSearch").get("v.value");
        var matchingUser = [];
        if (searchText == '' || searchText == null) {
            /*for (var i = 0; i < usr.length; i++) {
                
                matchingUser.push({
                    Id: usr[i].Id, 
                    Name: usr[i].Name,
                    Icon:  'standard:user',
                    size:'small'
                });
            }*/
            component.set('v.searchcompanion',matchingUser);
        }
        else{
            for (var i = 0; i < usr.length; i++) {
                if (usr[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchingUser.push({
                        Id: usr[i].Id, 
                        Name: usr[i].Name,
                        Icon:  'standard:user',
                        size:'small'
                    });
                }
            }
            component.set('v.searchcompanion',matchingUser);
        }
    },
    updateCompanion: function(component, event, helper){
        
        //component.set('v.dailyLogFields.User__c',event.currentTarget.dataset.id);
        //component.set('v.textSearch1',event.currentTarget.dataset.name);
       
        
        
        var edi = event.currentTarget.dataset.id;
        var accounts = component.get('v.searchcompanion');
        var unSavedUsers = component.get("v.unSavedUsers");
        
        // Check if the user with the same Id already exists in unSavedUsers
        var userAlreadyExists = unSavedUsers.some(function(user) {
            return user.Id === edi;
        });
        
        
        if (userAlreadyExists) {
            component.set('v.textSearch1', '');
            helper.showToast('User already exists','info');
        } else {
            // User doesn't exist, add to unSavedUsers
            for (var i = 0; i < accounts.length; i++) {
                if (accounts[i].Id === edi) {
                    component.set('v.textSearch1', '');
                    unSavedUsers.push(accounts[i]);
                    break;
                }
            }
        }
        
        // Clear searchUsers and update unSavedUsers
        component.set('v.searchcompanion',[]); 
        component.set("v.unSavedUsers", unSavedUsers);
        
        
        
        
        
        
        
    },
    handleSearchVisit: function(component, event, helper){
        var visitForValue = component.get('v.visit.Visit_for__c');
        var dataSrch = [];
        var matchingLead = [];
        switch (visitForValue){
            case 'Lead':
                matchingLead.push({
                    Id: "newLead",
                    Name: "Create Lead",
                    Icon: 'utility:new',
                    size: 'small',
                    bgcolor:'background-color:white'
                });
                dataSrch = helper.data.lead;
                break;
            case 'Dealer':
                dataSrch = helper.data.Dealer;
                break;
            case 'Distributor':
                dataSrch = helper.data.Distributor;
                break;
            case 'Retailer':
                dataSrch = helper.data.Retailer;
                break;
            case 'Modern Trade':
                dataSrch = helper.data.ModrenTrade;
                break;
                
        }       
       
        var searchText = component.get('v.textSearch');
        if (searchText == '' || searchText == null) {
            component.set('v.searchVisitFor',matchingLead);
        }
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    if(matchingLead.length <50){
                        matchingLead.push({
                            Id: dataSrch[i].Id, 
                            Name: dataSrch[i].Name,
                            City:dataSrch[i].City__c,
                            CustomerCode:visitForValue == 'Lead'? dataSrch[i].Lead_Preference__c:dataSrch[i].Customer_Preference__c,
                            Icon: 'standard:user',
                            size:'small',
                            bgcolor:'background-color:'
                        });
                    }
                }
            }
            component.set('v.searchVisitFor',matchingLead);
        }
    },
    updateVisitFor: function(component, event, helper){
        component.set('v.visit.Lead__c','');
        component.set('v.visit.opportunity__c','');
        component.set('v.visit.Dealer__c','');
        component.set('v.visit.Retailer__c','');
        component.set('v.visit.Distributor__c','');
        component.set('v.searchVisitFor',[]);  
        component.set('v.oppSearch',[]);
        var visitForValue = component.get('v.visit.Visit_for__c');
        switch (visitForValue){
            case 'Lead':
                var ledId = event.currentTarget.dataset.id;
                if(ledId == "newLead"){
                    if(!window.navigator.onLine){
                        helper.showToast('You are offline!','info');
                    }
                    else
                    {
                        component.set('v.isNewCreateLead',true);
                    }
                }else{
                    component.set('v.textSearch',event.currentTarget.dataset.name);
                    component.set('v.visit.Lead__c',event.currentTarget.dataset.id);
                    component.set('v.visit.AccountName__c', event.currentTarget.dataset.name);
                    component.set('v.visit.CustomerPreference__c', event.currentTarget.dataset.customerpref);
                }
                break;
            case 'Dealer':
                component.set('v.textSearch',event.currentTarget.dataset.name);
                component.set('v.visit.Account1__c',event.currentTarget.dataset.id);
                 component.set('v.visit.AccountName__c', event.currentTarget.dataset.name);
                    component.set('v.visit.CustomerPreference__c', event.currentTarget.dataset.customerpref);
                break;
            case 'Distributor':
                component.set('v.textSearch',event.currentTarget.dataset.name);
                component.set('v.visit.Account1__c',event.currentTarget.dataset.id);
                 component.set('v.visit.AccountName__c', event.currentTarget.dataset.name);
                    component.set('v.visit.CustomerPreference__c', event.currentTarget.dataset.customerpref);
                break;
            case 'Modern Trade':
                component.set('v.textSearch',event.currentTarget.dataset.name);
                component.set('v.visit.Account1__c',event.currentTarget.dataset.id);
                 component.set('v.visit.AccountName__c', event.currentTarget.dataset.name);
                    component.set('v.visit.CustomerPreference__c', event.currentTarget.dataset.customerpref);
                break;   
         
        }              
    },
 

    /**======================New Visit starts===================================**/
    
    getVisitValidation: function(component, event, helper){
        var visitData = component.get('v.visit');
        if((visitData.Lead__c == '' || visitData.Lead__c == null || visitData.Lead__c == undefined) && visitData.Visit_for__c == 'Lead'){
            helper.showToast('Please Select lead','warning');
            return true;
        }
        
        else if((visitData.Account1__c == '' || visitData.Account1__c == null || visitData.Account1__c == undefined)&& visitData.Visit_for__c == 'Dealer') {
            helper.showToast('Please Select Dealer','warning');
            return true;
        }
        else if((visitData.Account1__c == '' || visitData.Account1__c == null || visitData.Account1__c == undefined) && visitData.Visit_for__c == 'Distributor'){
                helper.showToast('Please Select Distributor','warning');
                return true;
       }
        else if((visitData.Account1__c == '' || visitData.Account1__c == null || visitData.Account1__c == undefined) && visitData.Visit_for__c == 'Modern Trade'){
                helper.showToast('Please Select Modern Trade','warning');
                return true;
        }
        
       else if((visitData.Other_Visit__c == '' || visitData.Other_Visit__c == null || visitData.Other_Visit__c == undefined )&& visitData.Visit_for__c == 'Other'){
                    helper.showToast('Please Enter other visit','warning');
             return true;
         }
        var now = new Date();
        var todayISOString = now.toISOString();
        
        // Extract the date and time components
        var currentDate = todayISOString.split('T')[0];
        var currentTime = todayISOString.split('T')[1].substring(0, 5); // Extract HH:MM
        
        // Extract the date and time components from Planned_Start_Time__c
        var plannedStartDate = visitData.Planned_Start_Time__c.split('T')[0];
        var plannedStartTime = visitData.Planned_Start_Time__c.split('T')[1].substring(0, 5); // Extract HH:MM
        
        // Compare dates and times
        if (currentDate > plannedStartDate || (currentDate === plannedStartDate && currentTime > plannedStartTime)) {
            helper.showToast('Past date and time cannot be selected', 'warning');
            return true;
        }
        
    },
    fileValidation: function(component, event, helper){
      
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
                   return;
               }
            }
            component.set('v.spinner', false);     
        });
        $A.enqueueAction(action); 
    },
    /**======================Visit End===================================**/

    /**=========================Order New==================================**/
    
    
    
    AddNewProduct: function(component, event, helper){
        var matchedProduct = component.get("v.ListProducts");
        matchedProduct.push({
            'sobjectType': 'Order_Item__c',
            'Product__c': '',
            'Quantity__c': '',
            'Minmum_eligibe_Quantity__c':0,
            'Unit_price__c': 0,
            'Tax__c': 0,
            'Scheme__c':'',
            'Available_Stock__c':0,
            'Tax_Amount__c':0,
            'Total_Amount__c':0,
            'Product_Name__c':'',
            'SchemeList':[],
            'Discount__c':0,
            'Discount_for_minimum_qant__c':0,
            'Product_Image_Url__c':'',
            
        });
        
        
        //On starting to show all the products
        component.set('v.ListProducts',matchedProduct);
        component.set('v.srchProCode','');
        component.set('v.srchItem','');
        component.set('v.srchProDes','');
    },
    searchOrderProductVals : function(component, event, helper,index) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            
            var PriceBookItems =  component.get('v.PriceBookItem');
            var CustomerPrefrecnce = component.get("v.CustomerPrefrecnce");
            if(PriceBookItems.length == 0 && (CustomerPrefrecnce == 'Ice Cream' || CustomerPrefrecnce == 'Whipping'))
            {
                helper.showToast('Product Prices were not fetched. Please click Cancel and try again!', 'Warning');  
            }
            else
            {
                
                var products= component.get('v.ProdctValueForSeaching');
                var pr=JSON.parse(JSON.stringify(products));
                // console.log(pr);
                var items = component.get('v.ListProducts');
                var searchText = items[index].Product_Name__c;
                
                var matchprds=[];
                if(searchText !=''){
                    for(var i=0;i<products.length; i++){ 
                        if(matchprds.length <30){
                            if(products[i].Name.toLowerCase().indexOf(searchText.toLowerCase())  != -1  ){
                                matchprds.push( products[i] );
                            } 
                        }
                    } 
                    if(matchprds.length >0){
                        component.set('v.matchproducts',matchprds);
                        //console.log(matchprds);
                    }
                }else{
                    component.set('v.matchproducts',[]);
                }
            }
        }
    },
    
    getPriceBook: function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            var PriceGroup = component.get('v.data.currentvisit.Visit_for__c') == 'Lead' ? component.get('v.data.currentvisit.Lead__r.Price_Group__c') : 
            component.get('v.data.currentvisit.Account1__r.Price_Group__c');
            //Used to get the Inventory Location
           component.set('v.spinner', true);  
            
            var action=component.get("c.getpriceBook");
            action.setParams({
                'siteName':component.get('v.SiteName'),
                'PriceGroup':PriceGroup,
            });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var result = response.getReturnValue();
                    component.set('v.PriceBookItem',result.priceBookItems);
                  
                    //alert(JSON.stringify(result.priceBookItems));
                }
                component.set('v.spinner', false);     
            });
            $A.enqueueAction(action); 
            
            
            
            helper.getInventoryLocation(component,event,helper);
            
        }
      
      
    },
    
     
    getInventoryLocation: function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
			  //component.set('v.spinner', true);    
            //Used to get the Inventory Location
            var CustomerPreference = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');

            if(CustomerPreference != '' && siteval != '')
            {
                 
                  console.log('SiteName===>'+siteval);
                //this Inventory Location need only for Ice Cream And Whipping
                var Category = (CustomerPreference === 'Ice Cream' || CustomerPreference === 'Whipping' || CustomerPreference === 'Other') ? 
                    'Finished Good' : 'Freezer';
                var action=component.get("c.getpriceInventoryLocation");
                action.setParams({
                    'siteName':siteval,
                    'Category':Category,
                });
                action.setCallback(this,function(response){ 
                    if(response.getState() == "SUCCESS"){ 
                        var result = response.getReturnValue();
                        component.set('v.InventoryLocationCode',result);
                          console.log('InventoryLocationCode===>'+result);
                    }
                    component.set('v.spinner', false);     
                });
                $A.enqueueAction(action); 
            }
        }
        
    },
    
    GetProductslist: function(component, event, helper){
      
        var ret = component.get('v.data.products');
        var customerpref = component.get('v.CustomerPrefrecnce');
        var matchedProduct = [];
        
        if(customerpref == 'Freezer')
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c == 'FRZR')
                {
                    matchedProduct.push(ret[i]);
                    
                }
            }
        }
        else if(customerpref == 'Ice Cream')
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c == 'CAM')
                {
                    matchedProduct.push(ret[i]);
                }
            }
        }
        else if(customerpref == 'Whipping')
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c == 'WHIPPING CREAM')
                {
                    matchedProduct.push(ret[i]);
                }
            }
        }
        else if(customerpref == 'Other')
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c == 'OTH_RS')
                {
                    matchedProduct.push(ret[i]);
                }
            }
        }
        //on starting if they changed the Product Category 
        component.set("v.ProdctValueForSeaching",matchedProduct); 
        
        helper.getInventoryLocation(component,event,helper);
        
      
    },
    
    getGrandTotal: function(component, event, helper){
        var index = event.currentTarget.dataset.record;
        var oitems = component.get('v.ListProducts');
        var quantity = oitems[index].Quantity__c !== undefined && oitems[index].Quantity__c !== '' ? parseFloat(oitems[index].Quantity__c) : 0;
        var unitPrice = oitems[index].Unit_price__c !== undefined && oitems[index].Unit_price__c !== '' ? parseFloat(oitems[index].Unit_price__c) : 0;
        if(quantity >= oitems[index].Minmum_eligibe_Quantity__c)
        {
            var discount = oitems[index].Discount_for_minimum_qant__c !== undefined && oitems[index].Discount_for_minimum_qant__c !== '' ? parseFloat(oitems[index].Discount_for_minimum_qant__c) : 0;
            oitems[index].Discount__c =  oitems[index].Discount_for_minimum_qant__c !== undefined && oitems[index].Discount_for_minimum_qant__c !== '' ? parseFloat(oitems[index].Discount_for_minimum_qant__c) : 0;
        }
        else
        {
            var discount = 0;
            oitems[index].Discount__c = 0;
        }
        
        
     
        var tax = oitems[index].Tax__c !== undefined && oitems[index].Tax__c !== '' ? parseFloat(oitems[index].Tax__c) : 0;
        var discountAmount = (unitPrice * quantity * discount) / 100;
        var subtotal = (unitPrice * quantity) - discountAmount;
        var taxAmount = (subtotal * tax) / 100;
        var totalAmount = subtotal + taxAmount;
     
        oitems[index].Tax_Amount__c = taxAmount;
        oitems[index].Total_Amount__c = totalAmount;
        component.set('v.ListProducts', oitems);
        
        var grandTotal = 0;
        var oit = component.get('v.ListProducts');
        for (var i = 0; i < oit.length; i++) {
            grandTotal += parseFloat(oit[i].Total_Amount__c);
        }
        grandTotal = parseFloat(grandTotal.toFixed(2)); 
        component.set('v.GrandTotal', grandTotal); 
        
    },
    
    saveOrder : function(component,event,helper) {  
        
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
            var visitFor = data.currentvisit.Visit_for__c;
            var visitId = data.currentvisit.Id;
            var storeId = visitFor=='Lead' ? component.get('v.data.currentvisit.Lead__c') :component.get('v.data.currentvisit.Account1__r.Id') ;
            var ordLine = component.get('v.ListProducts');
            
            var orderLineItems = [];
            for(var i=0;i<ordLine.length ;i++){
                var oit = {};
                oit.Account__c = component.get('v.data.currentvisit.Account1__r.Id');
                oit.Lead__c = component.get('v.data.currentvisit.Lead__c');
                oit.Visit__c = visitId;
                oit.Product__c = ordLine[i].Product__c;
                oit.Product_Name__c = ordLine[i].Product_Name__c;
                oit.Tax__c = ordLine[i].Tax__c;
                oit.Scheme__c = ordLine[i].Quantity__c < ordLine[i].Minmum_eligibe_Quantity__c ? '' :ordLine[i].Scheme__c;
                oit.Quantity__c= ordLine[i].Quantity__c;
                oit.Unit_price__c = ordLine[i].Unit_price__c;
                oit.Available_Stock__c = ordLine[i].Available_Stock__c;
                oit.Total_Amount__c = ordLine[i].Total_Amount__c;
                oit.Discount__c = ordLine[i].Discount__c;
                oit.Tax_Amount__c = ordLine[i].Tax_Amount__c;
                oit.Discount_for_minimum_qant__c = ordLine[i].Discount_for_minimum_qant__c;
                oit.Minmum_eligibe_Quantity__c = ordLine[i].Minmum_eligibe_Quantity__c;
                oit.Product_Image_Url__c=ordLine[i].Product_Image_Url__c;
                
                
                orderLineItems.push(oit);
            }
             var sentToERp=component.get('v.sentToERp');
            component.set('v.spinner', true);
            
            var action=component.get("c.upsertOrderItem");
            action.setParams({'orderItemList':orderLineItems,
                              'storeId':storeId,
                              'comments':component.get('v.comments'),
                              'visitId':visitId,
                              'Site':component.get('v.SiteName'),
                              'visitFor':visitFor,
                              'CustomerPref':component.get('v.CustomerPrefrecnce'),
                              'ShippingAddress':component.get('v.ShippingAddress'),
                              'BillingAddress':component.get('v.BillingAddress'),
                              'InventoryLocation':component.get('v.InventoryLocationCode'),
                              'sentToERp':sentToERp
                             });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var ret=response.getReturnValue();
                    console.log(ret);
                    component.set("v.editOrder",false);
                   // helper.data.orderitems  = ret.OrderItem;
                    //helper.data.order = ret.Orders;
                   // helper.data.currentvisit.OrderCreated__c = true;
                    component.set('v.data',helper.data);
                    component.set("v.orderItemList", []);
                    component.set('v.cartProductIds',[]);
                    component.set('v.deleteOrderList',[]);
                    component.set('v.cartItems',[]);
                    component.set('v.GrandTotal',0.00);
                    component.set("v.visitsView",true);
                    component.set("v.showorder",false);
                    component.set("v.showorderHeader",false);
                    component.set('v.comments','');
                    component.set("v.showproductCardView", false);
                    component.set("v.SiteName",'');
                    component.set("v.CustomerPrefrecnce",'');
                    if(sentToERp==true){
                        helper.showToast("Order is being sent to ERP. Once the response is received, the order status will be updated.","Info");
                    }
                    else{
                       helper.showToast("Order saved successfully","success"); 
                    }
                      component.set('v.sentToERp',false);
                    
                    
                }
                else if (response.getState() == "ERROR") {
                     component.set('v.sentToERp',false);
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                component.set('v.spinner', false);     
            });
            $A.enqueueAction(action); 
            
        }
        
    },
    validateSave : function(component,event,helper)
    {  
        var isTrue = 'Save';
        var CustomerPrefrecnce = component.get("v.CustomerPrefrecnce");
        var ordLine = component.get('v.ListProducts');
       
        
       
        if(CustomerPrefrecnce == '')
        {
            isTrue = 'CustomerPrefrecnce';
        }
        else if(component.get("v.SiteName") == '')
        {
            isTrue = 'SiteName';
        }
        else
        {
            for(var i=0;i<ordLine.length ;i++){
                if(ordLine[i].Product__c == null || ordLine[i].Product__c =='' || ordLine[i].Product__c == undefined)
                {
                    isTrue = 'Product';
                    break;
                }
                else if(ordLine[i].Quantity__c == null || ordLine[i].Quantity__c =='' || ordLine[i].Quantity__c == undefined || ordLine[i].Quantity__c == 0)
                {
                    isTrue = 'Qantity';
                    break;
                }
                  /*  else if (CustomerPrefrecnce == 'Freezer' && (ordLine[i].Unit_price__c == '' || ordLine[i].Unit_price__c == undefined || ordLine[i].Unit_price__c == null ||  ordLine[i].Unit_price__c == 0))
                    {
                        isTrue = 'Rate';
                        break;
                    }*/
                
                
            }
        }
        return isTrue;
    },
    getAddressMaster: function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
             component.set('v.spinner', true);     
            var action=component.get("c.getaddress");
            action.setParams({
                'AccountId': component.get('v.data.currentvisit.Account1__c'),
                
            });
            action.setCallback(this,function(response){ 
            
                if(response.getState() == "SUCCESS"){ 
                    var result = response.getReturnValue();
                    var ShippingAddress=[];
                    var BillingAddress=[]
                    var VisitFor = component.get('v.data.currentvisit.Visit_for__c');
                    if(VisitFor=='Distributor')
                    {
                        if(result != null && result != undefined && result != '')
                        {                            
                            for( var i=0; i< result.length ; i++)
                            {
                                if(result[i].Address_Type__c== 'Billing')
                                {
                                    
                                    component.set('v.BillingAddress', result[i].Id);    
                                    component.set('v.ShippingAddress', result[i].Id); 
                                    break;
                                }
                            }
                        }
                        
                    }
                    else
                    {
                        for( var i=0; i< result.length ; i++)
                        {
                            if(result[i].Address_Type__c== 'Billing')
                            {
                                BillingAddress.push(result[i]);
                            }
                            else
                            {
                                ShippingAddress.push(result[i]);
                            }
                        }
                        
                        component.set('v.BillingAddressList', BillingAddress);    
                        component.set('v.ShippingAddressList', ShippingAddress);    
                        if(BillingAddress.length == 1)
                        {
                            component.set('v.BillingAddress', BillingAddress[0].Id);    
                        }
                        if(ShippingAddress.length == 1)
                        {
                            component.set('v.ShippingAddress', ShippingAddress[0].Id);    
                        }
                    }
                    
                    
                }
               
                component.set('v.spinner', false);     
            });
            $A.enqueueAction(action); 
        }
        
    },
    
    /**======================Order End===================================**/
    
    /**========================Follow up ==============================**/
    checkFollowUpValidation: function(component, event, helper,dataId){
        var isTrue = false;
        var followDetails = component.get('v.Payment');
        var now = new Date();
        var today = now.toISOString();
        
        if (followDetails.Expected_Amount__c =='' || followDetails.Expected_Amount__c == undefined || followDetails.Expected_Amount__c == 0 || followDetails.Expected_Amount__c == null  ){
            helper.showToast('Please Enter Expected Amount','error');
            isTrue = true;
        }
        else if(followDetails.Expected_Payment_Date__c == '' || followDetails.Expected_Payment_Date__c == undefined){
            helper.showToast('Please Enter Expected Payment Date','error');
            isTrue = true;
        }else if (followDetails.Comments__c =='' || followDetails.Comments__c == undefined){
            helper.showToast('Please Enter Comments','error');
            isTrue = true;
        }
      
        else if(today.split('T')[0] > followDetails.Expected_Payment_Date__c.split('T')[0]){
            helper.showToast('Past date cannot be selected','error');
            isTrue = true;
        }
        else{
            var currentVisit = helper.data.currentvisit;
            component.set('v.Payment.Visit_for__c',helper.data.currentvisit.Visit_for__c);
            component.set('v.Payment.Visit__c',helper.data.currentvisit.Id);
            component.set('v.Payment.Account__c',helper.data.currentvisit.Account1__c);
            var visitfor = helper.data.currentvisit.Visit_for__c;
        }
        return isTrue;
        
    },
    saveFollowuphelper: function(component, event, helper)
    {
        var data = JSON.parse(JSON.stringify(component.get('v.data')));
        
        if(!window.navigator.onLine)
        {
             
            localStorage.setItem("data",JSON.stringify(data));
            helper.showToast("Payment Followup saved successfully","success");
            component.set('v.showPaymentPopup',false);
            component.set("v.visitsView", true);
            component.set('v.Payment',{});
        }
        else
        {
            component.set('v.spinner', true);    
            var payment = component.get('v.Payment');
            console.log(payment)
            
            var action=component.get("c.savePaymentFollowUp");
            action.setParams({'payment':payment});
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var ret=response.getReturnValue();
                    component.set('v.Payment',{});
                    helper.showToast("Payment Followup saved successfully","success");
                    component.set("v.visitsView", true);
                }
                else if (response.getState() == "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                component.set('v.showPaymentPopup',false);
                component.set('v.spinner', false); 
            });
            $A.enqueueAction(action); 
            
        }
    },
    /**======================competitions ===========================**/
    //Based on the customer Prefrence Product Catogries will change
    GetRelatatedProductCat: function(component, event,helper) 
    {
        
        var ret = helper.data.ProductCate;
        var VisitFor = component.get('v.data.currentvisit.Visit_for__c');
        var CustomerPreference =  VisitFor == 'Lead' ?   component.get('v.data.currentvisit.CustomerPreference__c') != null ?  component.get('v.data.currentvisit.CustomerPreference__c'):   component.get('v.data.currentvisit.Lead__r.Lead_Preference__c') :
                      component.get('v.data.currentvisit.CustomerPreference__c') != null ? component.get('v.data.currentvisit.CustomerPreference__c'): component.get('v.data.currentvisit.Account1__r.Customer_Preference__c');
        var matchedProductCat = [];
        
        for (var i = 0; i < ret.length; i++) {
            if (CustomerPreference == 'Freezer' && (ret[i].Name == 'OTH_RS' || ret[i].Name == 'FRZR')) {
                matchedProductCat.push(ret[i]);
            } else if (CustomerPreference == 'Ice Cream' && (ret[i].Name == 'CAM' || ret[i].Name == 'FRZR' || ret[i].Name == 'OTH_RS')) {
                matchedProductCat.push(ret[i]);
            } else if (CustomerPreference == 'Whipping' && (ret[i].Name == 'WHIPPING CREAM' || ret[i].Name == 'FRZR' || ret[i].Name == 'OTH_RS')) {
                matchedProductCat.push(ret[i]);
            }
        }
        
        component.set("v.ProductCateBasedOnCustomerPref", matchedProductCat); 
        
      
    },
    addCompetRecord: function(component, event) {
        var items = component.get('v.Competitions');
        items.push({
            'sObjectType': 'Competition__c',
            //'Product_Category__c': component.get('v.selectedPro'),
            'Product_Category__c': '',
            'Product_Category_Text__c':'',
            'Product__c':'',
            'Id':null,
            'Product_Text__c':'',
            'Competitor__c': '',
            'Display_boards__c': 'Yes',
            'Special_offer_going_on__c': 'Yes',
            'Competitor_Name__c':'',
            'Special_offer_details__c':'',
            'Comments__c':'',
            'Visit__c':component.get('v.data.currentvisit.Id'),
            'Visit_for__c':component.get('v.data.currentvisit.Visit_for__c'),
            'Account__c':component.get('v.data.currentvisit.Account1__c'),
            [component.get('v.data.currentvisit.Visit_for__c')]: component.get('v.data.currentvisit.Account1__r.Name')
        });
        component.set("v.Competitions", items);
    },
    handleSearchCompProductCat: function(component, event, helper,index){
        var dataSrch = [];
        var matchingProductCat = [];
        dataSrch =component.get('v.ProductCateBasedOnCustomerPref');
        var items = component.get('v.Competitions');
        var searchText = items[index].Product_Category_Text__c;
        //alert('searchText'+ searchText);
        if (searchText == '' || searchText == null) {
            var index = event.currentTarget.dataset.record;
            var eid = event.currentTarget.dataset.id;
            var Name = event.currentTarget.dataset.name;
            var items = component.get('v.Competitions');
            items[index].Product_Category__c = '';
            items[index].Product_Category_Text__c = '';
            items[index].Product__c = '';
            items[index].Product_Text__c = '';
            component.set("v.Competitions", items);
            component.set('v.searchCompProducts',[]);
            component.set('v.searchCompProductCat',[]);
            component.set('v.FilteredCompProducts', ''); 
        }
        else{
            for (var i = 0; i < dataSrch.length; i++){
                if (dataSrch[i].Product_Category_Name__c.toLowerCase().indexOf(searchText.toLowerCase()) != -1){
                    matchingProductCat.push({
                        Id: dataSrch[i].Id, 
                        Name: dataSrch[i].Name,
                        ProductCat:dataSrch[i].Product_Category_Name__c,
                        Icon: 'standard:default',
                        size:'small'
                    });
                }
            }
            component.set('v.searchCompProductCat',matchingProductCat);
        }
    },
    getRelatedCompProduct: function(component, event, helper,eid){
        var ProductData =  helper.data.products;
        var filterProduct = ProductData.filter(function(pro) {
            return pro.Product_Category1__c === eid;
        });
        component.set('v.FilteredCompProducts', filterProduct);
    },
    searchCompProductVals: function(component, event, helper,index){
        var dataSrch = [];
        var matchingProduct = [];
        dataSrch = component.get('v.FilteredCompProducts');
        var items = component.get('v.Competitions');
        var searchText = items[index].Product_Text__c;
        if (searchText == '' || searchText == null) {
            var index = event.currentTarget.dataset.record;
            var eid = event.currentTarget.dataset.id;
            var Name = event.currentTarget.dataset.name;
            var items = component.get('v.Competitions');
            items[index].Product__c = '';
            items[index].Product_Text__c = '';
            component.set("v.Competitions", items);
            component.set('v.searchCompProducts',[]);
        } 
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchingProduct.push({
                        Id: dataSrch[i].Id, 
                        Name: dataSrch[i].Name,
                        Icon: 'standard:default',
                        size:'small'
                    });
                }
            }
            component.set('v.searchCompProducts',matchingProduct);
        }
    },
    
  
    ValidateCompetitions: function(component, event, helper)
    {
        var isTrue = true;
        var comp = component.get('v.Competitions');
        for(var i=0; i<comp.length;i++){
            if(comp[i].Product_Category__c == '' || comp[i].Product_Category__c == undefined || comp[i].Product_Category__c == null ){
                helper.showToast('Please Select Product Category','error');
                isTrue = false;
                break;
            }
            else if(comp[i].Product_Text__c != null && comp[i].Product_Text__c!= '' &&  comp[i].Product__c=='' )
            {
                helper.showToast('Please select a product','error');
                isTrue = false;
                break;
            }
            else if(comp[i].Competitor__c == '' && comp[i].Competitor_Name__c.trim()  == ''){
                helper.showToast('Please Search or Enter competitor Name','error');
                isTrue = false;
                break;
            }
             else if(comp[i].Special_offer_going_on__c == 'Yes' && comp[i].Special_offer_details__c == '' ){
                helper.showToast('Please Enter Special Offer Details','error');
                 isTrue = false;
                 break;
             }
           
        }
        return isTrue;
    },
    SaveCompetitionshelper: function(component, event, helper)
    {
        
        var data = JSON.parse(JSON.stringify(component.get('v.data')));
        
        if(!window.navigator.onLine)
        {
            localStorage.setItem("data",JSON.stringify(data));
            helper.showToast("Competitions created successfully","success");
            component.set('v.showCompetPopup',false);
            component.set('v.fileUploadInComp',false);
            component.set('v.Competitions',[]);
            component.set("v.visitsView", true);
        }
        else
        {
            component.set('v.spinner', true);    
            var items= component.get('v.Competitions');
            console.log(items)
            var action=component.get("c.saveCompetition");
            action.setParams({'items':items,
                              'Visit':component.get('v.data.currentvisit.Id')});
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var ret=response.getReturnValue();
                    
                    
                    helper.showToast("Competitions created successfully. Please upload images","success");
                    component.set('v.Competitions',ret);
                    component.set('v.fileUploadInComp',true);
                }
                else if (response.getState() == "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                //component.set('v.showCompetPopup',false);
                component.set('v.spinner', false); 
            });
            $A.enqueueAction(action); 
        }
    },
    
    productpicklist: function(component, event, helper){
        var picklistValues = [];
        var products = helper.data.ProductCate;
        for(var i=0; i<products.length ; i++){
            picklistValues.push({Name:products[i].Name,id:products[i].Id});
        }
        component.set('v.productCat',[]);
        component.set('v.productCat',picklistValues);
        component.set('v.selectedPro',picklistValues[0].id);
        component.set('v.proCategory',picklistValues[0].Name);
    },
    getProductLineItems: function(component, event, helper){
        var visitId = component.get('v.data.currentvisit.Id');
        var action=component.get("c.getOrderLineItems");
        action.setParams({'visitId':visitId});
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var retValue = response.getReturnValue();
                helper.data.orderitems = retValue.OrderItem;
                helper.data.OrderProduct = retValue.OrderProduct;
                helper.getEditDetails(component, event, helper);
                  component.set('v.disableCart',false);
            }else {
                console.error("Error fetching records: " + state);
            }
            
        });
        $A.enqueueAction(action); 
    },
    getEditDetails: function(component, event, helper){
        var productcat = component.get('v.data.ProductCate');
        var proOrders =  component.get('v.data.OrderProduct'); 
        
        var oitems = helper.data.orderitems;
        console.log('oitems: '+JSON.stringify(oitems));
        var cartItems = component.get('v.cartItems');
        var ordItmLst = component.get("v.orderItemList");
        var cartItems = [];
        var proData = component.get('v.ListProducts');
        var grandTotal = 0;
        //console.log('cartItems: '+JSON.stringify(cartItems));
        // console.log('products: '+JSON.stringify(products));
        for(var i=0;i<oitems.length;i++){
            
            var itmsData =({
                'sobjectType': 'Order_Item__c',
                'Id': oitems[i].Id,
                'Product__c': oitems[i].Product__c,
                'Quantity__c': oitems[i].Quantity__c,
                'List_Price__c': oitems[i].Unit_price__c,
                'TaxRate__c': oitems[i].Tax__c,
                'Total_Amount__c':oitems[i].Total_Amount__c,
                'Product_Name__c':oitems[i].product_Code__c,
                'Discount__c' : oitems[i].Discount__c ,
                'Name' : oitems[i].product_Code__c,
                'Item_Description__c' : oitems[i].Item_Description__c
            });
            
            //var proIds = helper.getProductCat(helper,productcat,oitems[i].Product__c);
            grandTotal = grandTotal + oitems[i].Total_Amount__c;
            cartItems.push(itmsData);
        }
        
        //console.log('cartItems2: '+JSON.stringify(cartItems));
        //console.log('oitems: '+JSON.stringify(oitems));
        component.set('v.cartItems',cartItems);  
        component.set('v.orderItemList',cartItems)
        component.set('v.GrandTotal',parseFloat(grandTotal.toFixed(2)));
        component.set('v.comments',grandTotal)
        component.set('v.spinner', false);
    },
    resetRetFields: function(component,helper){
        component.set("v.RetFields",{
            Name : '',
            Area__c : '',
            Mobile_no__c : '',
        });
        component.set('v.isNewRet',false);
        component.set('v.isNewRet',false);
    },
    saveRetailer: function(component, event, helper) {
        var retData = component.get('v.RetFields');
        var action2 = component.get("c.saveRetailerData");
        action2.setParams({'Retailer': JSON.stringify(retData)});
        action2.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var retValue = response.getReturnValue();
                var name = component.get('v.RetFields').Name;
                component.set('v.textSearch', name);
                component.set('v.visit.Retailer__c', retValue.RetId);
                helper.data.Retailer = retValue.Retailer;
                helper.resetRetFields(component, helper);
                helper.doInitHelper(component,event,helper);
            } else {
                
                var errors = response.getError();
                if(errors[0].pageErrors[0].statusCode == 'DUPLICATES_DETECTED'){
                    helper.showToast('Retailer already there with same mobile number', 'error');
                }else{
                    helper.showToast('Error occurred while saving retailer', 'error');
                }
            }
        });
        $A.enqueueAction(action2);
    },
    
    /**======================Stock Start===================================**/
    checkStockValidation: function(component, event, helper){
        
        var stocks = component.get('v.Stocks');
        for(var i=0;i<stocks.length ; i++){
            if(stocks[i].Product_Category__c == '' || stocks[i].Product_Category__c == undefined || stocks[i].Product_Category__c == null ){
                helper.showToast('Select Product Category','error');
                return true;
            }
            else if(stocks[i].Product_Text__c != null && stocks[i].Product_Text__c!= '' &&  stocks[i].Product__c=='' )
            {
                helper.showToast('Please select a product','error');
                return true;
            }
            else if(stocks[i].Quantity__c == ''  || stocks[i].Quantity__c == undefined){
                helper.showToast('Please Enter Current Stock','error');
                return true;
            }
                else if(stocks[i].Comments__c == ''  || stocks[i].Comments__c == undefined){
                    helper.showToast('Please Enter Comments','error');
                    return true;
                }
                    else if(stocks[i].Product_Text__c != '' && stocks[i].Product__c == ''){
                        stocks[i].Product_Text__c = '';
                    }
        }
        component.set('v.Stocks',stocks);
    },
    handleSearchProductCat: function(component, event, helper,index){
        var dataSrch = [];
        var matchingProductCat = [];
        dataSrch =component.get('v.ProductCateBasedOnCustomerPref');
        var items = component.get('v.Stocks');
        var searchText = items[index].Product_categorytext__c;
        if (searchText == '' || searchText == null) {
            
            var index = event.currentTarget.dataset.record;
            var eid = event.currentTarget.dataset.id;
            var Name = event.currentTarget.dataset.name;
            var items = component.get('v.Stocks');
            items[index].Product_Category__c = '';
            items[index].Product_categorytext__c = '';
            items[index].Product__c = '';
            items[index].Product_Text__c = '';
            component.set("v.Stocks", items);
            component.set('v.searchProducts',[]);
            component.set('v.searchProductCat',[]);
            component.set('v.FilteredProducts', ''); 
        }
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Product_Category_Name__c.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchingProductCat.push({
                        Id: dataSrch[i].Id, 
                        Name: dataSrch[i].Name,
                        ProductCat:dataSrch[i].Product_Category_Name__c,
                        Icon: 'standard:default',
                        size:'small'
                    });
                }
                
            }
            component.set('v.searchProductCat',matchingProductCat);
        }
    },
    getRelatedProduct: function(component, event, helper,eid){
        var ProductData =  helper.data.products;
        
        var filterProduct = ProductData.filter(function(pro) {
            return pro.Product_Category1__c === eid;
        });
        component.set('v.FilteredProducts', filterProduct);
    },
    searchProductVals: function(component, event, helper,index){
        var dataSrch = [];
        var matchingProduct = [];
        dataSrch = component.get('v.FilteredProducts');
        var items = component.get('v.Stocks');
        var searchText = items[index].Product_Text__c;
        if (searchText == '' || searchText == null) {
            var index = event.currentTarget.dataset.record;
            var eid = event.currentTarget.dataset.id;
            var Name = event.currentTarget.dataset.name;
            var items = component.get('v.Stocks');
            items[index].Product__c = '';
            items[index].Product_Text__c = '';
            component.set("v.Stocks", items);
            component.set('v.searchProducts',[]);
        } 
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    matchingProduct.push({
                        Id: dataSrch[i].Id, 
                        Name: dataSrch[i].Name,
                        Icon: 'standard:default',
                        size:'small'
                    });
                }
            }
            component.set('v.searchProducts',matchingProduct);
        }
    },
    SaveStockHelper: function(component, event, helper)
    {
        var data = JSON.parse(JSON.stringify(component.get('v.data')));
        
        if(!window.navigator.onLine)
        {
            localStorage.setItem("data",JSON.stringify(data));
            helper.showToast("Stocks saved successfully","success");
            component.set('v.showStockPopup',false);
            component.set('v.spinner', false); 
            component.set('v.Stocks',[]);
            component.set("v.visitsView", true);
        }
        else
        {
             component.set('v.spinner', true);    
            var items= component.get('v.Stocks');
            console.log(JSON.stringify(items))
            
            var action=component.get("c.saveStock");
            action.setParams({'items':items});
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    
                    var ret=response.getReturnValue();
                    component.set('v.Stocks',[]);
                    
                    helper.showToast("Stocks saved successfully","success");
                    component.set("v.visitsView", true);
                    
                }
                else if (response.getState() == "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                component.set('v.showStockPopup',false);
                component.set('v.spinner', false); 
            });
            $A.enqueueAction(action); 
        }
    },
    /**======================Stock End===================================**/
    
    /**=======================Ticket start ==============================**/
    ValidateTicket: function(component, event, helper,dataId){
        var isTrue = true;
        var ticket = component.get('v.Ticket');
        if(ticket.Complaint_Type__c == ''){
            helper.showToast('Please Select complaint type','error');
            isTrue = false;
        }else if(ticket.Discription__c == '' || ticket.Discription__c== null || ticket.Discription__c ==  undefined){
            helper.showToast('Please Fill the description','error');
            isTrue = false;
        }
        return isTrue;
    },
    //Saving the ticket
    saveTicketshelper: function (component, event, helper){
       
        
        var data = JSON.parse(JSON.stringify(component.get('v.data')));
        
        if(!window.navigator.onLine)
        {
            localStorage.setItem("data",JSON.stringify(data));
            helper.showToast("Ticket saved successfully","success");
            component.set('v.showTicketPopup',false);
            component.set('v.fileUploadInticket',false);
            component.set('v.Ticket',{});
            component.set("v.visitsView", true);
        }
        else
        {
            component.set('v.spinner', true);    
            var ticket = component.get('v.Ticket');
            console.log(ticket)
            
            var action=component.get("c.saveTicket");
            action.setParams({'ticket':ticket});
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var ret=response.getReturnValue();
                    var ticketDat = {
                        Complaint_Type__c:ret.Complaint_Type__c,
                        Account__c:ret.Account__c,
                        Discription__c:ret.Discription__c,
                        Id:ret.Id
                    }
                    
                    component.set('v.Ticket',ticketDat);
                    component.set('v.fileUploadInticket',true);
                    helper.showToast("Ticket saved successfully. Please upload Images","success");
                   
                }
                else if (response.getState() == "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToast("Error message: " +
                                             errors[0].message);
                        }
                    }
                }
                //component.set('v.showTicketPopup',false);
                component.set('v.spinner', false); 
            });
            $A.enqueueAction(action); 
        }
        
    },
    
    /**==========================Update Location==============================**/
    
     updateCheckInStoreLocation: function(component,event,helper, reqType){
        var data =   JSON.parse( JSON.stringify(component.get('v.data') ) );
        var action =component.get("c.UpsertCheckinVisits");
        action.setParams({
            'visitList':  JSON.stringify(data.visits),
            'visitFunction':reqType,
            'geoFence':JSON.stringify(component.get('v.geoFenceData')),
            'UpdateCurrentGeoLocation':true
        });
        action.setCallback(this,function(response){
            if(response.getState() == "SUCCESS"){
                component.set('v.spinner',false);
                var retValue = response.getReturnValue();
                helper.data.visits = retValue.TodaysVisits;
                helper.showToast("Updated checkin location","Success");
            }
            else if (response.getState() == "ERROR"){
                component.set('v.spinner',false);
                var errors = response.getError();
                console.log(errors);
            }
        });
        $A.enqueueAction(action);
    },
     getAvailableStock: function(component,event,helper, reqType){
        var customerpref = component.get('v.CustomerPrefrecnce');
        var siteval = component.get('v.SiteName');
        var cateMap = component.get('v.cateMap'); 
		 component.set('v.spinner',true);        
        cateMap=Map;
        var action=component.get("c.getItemStock");
        action.setParams({'itemCategoryId':  customerpref,
                          'siteId':siteval
                         })
        action.setCallback(this,function(response){ 
            if(response.getState() == "SUCCESS"){ 
                var retValue = response.getReturnValue();
                const itemCodeToQuantityMap = {};
                
                retValue.forEach(item => {
                    const itemCode = item.itemCode;
                    const totalQuantity = parseFloat(item.totalQuantity);
                    
                    if (itemCodeToQuantityMap.hasOwnProperty(itemCode)) {
                    itemCodeToQuantityMap[itemCode] += totalQuantity;
                } 
                                 else {
                                 itemCodeToQuantityMap[itemCode] = totalQuantity;
                                 }
                                 });
                component.set('v.cateMap',itemCodeToQuantityMap); 
                console.log('itemCodeToQuantityMap '+JSON.stringify(itemCodeToQuantityMap));
            }
             component.set('v.spinner',false);
        });
        $A.enqueueAction(action);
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
    Addfreezer: function (component, event, helper,freezerid){
        let customerId = component.get("v.data.currentvisit.Account1__c"); 
        
        component.set('v.newFreezerhistoryList',
                      {'Freezer__c': freezerid,
                       'Current_Status__c': 'Assigned',
                       'Assignment_Date__c':system.today(),
                       'Assigned_By__c':customerId,
                       'Remarks__c':'',
                       'Id':null });
        
        
    },
    fetchPicklistValues: function(component) {
        var action = component.get("c.getPicklistValues");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var picklistMap = response.getReturnValue();
                  component.set("v.freezerTypeOptions", this.buildOptions(picklistMap['Freezer_Type__c'] || []));
                component.set("v.brandOptions", this.buildOptions(picklistMap['Brand__c'] || []));
                component.set("v.doorTypeOptions", this.buildOptions(picklistMap['Door_Type__c'] || []));
                component.set("v.conditionOptions", this.buildOptions(picklistMap['Condition__c'] || []));
                component.set("v.statusOptions1", this.buildOptions(picklistMap['Status__c'] || []));
                 component.set("v.brandingstatus", this.buildOptions(picklistMap['Branding_Item_Status__c'] || []));
            } else {
                var errors = response.getError();
                var errorMsg = errors && errors[0] && errors[0].message ? errors[0].message : "Unknown error";
                $A.get("e.force:showToast")
                    .setParams({
                        "title": "Error",
                        "message": "Failed to fetch picklist values: " + errorMsg,
                        "type": "error"
                    })
                    .fire();
            }
        });

        $A.enqueueAction(action);
    },

    buildOptions: function(values) {
        var options = [];
        if (values && Array.isArray(values)) {
            values.forEach(function(val) {
                options.push({ label: val, value: val });
            });
        }
        return options;
    }
})