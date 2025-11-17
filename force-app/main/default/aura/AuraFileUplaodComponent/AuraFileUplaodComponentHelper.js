({
    uploadImage : function(component, imageData) {
        var file = component.get("v.file");
        var action = component.get("c.uploadFileToServer");
        var modalId = component.get("v.modalId");
        
        action.setParams({
            imageData: imageData.replace(/^data:image\/(png|jpg|jpeg);base64,/, ""),
            fileName: file.name
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                document.getElementById(modalId).style.display = 'none';
                this.showToast('File uploaded successfully', 'success');
            } else {
                this.showToast('Error uploading file', 'error');
            }
        });
        
        $A.enqueueAction(action);
    },

    showToast : function(message, type) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "message": message,
            "type": type
        });
        toastEvent.fire();
    }
})