({
    doInit : function(component,event,helper){
        helper.getAllData(component,event,helper);
    },
    ChangePeriodHndler: function(component, event, helper) {
        component.set('v.spinner',true);
        component.set('v.subcatvalue',true); 
        helper.GetTargets(component,event,helper);
    },
    onSelectUser: function(component, event, helper) {
              component.set('v.subcatvalue',true); 
        component.set('v.curTargets', []);
        component.set('v.spinner',true);
        // Fetch target list and initialize current targets array
        var targetList = component.get('v.DistributorTargetList');
        var curTargets = [];
        var selectedUser = component.get('v.selUser');
        var customerPreference = component.get('v.CustomerPrefrecnce');
        
        for (var i = 0; i < targetList.length; i++) {
            var target = targetList[i];
            
            if (customerPreference != '' && selectedUser !='') {
                // Both customerPreference and selectedUser are not null
                if (customerPreference === target.Custmer_Preference && selectedUser === target.OwnerId) {
                    curTargets.push(target);
                }
            } else if (customerPreference !='' && selectedUser == '') {
                // Only customerPreference is not null
                if (customerPreference === target.Custmer_Preference) {
                    curTargets.push(target);
                }
            } else if (selectedUser != '' && customerPreference == '') {
                // Only selectedUser is not null
                if (selectedUser === target.OwnerId) {
                    curTargets.push(target);
                }
            } else {
                // Both customerPreference and selectedUser are null
                curTargets.push(target);
            }
        }
        
        // Update current targets
        component.set('v.curTargets', curTargets);
        component.set('v.SearchDistributorTargetList', curTargets);
        component.set('v.textSearch', '');
        component.set('v.spinner',false);
    },
    handleSearchDistributor: function(component, event, helper) {
              component.set('v.subcatvalue',true); 
         component.set('v.spinner',true);
        var dataSrch = component.get('v.SearchDistributorTargetList');
        var matchingDistributor = [];
        var searchText = component.get('v.textSearch');
        if (searchText === '' || searchText == null) {
            component.set('v.curTargets', dataSrch);
        } else {
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Account_Name.toLowerCase().indexOf(searchText.toLowerCase()) !== -1) {
                    if (matchingDistributor.length < 30) {
                        matchingDistributor.push(dataSrch[i]);
                    } else {
                        break;
                    }
                }
            }
            component.set('v.curTargets', matchingDistributor);
        }
         component.set('v.spinner',false);
    },
    subcatListing: function(component, event, helper) {
         component.set('v.spinner',true);
        if(component.get('v.subcatvalue'))
        {
            component.set('v.subcatvalue',false);
        }
        else
        {
            component.set('v.subcatvalue',true); 
        }
         component.set('v.spinner',false);
        
    },
    HandleTragetChange: function(component, event,helper){
        var currentTarget = component.get('v.curTargets');
        var index = event.currentTarget.dataset.record;
        var AccountId = event.currentTarget.dataset.account;
        var SearchDistributorTarget =component.get('v.SearchDistributorTargetList');
        var AllDistributorTarget =  component.get('v.DistributorTargetList');
        
        for(var i=0 ; i<AllDistributorTarget.length ; i++)
        {
            if(AllDistributorTarget[i].Account == AccountId)
            {
                AllDistributorTarget[i].Target_Value= currentTarget[index].Target_Value;
                break;
            }
        }
        
        for(var i=0 ; i<SearchDistributorTarget.length ; i++)
        {
            if(SearchDistributorTarget[i].Account == AccountId)
            {
                SearchDistributorTarget[i].Target_Value= currentTarget[index].Target_Value;
                break;
            }
        }
        
        component.set('v.DistributorTargetList',AllDistributorTarget);
        component.set('v.SearchDistributorTargetList',SearchDistributorTarget);
        
        
    },
    TargetSave: function (component, event, helper) {
        var periodID = component.get("v.selPeriod");  
    
        component.set('v.spinner',true);
        var targetList = component.get("v.DistributorTargetList");  
        var TargetItems = [];
        for(var i=0;i<targetList.length ;i++){
           
            if(targetList[i].Target_Value >0)
            {
                var oit = {};
                oit.Id = targetList[i].Id;
                oit.Account__c = targetList[i].Account;
                oit.Target_Value__c = targetList[i].Target_Value;
                oit.OwnerId = targetList[i].OwnerId;
                oit.Target_Logic__c=targetList[i].Target_Logic;
                oit.Period_Id__c = periodID;
                //here we are adding the SOQL Query Directly with out trigger for this Distributor target
               // oit.SOQL_Query__c = 'SELECT Store__c stid,SUM(Grand_Total__c) FROM Invoice__c WHERE CreatedDate>=:dt1 and CreatedDate<=:dt2 GROUP BY Store__c';
                TargetItems.push(oit);
            }
        }
        
        
        console.log(JSON.stringify(TargetItems));
        
        var action=component.get("c.SaveTarget");
        action.setParams({'TargetItems':TargetItems
                         });
        action.setCallback(this,function(response){ 
              
            if(response.getState() == "SUCCESS"){ 
              
                helper.GetTargets(component, event, helper);
                helper.showToast("Targets Updated successfully","success"); 
            }
            else if (response.getState() == "ERROR") {
                helper.showToast("Somethig went wrong !!","info"); 
            }
            component.set('v.spinner', false);    
            
        });
        $A.enqueueAction(action); 
    },
    
})