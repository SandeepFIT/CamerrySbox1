({
    doInit: function(component, event, helper) {
        component.set("v.showModal", true);
        helper.fetchLastAutoNumber(component);
    },
closeModal: function(component, event, helper) {
    var navEvt = $A.get("e.force:navigateToURL");
    navEvt.setParams({
        "url": "/lightning/o/QR_Code__c/list?filterName=Recent" // Navigates to QR_Code__c list view
    });
    navEvt.fire();
},

   calculateEndNumber: function(component, event, helper) {
    var count = parseInt(component.get("v.recordCount"), 10) || 0;
    var start = parseInt(component.get("v.lastAutoNumber"), 10) || 0;
    component.set("v.endNumber", start + count);
},

    insertRecords: function(component, event, helper) {
        var count = component.get("v.recordCount");
        var action = component.get("c.createQRRecords");
        action.setParams({ numberOfRecords: count });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var ids = response.getReturnValue();
                var idParam = ids.join(',');
                //window.open('/apex/QRCodeBulkPdf?ids=' + idParam, '_blank');
                 var url = '/apex/SerialNumberQRFromAura?ids=' + ids.join(',');
                window.open(url, '_blank');
                 var navEvt = $A.get("e.force:navigateToURL");
    navEvt.setParams({
        "url": "/lightning/o/QR_Code__c/list?filterName=Recent" // Navigates to QR_Code__c list view
    });
    navEvt.fire();
                component.set("v.showModal", false);
            }
        });
        $A.enqueueAction(action);
    }
})