({
    getPeriodList : function(component, event, helper) {
        component.set('v.spinner',true);
        var action = component.get("c.getPeriods");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                component.set("v.periods", resultData);
                component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action);
    },

    getUsersList : function(component, event, helper) {
        component.set('v.spinner',true);
        var action = component.get("c.getUsers");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                component.set("v.selPeriod", resultData.period);
                component.set("v.AdminLogin", resultData.adminLogin);
                component.set("v.users", resultData.userList);
                component.set('v.spinner',false);
                component.set('v.CurrentUserProfileName',resultData.UserProfileName);
                var users = resultData.userList;
                for(var i=0;i<users.length; i++){
                    console.log('users[i].Id:' + users[i].Id);
                    if(users[i].Id == component.get('v.curUserId')){
                        component.set('v.userName',users[i].Name);
                        break; 
                    }
                }
                //In the Do init we are showing the target values
                helper.getTargets(component, event, helper,component.get('v.curUserId'));
            }
        });
        $A.enqueueAction(action);
    },
    getLogicsList : function(component, event, helper) {
        component.set('v.spinner',true);
        var action = component.get("c.getLogics");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                component.set("v.logics", resultData);
                component.set('v.spinner',false);
                
                
            }
        });
        $A.enqueueAction(action);
    },
    getAccounts : function(component, event, helper) {
        component.set('v.spinner',true);
		 var action = component.get("c.getAccounts");
       // action.setParams({'uid':component.get('v.selMgr')});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                component.set("v.accounts", resultData);
                component.set('v.spinner',false);
               
            }
        });
        $A.enqueueAction(action);
	},
    getTargets : function(component, event, helper,userId) {
        component.set('v.spinner',true);
        var logics = component.get("v.logics");
        var action = component.get("c.getTargetActuals");
        action.setParams({'period':component.get('v.selPeriod')});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) 
            {
                var resultData = response.getReturnValue();
                component.set("v.targetList", resultData);
                var curTargets = [];
                //showing admin user Targets by default
                for(var i=0;i<resultData.length;i++){
                    if(component.get('v.selMgr') == resultData[i].Executive_Id__c){
                        curTargets.push(resultData[i]);
                    }
                }
                component.set('v.curTargets',curTargets);
                
                /* console.log('resultData:'+JSON.stringify(resultData));
                let targetMap = new Map();
                for(var i=0;i<resultData.length;i++){
                    console.log('resultData[i].Target_Logic__c:'+resultData[i].Target_Logic__c);
                    targetMap.set(resultData[i].Target_Logic__c,resultData[i]);
                     
                }
                 //console.log('targetMap=== ' + [...targetMap.entries()]);
                for(var i=0;i<logics.length;i++){
                   // console.log(!targetMap.includes( logics[i].Id ));
                   if(!targetMap.has( logics[i].Id )){
                          console.log(logics[i]);
                        helper.addTargetItem(component,logics[i],userId);
                       // logicMap.push({ key: resultData[i].value.Target_Logic__c, value: resultData[i] });
                      //  console.log('targetMap=== ' + JSON.stringify(targetMap));
                    }
                    
                }*/
                component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action);
    },
    addTargetItem :function(component,logic,userId) {
        var targetList = component.get("v.targetList");
        targetList.push({
            'sobjectType': 'Target_Item__c',
            'Target_Logic__r':{
                'Id':logic.Id,
                'Name':logic.Name,
            },
            'Target_Logic__c':logic.Id,
            'Target_Value__c':'',
            'Actual_Value__c':'',
            'Achieved_Percentage__c':0.0,
            'Target__r.Executive__c':userId
        });
        component.set("v.targetList", targetList);
        console.log('targetList-127:===='+targetList);
    },
    addSubTargetItem :function(component,logicData,user,account,Id,NewVal) {
        var subTargets = component.get("v.subTargets");
        
        //For Executive Target
        if(NewVal == 'Executive'){
            subTargets.push({
                'sobjectType': 'Target_Item__c',
                'Target_Logic__r':{
                    'Id':logicData.Id,
                    'Name':logicData.Name,
                },
                'Target_Logic__c':logicData.Id,
                'Target_Value__c':'',
                'Actual_Value__c':'',
                'Achieved_Percentage__c':0.0,
                'Target__r':{
                    'Executive__c':user.Id, 
                },
                'Executive_Id__c':user.Id,
                'UserName':user.Name,
                'Parent__c':Id,
                'Period__c':component.get('v.selPeriod')
            });
        }
        //For Distributor Target
        if(NewVal == 'Customer'){
        
            subTargets.push({
                'sobjectType': 'Target_Item__c',
                'Target_Logic__r':{
                    'Id':logicData.Id,
                    'Name':logicData.Name,
                },
                'Target_Logic__c':logicData.Id,
                'Target_Value__c':'',
                'Actual_Value__c':'',
                'Achieved_Percentage__c':0.0,
                'Executive_Id__c':user.Id,
                'Account_Id__c':account.Id,
                'AccountName':account.Name,
                'CustomerPref':	account.Customer_Preference__c,
                'Parent__c':Id
            });
       
        }
        component.set("v.subTargets", subTargets);
    },
    addSubCloneTargetItem :function(component,logicData,user,account,Id,SubtargeItem) {
        
        var subTargets = component.get("v.subTargets");
        
        if(user != null){
            subTargets.push({
                'sobjectType': 'Target_Item__c',
                'Target_Logic__r':{
                    'Id':logicData.Id,
                    'Name':logicData.Name,
                },
                'Target_Logic__c':logicData.Id,
                'Target_Value__c':SubtargeItem,
                'Actual_Value__c':'',
                'Achieved_Percentage__c':0.0,
                'Target__r':{
                    'Executive__c':user.Id, 
                },
                'Executive_Id__c':user.Id,
                'UserName':user.Name,
                'Parent__c':Id,
                'Period__c':component.get('v.selPeriod')
                
            });
        }
        /* if(account != null){
             subTargets.push({
            'sobjectType': 'Target_Item__c',
            'Target_Logic__r':{
                'Id':logicData.Id,
                'Name':logicData.Name,
            },
            'Target_Logic__c':logic.Id,
            'Target_Value__c':'',
            'Actual_Value__c':'',
            'Achieved_Percentage__c':0.0,
            'Account_Id__c':account.Id,
            'AccountName':account.Name,
            'Parent__c':Id
        });
        }*/
           
           component.set("v.subTargets", subTargets);
           // console.log('subTargets:146======='+JSON.stringify(subTargets))
       },

    showToast:function(title,message,type){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : title,
            message:message,
            type: type,
        });
        toastEvent.fire();
    },
   
})