({
    close : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        if(device == 'DESKTOP'){
            $A.get("e.force:closeQuickAction").fire();
        }else{
            window.history.go(-2)
        }
        
    },
    doInit:function(component, event, helper){
        // Define your Visualforce page URL
        var device = $A.get("$Browser.formFactor");
        if(device != 'DESKTOP'){
            var userId = $A.get("$SObjectType.CurrentUser.Id");
            var iphone = $A.get("$Browser.isIPhone");
            var android = $A.get("$Browser.isAndroid");
            
            $A.get("e.force:closeQuickAction").fire();
            if(android == true)
            {
                window.location.href = 'https://site-business-200--cambox.sandbox.my.salesforce-sites.com/pdf/OrderPdfMobile?Id='+component.get("v.recordId")+'&pageName=SalesOrderPdf&isMobile=True';
            }
            else
            {
                window.open('https://site-business-200--cambox.sandbox.my.salesforce-sites.com/pdf/OrderPdfMobile?Id='+component.get("v.recordId")+'&pageName=SalesOrderPdf&isMobile=True'+'', '_blank');
            }
            
            
            
            //window.open('https://velocity-speed-2661--elmechsbox.sandbox.my.salesforce-sites.com/pdf/SalesOrderPdf?Id='+component.get("v.recordId")+'&pageName=SalesOrderPdf&isMobile=True'+'', '_blank');
        }
    },
    printPage : function(component, event, helper){
        window.print();
    }
})