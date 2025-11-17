({
 getCategory: function(component, event, helper){
       
            var action=component.get("c.getCategories");
            action.setCallback(this,function(response){ 
                if(response.getState() == "SUCCESS"){ 
                    var retValue = response.getReturnValue();
                    component.set('v.buttonLabels',retValue);

                }
            });
            $A.enqueueAction(action);  
  /*   var cate= component.get('v.buttonLabels');
     if(cate!=null && cate!=undefined){
         helper.getStockList(component, event, helper);

     }*/
       },
     getOutstanding: function(component, event, helper){
         var acc= component.get("v.CustCode");
         var action=component.get("c.getOutstanding");
           action.setParams({'prtycode':  acc
                             })
         action.setCallback(this,function(response){ 
             if(response.getState() == "SUCCESS"){ 
                 var retValue = response.getReturnValue();

                console.log(JSON.stringify(retValue)); 
                 component.set('v.outstandingList',retValue.outstanding);
                 component.set('v.Totaloutstanding',retValue.TotalOutstanding);
                 component.set('v.spinner',false);
             }
         });
         $A.enqueueAction(action);              
       },
    
    
	disablePullRefresh: function(component, event, helper){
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
    
    getStockList: function(component, event, helper){
         var action=component.get("c.getStock");

         action.setCallback(this,function(response){ 
             if(response.getState() == "SUCCESS"){ 
                 var retValue = response.getReturnValue();

                console.log(JSON.stringify(retValue)); 
           
             }
         });
         $A.enqueueAction(action);              
       },

    
})