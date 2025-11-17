// FreezerQRListWrapperController.js
({
    doInit : function(component, event, helper) {
        var selectedRecords = component.get("v.recordIds");
        if (!selectedRecords || selectedRecords.length === 0) {
            alert("Please select at least one record.");
            return;
        }

        var idsParam = selectedRecords.join(',');
        var vfURL = '/apex/FreezerBulkPdfs?ids=' + idsParam;
        window.open(vfURL, '_blank');
    }
})