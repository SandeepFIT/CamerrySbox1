({
    doInit : function(component, event, helper) {
        component.set('v.Order', {'Visit_for__c':'',
                                  'Site__c':'',
                                  'Customer_Preference__c':'',
                                  'Account__c': null,
                                  'Grand_total__c':0,
                                  'lead__c': '',
                                  'Id':null });
        
        helper.doInitHelper(component,event,helper);
       // var recordId = component.get('v.recordId');

	
        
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
    
    OrderForChange: function(component, event, helper) {
        var  OrderForValue = component.get('v.orderType');
        var labelMap = {
            'Lead': { label: 'Lead', placeholder: 'Search Lead....' },
            'Dealer': { label: 'Dealer', placeholder: 'Search Dealer....' },
            'Distributor': { label: 'Distributor', placeholder: 'Search Distributor....' },
            'Retailer': { label: 'Retailer', placeholder: 'Search Retailer....' },
            'Modern Trade': { label: 'Modern Trade', placeholder: 'Modern Trade....' }
        };
        component.set('v.showOrderDropDown', false);
        var selectedValue = labelMap[OrderForValue];
        
        if (selectedValue) {
            component.set('v.OrderlabelFor', selectedValue.label);
            component.set('v.Orderplaceholder', selectedValue.placeholder);
            component.set('v.showOrderDropDown', true);
            component.set('v.textSearch', '');
            component.set('v.searchOrderFor',[]);  
            component.set("v.SiteName",'');
            component.set("v.CustomerPrefrecnce",'');
            component.set('v.QuantityTotal', 0); 
        }
        
    },
 
    handleSearchOrderfor: function(component, event, helper){
       
        helper.handleSearchUsers(component, event, helper);
    },
    
    updateOrderFor:function(component,event,helper){
        helper.updateOrderForhelper(component, event, helper);
    },
    
    /** Customer Prefreance changed **/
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
        $A.get('e.force:refreshView').fire();
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get('v.recordId'),
            "slideDevName": "detail"
        });
        navEvt.fire();
    },
    
    /**Product Search **/
    searchText2 : function(component, event, helper) {
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
          
            var products= component.get('v.ProdctValueForSeaching');
            var pr=JSON.parse(JSON.stringify(products));
            var searchText= component.get('v.searchText2');
            var matchprds=[];
            if(searchText !=''){
                for(var i=0;i<products.length; i++){ 
                    if(products[i].Name.toLowerCase().indexOf(searchText.toLowerCase())  != -1  ){
                        matchprds.push( products[i] );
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
                component.set('v.searchText2', '');
                return;
            }
           
            //component.set('v.spinner', true);
            /** for Ice Cream Products we need to add scheme and we need to get the price from Price book **/
            if(customerpref =='Ice Cream / Whipping Cream')
            {
                // Scheme only applicable for Distributor, dealer in future they may add
                if(OrderFor != 'Lead')
                {
                    if(SchemeList.length > 0)
                    {
                        //When Product Selected Showing the All related Schemes to that Product as a picklist 
                        for (var j = 0; j < SchemeList.length; j++) {
                            if (SchemeList[j].Product__c === pid) {
                                var customerTypes = SchemeList[j].Customer_Type__c.split(';');
                                //here we are checking for whome scheme is applicable
                                if (customerTypes.includes(OrderFor)) {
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
            
            // to set Image,tax from products list
            for(var i=0;i<prds.length; i++){ 
                if(prds[i].Id === pid ){
                    oitems[index].Product__c = prds[i].Id;
                    oitems[index].Available_Stock__c = 0;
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
       /* 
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
        component.set('v.GrandTotal', grandtotal);*/
        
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
        helper.getGrandTotal(component,event,helper);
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

    
    
})