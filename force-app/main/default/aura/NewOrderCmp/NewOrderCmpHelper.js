({
    doInitHelper : function(component,event,helper) {
        
        if(!window.navigator.onLine){
             helper.showToast('You are offline!','info');
        }else{
            
            var action=component.get("c.AllRecords");
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    component.set('v.Products',retValue.AllProducts);
                    component.set('v.customerPrefList',retValue.customerPref);
                    component.set('v.customerPrefListModified',retValue.customerPref);
                    component.set('v.listId',retValue.listId);
                    component.set('v.Leads',retValue.lead);
                    component.set('v.Dealers',retValue.Dealer);
                    component.set('v.Distributors',retValue.Distributor);
                    component.set('v.ModrenTrade',retValue.ModrenTrade);
                    component.set('v.SchemeList',retValue.Schemes);
                    component.set('v.SiteList',retValue.Sites);
                   // helper.AddNewProduct(component, event, helper);
                }else {
                    console.error("Error fetching records: " + state);
                }
                
            });
            $A.enqueueAction(action);   
        }
        
    },
    GetExistingRecords : function(component,event,helper) {
        
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }else{
            component.set('v.spinner',true);
            var action=component.get("c.AllExtingRecords");
            action.setParams({
                'recordId':component.get('v.recordId'),
            });
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    var Order = retValue.Order;
                    component.set('v.orderType',Order.Visit_for__c);
                    var isLeadNull = Order.lead__c == null || Order.lead__c == undefined;
                    component.set('v.textSearch',isLeadNull ? Order.Account__r.Name : Order.lead__r.Name ); 
                    component.set('v.CustomerState',isLeadNull ? Order.Account__r.State__c : Order.lead__r.State__c);
                    component.set('v.PriceGroup',isLeadNull ?  Order.Account__r.Price_Group__c : Order.lead__r.Price_Group__c);
					component.set('v.StoreID',isLeadNull ?  Order.Account__c : Order.lead__c);
                    component.set('v.OrderlabelFor',Order.Visit_for__c);
                    component.set('v.CustomerPrefrecnce',Order.Customer_Preference__c);
                    component.set('v.SiteName',Order.Site__c);
                    component.set('v.showOrderDropDown',true);  
                   
                
                    helper.GetProductslist(component,event,helper);
                    helper.getPriceBook(component,event,helper);
                    helper.getAddressMaster(component,event,helper);
                    if(Order.Visit_for__c != 'Lead' && Order.Visit_for__c != 'Dealer')
                    {
                        
                        var Creditlimit = Order.Account__r.Credit_limit__c != null && Order.Account__r.Credit_limit__c !=undefined ? 
                            Order.Account__r.Credit_limit__c : 0;
                        component.set('v.Creditlimt',Creditlimit);
                        helper.getAvailableStock(component, event, helper);
                    }
                    component.set('v.ShippingAddress', Order.Shipping_Address__c);
                    component.set('v.BillingAddress',Order.Billing_Address__c);
                    //helper.customerPrefListModified(component, event, helper,Order.Customer_Preference__c);
                    //to Order Line Item why we set the using for loop Scheme List we need to define for that we used
                    var ordLine = retValue.OrderItems;
                    var grandTotal = 0;
                    var totalQantity = 0;
                    for (var i = 0; i < ordLine.length; i++)
                    {
                        grandTotal += parseFloat(ordLine[i].Total_Amount__c);
                        if (ordLine[i].Quantity__c) {
                            totalQantity += parseFloat(ordLine[i].Quantity__c);
                        }
                     ordLine[i].Check_Stock=false;
                    }
                    component.set('v.ListProducts', ordLine);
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
        var CustomerState = component.get('v.CustomerState');
        if(OrderFor != 'Lead')
        {
            if(SchemeList.length > 0 && oitems.length >0)
            {
                for(var i =0 ; i< oitems.length ;i++)
                {
                    //When Product Selected Showing the All related Schemes to that Product as a picklist 
                    for (var j = 0; j < SchemeList.length; j++) {
                        var StateVals = SchemeList[j].State_1__c.split(';'); 
                        
                        if ((SchemeList[j].Product__c === oitems[i].Product__c )&& StateVals.includes(CustomerState)) {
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
            component.set('v.ShippingAddressList', []);
            component.set('v.BillingAddressList', []);
            component.set('v.ShippingAddress', '');
            component.set('v.BillingAddress', '');
        }
        else{
            for (var i = 0; i < dataSrch.length; i++) {
                if (dataSrch[i].Name.toLowerCase().indexOf(searchText.toLowerCase()) != -1) {
                    
                    if(matchingLead.length <30){
                       
                        matchingLead.push({
                            Id: dataSrch[i].Id, 
                            Name: dataSrch[i].Name,
                            CustomerCode:OrderForValue == 'Lead'? dataSrch[i].Lead_Preference__c:dataSrch[i].Customer_Preference__c,
                            Price_Group__c:dataSrch[i].Price_Group__c==undefined ? '': dataSrch[i].Price_Group__c,
                            State__c:OrderForValue == 'Lead'? dataSrch[i].State__c:dataSrch[i].State__c,
                            city: dataSrch[i].City__c != null && dataSrch[i].City__c != undefined  ? dataSrch[i].City__c:'',
                            Creditlimit :  dataSrch[i].Credit_limit__c != null && dataSrch[i].Credit_limit__c != undefined  ? dataSrch[i].Credit_limit__c:0,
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
    getAddressMaster: function(component, event, helper){
        if(!window.navigator.onLine){
            helper.showToast('You are offline!','info');
        }
        else
        {
            component.set('v.spinner', true);     
            var action=component.get("c.getaddress");
            action.setParams({
                'AccountId': component.get('v.StoreID'),
                
            });
            action.setCallback(this,function(response){ 
                
                if(response.getState() == "SUCCESS"){ 
                    var result = response.getReturnValue();
                    var Orderfor = component.get('v.orderType');
                    console.log(Orderfor);
                   
                    if(Orderfor=='Distributor')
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
                        
                        var ShippingAddress=[];
                        var BillingAddress=[]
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
                    component.set('v.PriceBookItem',result.priceBookItems);
               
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
            
            //Used to get the Inventory Location
            var CustomerPreference = component.get('v.CustomerPrefrecnce');
            var siteval = component.get('v.SiteName');
            if(CustomerPreference != '' && siteval != '')
            {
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
                    }
                    component.set('v.spinner', false);     
                });
                $A.enqueueAction(action); 
            }
        }
        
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
    GetProductslist: function(component, event, helper){
        
        var ret = component.get('v.Products');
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
                oit.Id= ordLine[i].Id;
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
            var action=component.get("c.upsertOrderItem");
            action.setParams({'orderItemList':orderLineItems,
                              'storeId':component.get('v.StoreID'),
                              'Site':component.get('v.SiteName'),
                              'OrderFor':component.get('v.orderType'),
                              'CustomerPref':component.get('v.CustomerPrefrecnce'),
                              'ShippingAddress':component.get('v.ShippingAddress'),
                              'BillingAddress':component.get('v.BillingAddress'),
                              'InventoryLocation':component.get('v.InventoryLocationCode'),
                              'recordId':component.get('v.recordId'),
                              'DeleteOrderItems':component.get('v.DeleteOrderItems'),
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
                    component.get('v.recordId');  
                    var recordId = component.get('v.recordId');   
                    if(recordId != undefined && recordId != null){
                        
                        helper.showToast("Order Updated successfully","success");
                    }
                    else
                    {
                        helper.showToast("Order Created successfully","success");
                    }
                    
                     $A.get('e.force:refreshView').fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": ret,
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
    validateSave : function(component,event,helper){  
        var isTrue = 'Save';
        var CustomerPrefrecnce = component.get("v.CustomerPrefrecnce");
        var ordLine = component.get('v.ListProducts');
        var OrderType = component.get("v.orderType");
        
        if( OrderType == '')
        {
            isTrue = 'OrderFor';
        }
        else if ( OrderType != '' && component.get("v.StoreID") == '')
        {
            isTrue = OrderType;
        }
            else if(component.get("v.CustomerPrefrecnce") == '')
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
                            if(ordLine[i].Product__c == null || ordLine[i].Product__c =='' || ordLine[i].Product__c == undefined || ordLine[i].Quantity__c == null ||
                               ordLine[i].Quantity__c =='' || ordLine[i].Quantity__c == undefined || ordLine[i].Quantity__c == 0)
                            {
                                isTrue = 'OrderItem'
                                break;
                            }
                            
                        }
                    }
        return isTrue;
    },
    getAvailableStock: function(component,event,helper, reqType){
         component.set('v.spinner',true);
        var customerpref = component.get('v.CustomerPrefrecnce');
        var siteval = component.get('v.SiteName');
        var cateMap = component.get('v.cateMap'); 
        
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
                component.set('v.AvailableStockmap',true); 
                 component.set('v.spinner',false);
                console.log('itemCodeToQuantityMap '+JSON.stringify(itemCodeToQuantityMap));
            }
            else{
                 component.set('v.spinner',false);
            }
        });
        $A.enqueueAction(action);
    }
    
    
})