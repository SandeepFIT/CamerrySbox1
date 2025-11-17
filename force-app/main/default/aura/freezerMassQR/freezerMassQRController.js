// freezerMassQRController.js
({
    handleGeneratePDF : function(component, event, helper) {
        var selectedIds = component.get("v.recordIds");

        if (!selectedIds || selectedIds.length === 0) {
            alert('Please select records from the list view first.');
            return;
        }

        var joinedIds = selectedIds.join(',');
        var pdfUrl = '/apex/FreezerQRCodePDF?ids=' + joinedIds;

        // Open the PDF in a new tab
        window.open(pdfUrl, '_blank');
    }
})