({
    doInit : function(component, event, helper) {
        var userId = $A.get("$SObjectType.CurrentUser.Id");
        component.set('v.curUserId',userId);
        component.set('v.selMgr',userId);
        component.set('v.selPeriod','');
        console.log(component.get('v.selMgr'));
        helper.getPeriodList(component, event, helper);
        helper.getLogicsList(component, event, helper);
        helper.getUsersList(component, event, helper);
        //helper.getClonePeriodList(component, event, helper);
        //helper.getAccounts(component, event, helper);
    },
    //To Create New Admin Target
    navigateToAddNewTarget : function(component, event, helper) {
        var navigateEvent = $A.get("e.force:navigateToComponent");
        navigateEvent.setParams({
            componentDef: "c:AddNewTarget",
            componentAttributes: {
                owneId: component.set('v.selMgr')  
            }
        });
        navigateEvent.fire();
    },	
    
    //When Period Changed getting ===> all Targts
    ChangePeriodHndler: function(component, event, helper) {
        var currentuser = component.get('v.curUserId');
        component.set('v.selMgr',currentuser);
        var action = component.get("c.getTargetActuals");
        action.setParams({'period':component.get('v.selPeriod')});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                //getting all target items related to one period
                component.set("v.targetList", resultData);
                //from here the below method we will set the current target items
                var action1 = component.get("c.onSelect");
                $A.enqueueAction(action1);
            }
        });
        $A.enqueueAction(action);
    },
    
    //When User Selected ==> setting selected User Targets
    onSelect : function(component, event, helper) {
        component.set('v.spinner',true);
        
        //disable target value if seluser!= current  but for Admin Access will there   
        if( (component.get('v.curUserId') != component.get('v.selMgr')) && component.get('v.CurrentUserProfileName') != 'System Administrator' &&
           component.get('v.CurrentUserProfileName') != 'Admin'){
            component.set('v.NotcurUser',true);
        }
        else{
            component.set('v.NotcurUser',false);
        }
        
        
        //from All Target Items adding the Current Target Items for selected User
        var targetList = component.get('v.targetList');
        var curTargets = [];
        for(var i=0;i<targetList.length;i++){
            if(component.get('v.selMgr') == targetList[i].Executive_Id__c){
                curTargets.push(targetList[i]);
            }
        }
        
        
        component.set('v.curTargets',curTargets);
        
        
        component.set("v.subTargets", []);
       
        component.set('v.showSubTargets',false);
        component.set('v.spinner',false);
        component.set('v.showAccTable',false);
        component.set('v.showUserTable',false);
    
        //Adding sub heading as User Name in the left side table 
        var users = component.get('v.users');
        for(var i=0;i<users.length; i++){
            console.log('users[i].Id:' + users[i].Id);
            if(users[i].Id == component.get('v.selMgr')){
                component.set('v.userName',users[i].Name);
                break;
            }
        }
     
    },
    
    //To show Subordinate Table
    showTable: function (component, event, helper) {
        //component.set("v.MainCat", '');
        component.set('v.TargetTotal',0);
        component.set('v.spinner',true);
        var val = event.currentTarget.dataset.value; //target logic Id
        var Id = event.currentTarget.dataset.record; //Index value
        //console.log('Id-47:'+ Id+' ss '+val);//console.log(JSON.stringify(val));
        var selUser = component.get('v.selMgr');
        var targetList = component.get('v.targetList');
        var users = component.get('v.users');
        var accounts = component.get('v.accounts');
        var logicData = {};
        var subTargets = [];
        component.set("v.subTargets", []);
        var oitems= component.get('v.curTargets'); 
        component.set('v.TargetTotal',oitems[Id].Target_Value__c); //Selected Target Value
        var PId=oitems[Id].Id //selected target Item Id
        
   
        
        //Creating a map like CAMLOIC+SUMESH--TARGETITEM
        let targetMap = new Map(); 
        for(var i=0;i<targetList.length;i++){
            var extId ='';
            if(targetList[i].Executive_Id__c != null){
                extid = targetList[i].Target_Logic__c + targetList[i].Executive_Id__c;
            }
            if(targetList[i].Account_Id__c != null){
                extid = targetList[i].Target_Logic__c + targetList[i].Account_Id__c;
            }
            targetMap.set(extid,targetList[i]);
        }
        console.log('targetMap:===='+[...targetMap.entries()]);
      
        //getting Selected Logic Record
        var logics = component.get("v.logics");
        for(var i=0;i<logics.length;i++){
            if(logics[i].Id == val){
                logicData = logics[i];
                component.set('v.selTarget',logics[i].Name);
                break;
            }
        }
        //To get the Profile Name of Selected User
        var UserRec = [];
        var userId = component.get('v.selMgr');
        var users = component.get('v.users');
        var ProfileName = '';
        for(var i=0;i<users.length; i++){
            if(users[i].Id == userId){
                UserRec.push(users[i]);
                ProfileName= users[i].Profile.Name;
                component.set('v.SelUserProfile',ProfileName);
                break;
            }
        }
    

        //Setting Sub Targets for Exectives
        for(var i=0;i<users.length; i++){
           
            var extid = val + users[i].Id;
        
 
            //in the Admin Case We are showing the directly RSM's ans ZSM's we are skipping MM
            if(ProfileName=='System Administrator' || ProfileName=='Admin' )
            {
                if(users[i].Profile.Name == 'Zonal Sales Manager' || users[i].Profile.Name == 'Regional Sales Manager')
                {
                    subTargets = component.get('v.subTargets');
                    if(!targetMap.has( extid )){
                        helper.addSubTargetItem(component,logicData,users[i],null,PId,'Executive');
                    }
                    else{
                        subTargets.push(targetMap.get(extid));
                    }
                    component.set('v.showUserTable',true);
                }
                
            }
              //in the Admin Case We are showing the directly RSM's ans ZSM's we are skipping MM
           else if(ProfileName=='Zonal Sales Manager' || ProfileName=='Regional Sales Manager' )
            {
                if(users[i].RSM_ZSM__c == selUser  ){
                    subTargets = component.get('v.subTargets');
                    if(!targetMap.has( extid )){
                        helper.addSubTargetItem(component,logicData,users[i],null,PId,'Executive');
                    }
                    else{
                        subTargets.push(targetMap.get(extid));
                    }
                    component.set('v.showUserTable',true);
                }
                
                
            }
            else//for other users it is their imadiate subordinates
            {
                if(users[i].ManagerId == selUser  ){
                    subTargets = component.get('v.subTargets');
                    if(!targetMap.has( extid )){
                        helper.addSubTargetItem(component,logicData,users[i],null,PId,'Executive');
                    }
                    else{
                        subTargets.push(targetMap.get(extid));
                    }
                    component.set('v.showUserTable',true);
                }
            }
            
        }
        
        /**==========Customer Target================**/       
        /**
        
        for(var i=0;i<accounts.length; i++){
            var extid = val + accounts[i].Id;
            if(accounts[i].OwnerId == selUser){
                subTargets = component.get('v.subTargets');
                console.log('extid-a:===='+extid)
                console.log('targetMap.has( extid )-a+++:===='+targetMap.has( extid ))
                if(!targetMap.has( extid )){
                    helper.addSubTargetItem(component,logicData,UserRec[0],accounts[i],PId,'Customer');
                }
                else{
                    console.log('targetMap.get(extid)-a:===='+targetMap.get(extid))
                    subTargets.push(targetMap.get(extid));
                }
                component.set('v.showAccTable',true);
            }
            
        }**/
      
        if(subTargets.length != 0){
            component.set("v.subTargets", subTargets);
            component.set('v.spinner',false);
        }
        else{
            component.set('v.spinner',false);
        }
        component.set('v.showSubTargets',true);
        
          
        
    },
    
    //When Target Value added to restrict the Target value greater than manager target value
     handleTarget: function (component, event, helper) {
        var selectedItem = event.currentTarget;
        var index = event.currentTarget.dataset.record;
        var oitems= component.get('v.subTargets'); 
        var tot= component.get('v.TargetTotal');
        var itemTot=0;
        for(var i=0;i<oitems.length;i++){
            if(oitems[i].Target_Value__c !=undefined && oitems[i].Target_Value__c !='' ){
                itemTot=itemTot+ parseInt(oitems[i].Target_Value__c);
                console.log(itemTot+' '+oitems[i].Target_Value__c);
            } 
        }
       if(itemTot>tot){
            helper.showToast('Error','Total Target Value Greater than Manager Target','info'); 
            oitems[index].Target_Value__c=0;
            component.set('v.subTargets',oitems);
        }
    },
    
    //Done Clicking
    doneClick: function (component, event, helper) {
        component.set('v.spinner',true);
        var subTargets = component.get("v.subTargets");
        let targetMap = new Map();
        var targetList = component.get("v.targetList");
        console.log('targetList-56:===='+JSON.stringify(targetList));
        for(var i=0;i<targetList.length;i++){
            var extid ='';
            if(targetList[i].Executive_Id__c != null){
                extid = targetList[i].Target_Logic__c + targetList[i].Executive_Id__c;
            }
            if(targetList[i].Account_Id__c != null){
                extid = targetList[i].Target_Logic__c + targetList[i].Account_Id__c;
            }
            targetMap.set(extid,targetList[i]);
        }
        
        
        for(var i=0;i<subTargets.length;i++){
            var extid ='';
            if(subTargets[i].Executive_Id__c != null){
                extid = subTargets[i].Target_Logic__c + subTargets[i].Executive_Id__c;
            }
            if(subTargets[i].Account_Id__c != null){
                extid = subTargets[i].Target_Logic__c + subTargets[i].Account_Id__c;
            }
            //If Target is Existed not existed we are pushing but if existed means we are updating the target value
            if(!targetMap.has( extid )){
                targetList.push(subTargets[i]);
            }
            else{
                targetMap.get(extid).Target_Value__c = subTargets[i].Target_Value__c ;
            }
            
            
            
        }
        
        component.set("v.targetList", targetList);
        console.log('targetList-110:===='+JSON.stringify(targetList));
        
        component.set('v.showSubTargets',false);
        component.set('v.spinner',false);
     
        
    },
    
    //Cancel
    CancelClick: function (component, event, helper) {
        component.set("v.subTargets", []);
        component.set('v.showSubTargets',false);
    },
     
    //Saving
    save: function (component, event, helper) {
        console.log('TargetItems: ' + JSON.stringify(component.get("v.targetList")));
        
        component.set('v.spinner',true);
        var selperiod = component.get('v.selPeriod');
        var targetList = component.get("v.targetList"); 
        var action = component.get("c.saveTargets");
        action.setParams({'targetList':JSON.stringify(targetList),
                          'selctdperiod':selperiod
                         });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                component.set("v.targetList", resultData);
                component.set('v.curTargets',[]);
                component.set("v.subTargets", []);
                //Again Setting Current Targets Once After Saved
                var action1 = component.get("c.onSelect");
                $A.enqueueAction(action1);
                component.set('v.spinner',false);
            
                helper.showToast('Success','Targets updated!','success');
            }
        });
        $A.enqueueAction(action);
       
        
    },
    
    buttonClicked : function(component, event, helper) {
        var selectedOption = event.currentTarget.dataset.option;
        component.set("v.MainCat", selectedOption);
    },
    
    subcatListing: function(component, event, helper){
        component.set("v.MainCat", '');
    },
    /**-------------------Clone-----------------------**/
    ClonButtonClick:function (component, event, helper) {
        var targetLogic = event.currentTarget.dataset.value;
        var Id = event.currentTarget.dataset.record;
        component.set('v.indexval',Id);
        component.set('v.selTargetIdClone',targetLogic);
        component.set('v.ClonePopUp',true);
        component.set('v.CloneselPeriod','')
        component.set("v.targetListforClone", []);
    },
    Clonecancel:function (component, event, helper) {
        
        component.set('v.ClonePopUp',false);
         component.set('v.CloneselPeriod','')
        component.set("v.targetListforClone", []);
    },
  
    SaveClonePop: function (component, event, helper) 
    {
        var targetList = component.get('v.targetListforClone');
      	if(component.get('v.CloneselPeriod') == null || component.get('v.CloneselPeriod') =='')
        {
             helper.showToast('info','Please Select Clone From ','info');
        }
        else
        {
            if(targetList != null && targetList.length > 0)
            {
                component.set('v.TargetTotal',0);
                var  val = component.get('v.selTargetIdClone');
                var Id = component.get('v.indexval');
                console.log('Id-47:'+ Id+' ss '+val);
                console.log(JSON.stringify(val));
                var selUser = component.get('v.selMgr');
                var users = component.get('v.users');
                var accounts = component.get('v.accounts');
                var logicData = {};
                var subTargets = [];
                component.set("v.subTargets", []);
                var oitems= component.get('v.curTargets'); 
                console.log(oitems[Id].Target_Value__c)
                component.set('v.TargetTotal',oitems[Id].Target_Value__c);
                var PId=oitems[Id].Id
                
                if(oitems[Id].Target_Value__c < targetList[0].Parent__r.Target_Value__c)
                {
                    helper.showToast('info','Target values for the current and cloning months does not match. Please choose a different month.','info');
                    component.set('v.showSubTargets',false);
                }
                else
                {
                    component.set('v.spinner',true);
                    console.log('targetList-56:===='+JSON.stringify(targetList));
                    console.log(targetList.length);
                    
                    
                    //=================to get target logic with ExecutiveID=============
                    let targetMap = new Map();
                    for(var i=0;i<targetList.length;i++){
                        var extId ='';
                        if(targetList[i].Executive_Id__c != null){
                            extid = targetList[i].Target_Logic__c + targetList[i].Executive_Id__c;
                        }
                        if(targetList[i].Account_Id__c != null){
                            extid = targetList[i].Target_Logic__c + targetList[i].Account_Id__c;
                        }
                        
                        targetMap.set(extid,targetList[i].Target_Value__c); 
                    }
                    console.log('targetMap:===='+[...targetMap.entries()])
                    
                    //==========to set the logic Name Subtarget table=============
                    var logics = component.get("v.logics");
                    console.log('logics[i]:===='+logics.length)
                    for(var i=0;i<logics.length;i++){
                        console.log(val+' logics[i]:==== '+logics[i].Id)
                        if(logics[i].Id == val){
                            console.log('logics[i]:===='+JSON.stringify(logics[1]));
                            logicData = logics[i];
                            component.set('v.selTarget',logics[i].Name);
                            break;
                        }
                    }
                    
                    //================create the subtargets===========================
                    for(var i=0;i<users.length; i++)
                    {
                        var extid = val + users[i].Id;
                        if(users[i].ManagerId == selUser)
                        {
                            subTargets = component.get('v.subTargets');
                            if(!targetMap.has( extid ))
                            {
                                helper.addSubTargetItem(component,logicData,users[i],null,PId);
                            }
                            else
                            {
                                var SubtargeItem = targetMap.get(extid);
                                helper.addSubCloneTargetItem(component,logicData,users[i],null,PId,SubtargeItem);
                            }
                        }
                        if(users[i].Id == val){
                            component.set('v.userName',users[i].Name);  
                        }
                    }
                    
                    component.set("v.targetListforClone", []);
                    if(subTargets.length != 0){
                        component.set("v.subTargets", subTargets);
                        component.set('v.spinner',false);
                    }
                    else{
                        component.set('v.spinner',false);
                    }
                    component.set('v.showUserTable',true);
                    component.set('v.ClonePopUp',false);
                    component.set('v.showSubTargets',true); 
                }
                
            }
            else
            {
                helper.showToast('info','Targer split up is not available for the selected month ','info');
            }
        }
     
        
    },
})