({
	doInit : function(component, event, helper) {
        helper.disablePullRefresh(component, event, helper);
        var param = component.get("v.selectedType");
        if(param=='Stock'){    
            
            helper.getCategory(component, event, helper);
            
        }
        
        else if( param=='OutstandingData'){
            component.set('v.spinner',true);
            helper.getOutstanding(component, event, helper);    
        }    
    },
    buttonClicked : function(component, event, helper) {
      var site =component.get('v.site'); 
        component.set('v.srchProCode',''); 
        var cateMap = component.get('v.cateMap'); 
        var selectedOption = event.currentTarget.dataset.option;
        component.set("v.MainCat", selectedOption);
        component.set("v.ListProducts",'');
        component.set('v.spinner',true);
        var isKeyExists = cateMap.hasOwnProperty(selectedOption);
        if(!isKeyExists){
            cateMap=Map;
            var action=component.get("c.getStock");
            action.setParams({'itemCategoryCode':  selectedOption,
                              'site':site
                             })
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    console.log('retValue '+JSON.stringify(retValue));
                    
                    cateMap[selectedOption]=retValue;
                    component.set('v.cateMap',cateMap); 
                    var CValue = cateMap[selectedOption];
                    // console.log('CValue '+JSON.stringify(CValue));
                    component.set("v.ListProducts", CValue);
                   component.set('v.searchedItemList',CValue);
                    component.set('v.spinner',false);
                    
                }
            });
            $A.enqueueAction(action);
        }
        else{
            var CValue=[];
            CValue = cateMap[selectedOption];
            console.log('cateMap1 '+cateMap);
            component.set("v.ListProducts", CValue);
            component.set('v.searchedItemList',CValue);
            component.set('v.spinner',false);
        }
        
    },
     subcatListing: function(component, event, helper){
        component.set("v.MainCat", '');
    },
    ProSearch: function(component, event, helper){
        
        var txtsrch = component.get('v.srchProCode');

        
        var products = component.get('v.searchedItemList');
        
        var filteredProducts = products.filter(function(product) {
            return (product.itemDescription.toLowerCase().includes(txtsrch.toLowerCase()));
        });
		//||      (product.Product_Code__c.toLowerCase().includes(txtsrch.toLowerCase()))
component.set("v.ListProducts", filteredProducts);  
    }	
    
    
    
})