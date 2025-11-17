({
    handleFileChange : function(component, event, helper) {
        var file = event.getSource().getElement().files[0];
        component.set("v.file", file);
    },

    uploadFileApi : function(component, event, helper) {
        var file = component.get("v.file");
        if (!file) {
            helper.showToast('Please Select File to Upload', 'warning');
            return;
        }
        var modalId = component.get("v.modalId");
        var quality = component.get("v.quality");

        var reader = new FileReader();
        reader.onload = function(e) {
            if (file.name.includes(".heic")) {
                helper.uploadImage(component, e.target.result);
            } else {
                var img = new Image();
                img.onload = function() {
                    var canvas = document.createElement('canvas');
                    var ctx = canvas.getContext('2d');

                    canvas.width = img.width;
                    canvas.height = img.height;
                    ctx.drawImage(img, 0, 0);

                    var reducedImageData = canvas.toDataURL('image/jpeg', quality);
                    helper.uploadImage(component, reducedImageData);
                };
                img.src = e.target.result;
            }
        };
        reader.readAsDataURL(file);
    },

    closeModal : function(component, event, helper) {
        var modalId = component.get("v.modalId");
        document.getElementById(modalId).style.display = 'none';
        document.getElementById('fileInput').value = '';
    }
})