({
    doInit: function(component, event, helper) {
        // You may want to set LeadRecordID using a helper function
        component.set("v.LeadRecordID", component.get("v.recordId"));

        var action = component.get("c.getLeadDetails");
        action.setParams({ 'leadId': component.get("v.recordId") });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var AllResult = response.getReturnValue();
                if (!AllResult.hasFreezer) {
                    $A.get("e.force:showToast")
                    .setParams({
                        title: "Error",
                        message: "This Lead does not have any freezer assigned. Conversion is not allowed.",
                        type: "error"
                    })
                    .fire(); 
                      $A.get("e.force:closeQuickAction").fire();
                    //component.set("v.isModalOpen", false);
                    
                    return; // Stop further execution
                }
                var Result = AllResult.Lead;
                component.set("v.Status", AllResult.Status);
                component.set("v.CustomerType", AllResult.CustomerType);
                component.set("v.CustomerPref", AllResult.CustomerPref);
                component.set("v.GSTCustomertype", AllResult.GSTCustomertype);
                component.set("v.PriceGroup", AllResult.PriceGroup);
                component.set("v.shopCategory", AllResult.shopCategory);
                
                //component.set("v.Account.Status1__c", "Open");
                var today = new Date(); // Get today's date
                var formattedDate = $A.localizationService.formatDate(today, "YYYY-MM-DD");
             	//alert(Result.Lead_Preference__c);
             	console.log(JSON.stringify(Result));
                var AccoountData = {
                    OwnerId:Result.OwnerId,
                    Name: Result.Name,
                    Customer_Date__c:formattedDate,
                    Customer_Description__c: Result.Remarks__c,
                    Lead__c: Result.Id,
                    Customer_Code__c: '',
                    Customer_Type__c: Result.Lead_Type__c,
                    Customer_Preference__c:Result.Lead_Preference__c,
                    Contact_Number__c: Result.Contact_Number__c,
                    Contact_Person__c:Result.Contact_Person__c,
                    GST_Number__c: Result.GST_Number__c,
                    GST_Customer_Type__c:'',
                    GSTIN_Legal_Name__c:'',
                    PAN__c:'',
                    Category_1__c: Result.Shop_Category__c,
                    
                    Price_Group__c:Result.Price_Group__c,
                    Credit_limit__c:'',
                    Credit_Days__c:'',
                 
                    Email_ID__c: Result.Email__c,
                    Distributor__c: Result.Distributor__c!=null && Result.Distributor__c !='' && Result.Distributor__c != undefined ? Result.Distributor__c:'',
                    DistributorName:Result.Distributor__c!=null && Result.Distributor__c !='' && Result.Distributor__c != undefined ? Result.Distributor__r.Name:'',
                    Route__c: Result.Route__c!=null && Result.Route__c !='' && Result.Route__c != undefined ? Result.Route__c:'',
                    RouteName:Result.Route__c!=null && Result.Route__c !='' && Result.Route__c != undefined ? Result.Route__r.Name:'',
                    
                    State__c:Result.State__c,
                    District1__c:Result.District__c,
                    Area__c:Result.Area__c,
                    Region__c:Result.Region__c,
                    City__c:Result.City__c,
                    Pincode__c:Result.Pincode__c,
                    Address_Line_1__c:Result.Address_Line_1__c,
                    Address_Line_2__c:Result.Address_Line_2__c,
                    Address_Line_3__c:Result.Address_Line_3__c
                   
                };
                component.set("v.Account", AccoountData);
                component.set("v.isModalOpen", true);
            } else {
                console.log('Failed to fetch lead details');
            }
        });
        $A.enqueueAction(action);
    },
    Cancel: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
    Convert: function(component, event, helper) {
        var customerGroupVal = component.find('CustomerGroup') ? component.find('CustomerGroup').get('v.value') : '';
       
        var AccountVals = component.get("v.Account");
        if(AccountVals.Customer_Code__c == '')
        {
            helper.showToast("Please Enter Customer Code","error");
        }
        else if(AccountVals.Price_Group__c == '')
        {   
               helper.showToast("Please Select Price Group","error");
        }
        else if(AccountVals.Category_1__c == '' || AccountVals.Category_1__c == undefined)
        {   
            helper.showToast("Please Select Customer Category","error");
        }
        else if (AccountVals.GST_Number__c != '' && AccountVals.GST_Number__c != undefined && AccountVals.GST_Number__c.length != 15 )
        {
                 helper.showToast("Please Enter Valid GST Number","error");
        }
        
        else if (AccountVals.PAN__c != '' &&   AccountVals.PAN__c != undefined  && AccountVals.PAN__c.length !=10)
        {
                 helper.showToast("Please Enter Valid PAN Number","error");
        }
        else if(AccountVals.Customer_Preference__c == '')
        {
            helper.showToast("Please Select Customer Preference","error");
        }
        else
        {
                component.set("v.Saving", true);
             
              
                var action = component.get("c.ConvertLead");
                action.setParams({ 'AccountData': component.get("v.Account")
                              });
                action.setCallback(this, function(response) {
                    var state = response.getState();
                   
                    if (state === "SUCCESS") {
                    
                        var qId = response.getReturnValue();
                          
                        component.set("v.Saving", false);
                        if(qId == '')
                        {
                            helper.showToast("An account with the same contact number, customer name, and customer preference already exists ","error");
                        }else if(qId == 'Freezer not found'){
                             helper.showToast("This Lead does not have any freezer assigned. Conversion is not allowed.","error");
                        }
                        else
                        {
                            
                            $A.get("e.force:closeQuickAction").fire();
                            helper.showToast("Lead Converted Successfully","Success");
                            
                            var navEvt = $A.get("e.force:navigateToSObject");
                            navEvt.setParams({
                                "recordId": qId,
                                "slideDevName": "detail"
                            });
                            navEvt.fire();
                        }
                        
                    } else {
                        component.set("v.Saving", false);
                        console.log('Failed to fetch lead details');
                    }
                });
                $A.enqueueAction(action);
                
            }
    }
})