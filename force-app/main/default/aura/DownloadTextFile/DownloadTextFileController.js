({
    doInit : function(component, event, helper) {
        
        var recordId = component.get('v.recordId');
        var device = $A.get("$Browser.formFactor");
        if(device == 'DESKTOP'){
            var urlPdf = "/apex/SingleQRController?id=" + recordId;
            $A.get("e.force:closeQuickAction").fire();
            window.open(urlPdf, "_blank");
            
        }
    
    }
})