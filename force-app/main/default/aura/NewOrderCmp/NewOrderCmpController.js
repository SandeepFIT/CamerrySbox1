({
    doInit : function(component, event, helper) {
        component.set('v.Order', {'Visit_for__c':'', 'Account__c': '', 'lead__c': '','Id':null });
        helper.doInitHelper(component,event,helper);
        //var recordId = component.get('v.recordId');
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
        
        var recordId = component.get('v.recordId');   
        if(recordId != undefined && recordId != null){
        
            helper.GetExistingRecords(component,event,helper);
        }
        
        
    },
    OrderForChange: function(component, event, helper) {
        var  OrderForValue = component.get('v.orderType');
        console.log(JSON.stringify(OrderForValue));
        var labelMap = {
            'Lead': { label: 'Lead', placeholder: 'Search Lead....' },
            'Dealer': { label: 'Dealer', placeholder: 'Search Dealer....' },
            'Distributor': { label: 'Distributor', placeholder: 'Search Distributor....' },
            'Retailer': { label: 'Retailer', placeholder: 'Search Retailer....' },
            'Modern Trade': { label: 'Modern Trade', placeholder: 'Modern Trade....' }
        };
        component.set('v.showOrderDropDown', false);
        var selectedValue = labelMap[OrderForValue];
        console.log(JSON.stringify(selectedValue));
        if (selectedValue) {
            component.set('v.OrderlabelFor', selectedValue.label);
            component.set('v.Orderplaceholder', selectedValue.placeholder);
            component.set('v.showOrderDropDown', true);
            component.set('v.textSearch', '');
            component.set('v.searchOrderFor',[]);  
            component.set("v.SiteName",'');
            component.set("v.CustomerPrefrecnce",'');
            component.set('v.QuantityTotal', 0); 
            component.set('v.StoreID', '');
            component.set('v.ShippingAddressList', []);
            component.set('v.BillingAddressList', []);
            component.set('v.ShippingAddress', '');
            component.set('v.BillingAddress', '');
            component.set('v.CustomerState','');
            component.set('v.PriceGroup','');
        }
        
    },
    handleSearchOrderfor: function(component, event, helper){
       
        helper.handleSearchUsers(component, event, helper);
    },
    updateOrderFor:function(component,event,helper){
        component.set('v.searchOrderFor',[]);  
        component.set('v.PriceGroup',event.currentTarget.dataset.pricegroup);
        component.set('v.textSearch',event.currentTarget.dataset.name);
        component.set('v.StoreID',event.currentTarget.dataset.id);
        component.set('v.CustomerState',event.currentTarget.dataset.state);
        component.set('v.Creditlimt',event.currentTarget.dataset.creditlimit);
        
        var CustomerPrerenceFromAccountOrLead = event.currentTarget.dataset.customerpref;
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
        var OrderFor = component.get('v.orderType');
        if(OrderFor =='Distributor' || OrderFor=='Modern Trade')
        {
            helper.getAddressMaster(component,event,helper);
        }
    },
    /**when Customer Pref Change **/
    GetProducts:function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            helper.GetProductslist(component,event,helper);
            var customerpref = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');
            if(customerpref != '' && siteval != '')
            {
                component.set('v.ListProducts',[]);
                component.set('v.matchproducts',[]);
                component.set('v.GrandTotal', 0);
                helper.AddNewProduct(component, event, helper);
                var OrderFor = component.get('v.orderType');
                if(OrderFor =='Distributor' || OrderFor=='Modern Trade')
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
            helper.getPriceBook(component,event,helper);
            var customerpref = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');
            if(customerpref != '' && siteval != '')
            {
                component.set('v.ListProducts',[]);
                component.set('v.matchproducts',[]);
                component.set('v.GrandTotal', 0);
                helper.AddNewProduct(component, event, helper);
                var OrderFor = component.get('v.orderType');
                if(OrderFor =='Distributor' || OrderFor=='Modern Trade')
                {
                    helper.getAvailableStock(component, event, helper);
                }
            }
        }
    },
    closePopup: function (component, event, helper) {
      
        component.set('v.imageUrl','');
        component.set("v.ImagePopup",false);
        
    },
    showImage: function (component, event, helper) {
        var ImageUrl = event.currentTarget.dataset.record;
   
        component.set('v.imageUrl',ImageUrl);
        component.set("v.ImagePopup",true);
       
    },
    closeval: function (component, event, helper) {
        
        var navEvent = $A.get("e.force:navigateToList");
        navEvent.setParams({
            "listViewId": component.get('v.listId'),
            "listViewName": null,
            "scope": "Order__c"
        });
        navEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
    gotoRecord : function (component, event, helper) {
        $A.get('e.force:refreshView').fire();
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId":component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
        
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
            var prds= component.get('v.matchproducts');
            var pid =event.currentTarget.dataset.id;
            var oitems= component.get('v.ListProducts');
            var SchemeList= component.get('v.SchemeList');
            var PriceBookItems =  component.get('v.PriceBookItem');
            var customerpref = component.get('v.CustomerPrefrecnce');
            var OrderFor = component.get('v.orderType');
            var CustomerState = component.get('v.CustomerState');
            
            
            //======================================stock from Api===========================================
            
           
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
           
            //component.set('v.spinner', true);
            /** for Ice Cream Products we need to add scheme and we need to get the price from Price book **/
            if(customerpref =='Ice Cream' || customerpref == 'Whipping')
            {
                // Scheme only applicable for Distributor, dealer in future they may add
                if(OrderFor != 'Lead')
                {
                    if(SchemeList.length > 0)
                    {
                         var SchemeExisted = false;
                        //When Product Selected Showing the All related Schemes to that Product as a picklist 
                        for (var j = 0; j < SchemeList.length; j++) {
                             var StateVals = SchemeList[j].State_1__c.split(';'); 
                            
                            if (SchemeList[j].Product__c === pid && StateVals.includes(CustomerState)) {
                                var customerTypes = SchemeList[j].Customer_Type__c.split(';');
                                //here we are checking for whome scheme is applicable
                                if (customerTypes.includes(OrderFor) ) {
                                     SchemeExisted = true;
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
                        if(SchemeExisted== true)
                        {
                            //helper.showToast("Scheme exists for the selected product. Please choose the scheme type","Success");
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
            console.log('itemCodeToQuantityMap'+itemCodeToQuantityMap);
            // to set Image,tax from products list
            for(var i=0;i<prds.length; i++){ 
                if(prds[i].Id === pid ){
                    oitems[index].Product__c = prds[i].Id;
                     oitems[index].Product_Code__c = prds[i].Product_Code__c;
                   // oitems[index].Available_Stock__c = 0;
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
     /**Add New OrderLine Item **/
    addRow:function(component, event, helper) {
        helper.AddNewProduct(component,event,helper);
    },
    removeRowOrder: function(component, event, helper) {
        
        var oitems = component.get("v.ListProducts");
        var selectedItem = event.currentTarget;
        var index = selectedItem.dataset.record;
        
         
        if(oitems[index].Id != null){
            var deleteExpLine = component.get("v.DeleteOrderItems");
            deleteExpLine.push(oitems[index].Id);
            component.set("v.DeleteOrderItems", deleteExpLine); 
        }
        oitems.splice(index, 1);
        component.set("v.ListProducts", oitems);
        
        var grandTotal = 0;
        var totalQantity = 0;
        var oit = component.get('v.ListProducts');
        for (var i = 0; i < oit.length; i++) {
            grandTotal += parseFloat(oit[i].Total_Amount__c);
            if (oit[i].Quantity__c) {
                totalQantity += parseFloat(oit[i].Quantity__c);
            }
            
            
        }
        grandTotal = parseFloat(grandTotal.toFixed(2)); 
        component.set('v.GrandTotal', grandTotal); 
        component.set('v.QuantityTotal', totalQantity); 
        
        
        
        if(oitems.length < 1){
            component.set('v.GrandTotal', 0);
            helper.AddNewProduct(component, event,helper);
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
    QuantityChangeOrd: function(component, event, helper) {
        var index = event.currentTarget.dataset.record;
        var oitems = component.get('v.ListProducts');
        
        var value =  oitems[index].Quantity__c;
        // Validate if the value is an integer
        if (!Number.isInteger(Number(value))) {
            oitems[index].Quantity__c= Math.floor(value);
        }
        oitems[index].Check_Stock=true;
           component.set('v.ListProducts',oitems);
        helper.getGrandTotal(component,event,helper);
    },
    // Saving Order
    save: function(component,event,helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            
            var OrderType = component.get("v.orderType");
            
            var returnval=helper.validateSave(component, event);
            var field1Cmps = component.find('field1');
  
            
            if (returnval=='Save') {
                helper.saveOrder(component,event,helper);
            }
            else if(returnval=='OrderFor')
            {
                helper.showToast("Please select Order For","error"); 
            }
            else if(returnval==OrderType)
            {
                helper.showToast("Please select "+OrderType,"error");
            }
            else if(returnval=='CustomerPrefrecnce')
            {
                helper.showToast("Please select CustomerPrefrecnce","error");
            }
            else if(returnval=='SiteName')
            {
                helper.showToast("Please select Site","error");
            }
             
            else if(returnval=='OrderItem')
            {
                 helper.showToast( "Please fill the mandatory fields","error");
                field1Cmps.forEach(function(inputCmp) {
                    inputCmp.showHelpMessageIfInvalid();
                });
                
                
               
                
            }
           
           
       
        }
    }, 
    CheckStock: function (component, event, helper){
        var index = event.currentTarget.dataset.record;
        var oitems = component.get('v.ListProducts');
        oitems[index].Check_Stock=true;
        var itemCodeToQuantityMap= component.get('v.cateMap'); 
        console.log('itemCodeToQuantityMapinline '+JSON.stringify(itemCodeToQuantityMap));
       // alert(oitems[index].Product_TCS_Code__c);
        var ItemCodemap =  itemCodeToQuantityMap[0];
        //alert(ItemCodemap);
        //alert( itemCodeToQuantityMap[0][oitems[index].Product_TCS_Code__c]);
         const value =  itemCodeToQuantityMap[0][oitems[index].Product_TCS_Code__c];
        
        //const value =  itemCodeToQuantityMap !='' && itemCodeToQuantityMap !=null && itemCodeToQuantityMap !=undefined ? 
            //itemCodeToQuantityMap[0][oitems[index].Product_TCS_Code__c] : 0 ;
        console.log('val '+value);
        oitems[index].Available_Stock__c=value!='' && value != undefined && value!='' != null ? value :0 ;
        component.set('v.ListProducts',oitems);
        
    },
    
})