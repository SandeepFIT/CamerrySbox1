({
    doInitHelper : function(component,event,helper) {
        
        if(!window.navigator.onLine){
            
        }else{
                component.set('v.spinner',true);
            var action=component.get("c.AllRecords");
            action.setParams({
                'recordId':component.get('v.recordId'),
            });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    
                    var Order = retValue.Order;
                    component.set('v.Products',retValue.AllProducts);
                    component.set('v.listId',retValue.listId);
                    component.set('v.Leads',retValue.lead);
                    component.set('v.Dealers',retValue.Dealer);
                    component.set('v.Distributors',retValue.Distributor);
                    component.set('v.ModrenTrade',retValue.ModrenTrade);
                    component.set('v.SchemeList',retValue.Schemes);
                    component.set('v.SiteList',retValue.Sites);
                    component.set('v.orderType',Order.Visit_for__c);
                    var textSearch = Order.lead__c == null || Order.lead__c == undefined ? Order.Account__r.Name : Order.lead__r.Name;
                    component.set('v.textSearch',textSearch);   
                    component.set('v.OrderlabelFor',Order.Visit_for__c);
                    component.set('v.CustomerPrefrecnce',Order.Customer_Preference__c);
                    component.set('v.SiteName',Order.Site__c);
                    component.set('v.showOrderDropDown',true);  
                    var priceGroup = Order.lead__c == null || Order.lead__c == undefined ? Order.Account__r.Price_Group__c : Order.lead__r.Price_Group__c;
                    component.set('v.PriceGroup',priceGroup);
                    helper.GetProductslist(component,event,helper);
                    helper.getPriceBook(component,event,helper);
                   
                    //to Order Line Item why we set the using for loop Scheme List we need to define for that we used
                    var ordLine = retValue.OrderItems;
                    var orderLineItems = [];
                    
                    var grandTotal = 0;
                    var totalQantity = 0;
                    for (var i = 0; i < ordLine.length; i++) {
                        var LineItem = {
                            'Id':ordLine[i].Id,
                            'Product__c': ordLine[i].Product__c,
                            'Tax__c': ordLine[i].Tax__c,
                            'Quantity__c': ordLine[i].Quantity__c,
                            'Unit_price__c': ordLine[i].Unit_price__c,
                            'Product_Name__c': ordLine[i].Product_Name__c, 
                            'Available_Stock__c': ordLine[i].Available_Stock__c, 
                            'Total_Amount__c': ordLine[i].Total_Amount__c,
                            'Scheme__c': ordLine[i].Scheme__c,
                            'SchemeList': [], 
                            'Discount__c': ordLine[i].Discount__c,
                            'Tax_Amount__c': ordLine[i].Tax_Amount__c,
                            'Discount_for_minimum_qant__c': ordLine[i].Discount_for_minimum_qant__c,
                            'Minmum_eligibe_Quantity__c': ordLine[i].Minmum_eligibe_Quantity__c,
                            'Product_Image_Url__c': ordLine[i].Product_Image_Url__c,
                        };
                        orderLineItems.push(LineItem);
                        grandTotal += parseFloat(ordLine[i].Total_Amount__c);
                        if (ordLine[i].Quantity__c) {
                            totalQantity += parseFloat(ordLine[i].Quantity__c);
                        }
                    }
                    component.set('v.ListProducts', orderLineItems);
                    grandTotal = parseFloat(grandTotal.toFixed(2)); 
                    component.set('v.GrandTotal', grandTotal); 
                    component.set('v.QuantityTotal', totalQantity); 
                    helper.SchemelistAddingExistingItems(component,event,helper);
                  
                    
                    
                }else {
                    console.error("Error fetching records: " + state);
                }
                component.set('v.spinner',false);
            });
            $A.enqueueAction(action); 
            
            
        }
        
    },
    

    SchemelistAddingExistingItems: function(component, event, helper) {
	
        var oitems= component.get('v.ListProducts');
        var SchemeList= component.get('v.SchemeList');
        var OrderFor = component.get('v.orderType');
        if(OrderFor != 'Lead')
        {
            if(SchemeList.length > 0 && oitems.length >0)
            {
                for(var i =0 ; i< oitems.length ;i++)
                {
                    //When Product Selected Showing the All related Schemes to that Product as a picklist 
                    for (var j = 0; j < SchemeList.length; j++) {
                        if (SchemeList[j].Product__c === oitems[i].Product__c) {
                            var customerTypes = SchemeList[j].Customer_Type__c.split(';');
                            //here we are checking for to whome scheme is applicable
                            if (customerTypes.includes(OrderFor)) {
                                // Initialize schemelist if it's not already initialized
                                if (!oitems[i].SchemeList) {
                                    oitems[i].SchemeList = [];
                                }
                                oitems[i].SchemeList.push({
                                    Id: SchemeList[j].Id,
                                    Name: SchemeList[j].Name,
                                    Discount_Percentage__c:SchemeList[j].Discount_Percentage__c,
                                    Minimum_Eligible_Quantity__c:parseFloat(SchemeList[j].Minimum_Eligible_Quantity__c)
                                });
                            }
                        }
                    }
                }
                component.set('v.ListProducts',oitems);
            }
            
        }
        
        
    },
    
    handleSearchUsers: function(component, event, helper){
        var OrderForValue = component.get('v.orderType');
        var dataSrch = [];
        var matchingLead = [];
        switch (OrderForValue){
            case 'Lead':
                dataSrch = component.get('v.Leads');
                break;
            case 'Dealer':
                dataSrch = component.get('v.Dealers');
                break;
            case 'Distributor':
                dataSrch =component.get('v.Distributors');
                break;
            case 'Modern Trade':
                dataSrch = component.get('v.ModrenTrade');
                break;
                
        }       
        
        var searchText = component.get('v.textSearch');
        if (searchText == '' || searchText == null) {
            component.set('v.StoreID', '');
            component.set('v.SiteName','');
            component.set('v.CustomerPrefrecnce','');
            component.set('v.searchOrderFor',matchingLead);
            component.set('v.QuantityTotal', 0); 
        }
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    
                    if(matchingLead.length <50){
                       
                        matchingLead.push({
                            Id: dataSrch[i].Id, 
                            Name: dataSrch[i].Name,
                            CustomerCode:OrderForValue == 'Lead'? dataSrch[i].Lead_Preference__c:dataSrch[i].Customer_Preference__c,
                            Price_Group__c:dataSrch[i].Price_Group__c==undefined ? '': dataSrch[i].Price_Group__c,
                            Icon: 'standard:default',
                            size:'small'
                        });
                    }else{
                        break;
                    }
                }
            }
            component.set('v.searchOrderFor',matchingLead);
        }
        
    },
    updateOrderForhelper: function(component, event, helper){
        component.set('v.searchOrderFor',[]);  
        component.set('v.PriceGroup',event.currentTarget.dataset.pricegroup);
        component.set('v.textSearch',event.currentTarget.dataset.name);
        component.set('v.StoreID',event.currentTarget.dataset.id);
                             
    },
    showToast : function(message,type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type":type,
            "message":  message
        });
        toastEvent.fire();
    },
    
    
    AddNewProduct: function(component, event, helper){
        var matchedProduct = component.get("v.ListProducts");
        matchedProduct.push({
            'sobjectType': 'Order_Item__c',
            'Id': null,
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
        
    },
    getPriceBook: function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            var action=component.get("c.getpriceBook");
            action.setParams({
                'siteName':component.get('v.SiteName'),
                'PriceGroup': component.get('v.PriceGroup'),
            });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var result = response.getReturnValue();
                    component.set('v.PriceBookItem',result);
                    //alert(JSON.stringify(result));
                }
                component.set('v.spinner', false);     
            });
            $A.enqueueAction(action); 
        }
        
    },
    
    GetProductslist: function(component, event, helper){
        
        var ret = component.get('v.Products');
        var customerpref = component.get('v.CustomerPrefrecnce');
        var matchedProduct = [];
        if(customerpref === "")
        {
            component.set("v.ProdctValueForSeaching",ret);  
        }
        else if(customerpref == 'Freezer')
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c == 'FRZR')
                {
                    matchedProduct.push(ret[i]);
                    
                }
            }
            //on starting if they changed the Product Category 
            component.set("v.ProdctValueForSeaching",matchedProduct);  
        }
        else 
        {
            for(var i=0;i<ret.length ; i++){
                if(ret[i].Product_Category_Name__c != 'FRZR')
                {
                    matchedProduct.push(ret[i]);
                }
            }
            //on starting if they changed the Product Category 
            component.set("v.ProdctValueForSeaching",matchedProduct); 
        }
        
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
        
    },
    saveOrder : function(component,event,helper) {  
        
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            var ordLine = component.get('v.ListProducts');
           
            var orderLineItems = [];
            for(var i=0;i<ordLine.length ;i++){
                var oit = {};
                oit.Id = ordLine[i].Id;
                oit.Product__c = ordLine[i].Product__c;
                oit.Tax__c = ordLine[i].Tax__c;
                oit.Scheme__c = ordLine[i].Quantity__c < ordLine[i].Minmum_eligibe_Quantity__c ? '' :ordLine[i].Scheme__c;
                oit.Quantity__c= ordLine[i].Quantity__c;
                oit.Unit_price__c = ordLine[i].Unit_price__c;
                oit.Product_Name__c = ordLine[i].Product_Name__c;
                oit.Available_Stock__c = ordLine[i].Available_Stock__c;
                oit.Total_Amount__c = ordLine[i].Total_Amount__c;
                oit.Discount__c = ordLine[i].Discount__c;
                oit.Tax_Amount__c = ordLine[i].Tax_Amount__c;
                oit.Discount_for_minimum_qant__c = ordLine[i].Discount_for_minimum_qant__c;
                oit.Minmum_eligibe_Quantity__c = ordLine[i].Minmum_eligibe_Quantity__c;
                oit.Product_Image_Url__c=ordLine[i].Product_Image_Url__c;
                orderLineItems.push(oit);
            }
            component.set('v.spinner', true);
             //alert(orderLineItems.length);
            //alert(component.get('v.DeleteOrderItems'));
            var action=component.get("c.upsertOrderItem");
            action.setParams({'orderItemList':orderLineItems,
                              'storeId':component.get('v.StoreID'),
                              'Site':component.get('v.SiteName'),
                              'OrderFor':component.get('v.orderType'),
                              'CustomerPref':component.get('v.CustomerPrefrecnce'),
                              'DeleteOrderItems':component.get('v.DeleteOrderItems'),
                              'OrderId':component.get('v.recordId')
                             });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var ret=response.getReturnValue();
                    component.set('v.GrandTotal',0.00);
                    component.set("v.SiteName",'');
                    component.set("v.CustomerPrefrecnce",'');
                    component.set('v.textSearch', '');
                    component.set('v.orderType', '');
                    component.set('v.StoreID', '');
                    helper.showToast("Order Created successfully","success");
                     $A.get('e.force:refreshView').fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": component.get('v.recordId'),
                        "slideDevName": "detail"
                    });
                    navEvt.fire();
                    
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
            
        }
          
      },
    
    validateSave : function(component,event,helper)
    {  
        var isTrue = 'Save';
        var CustomerPrefrecnce = component.get("v.CustomerPrefrecnce");
        var ordLine = component.get('v.ListProducts');
        
        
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
                else if (CustomerPrefrecnce == 'Freezer' && (ordLine[i].Unit_price__c == '' || ordLine[i].Unit_price__c == undefined || ordLine[i].Unit_price__c == null ||  ordLine[i].Unit_price__c == 0))
                {
                    isTrue = 'Rate';
                    break;
                }
            
            
        }
        
        return isTrue;
    }
    
})