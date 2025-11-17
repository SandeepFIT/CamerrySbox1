({
    toggleCamera: function(component, event, helper) {
        const videoElement = component.find("videoElement").getElement();
        
        if (!videoElement.srcObject) {
            navigator.mediaDevices.getUserMedia({ video: true })
                .then(stream => {
                    videoElement.srcObject = stream;
                    this.switchCamera(component, videoElement);
                })
                .catch(error => {
                    console.error('Error accessing the camera: ', error);
                    alert('Please give permission for Camera');
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title: 'Error',
                        message: 'Camera permission is required to switch cameras.',
                        type: 'error'
                    });
                    toastEvent.fire();
                });
        } else {
            this.switchCamera(component, videoElement);
        }
    },

    switchCamera: function(component, videoElement) {
        const videoTracks = videoElement.srcObject.getVideoTracks();
        const currentFacingMode = videoTracks[0].getSettings().facingMode;
        const newFacingMode = currentFacingMode === 'user' ? 'environment' : 'user';

        this.stopCamera(component);

        navigator.mediaDevices.getUserMedia({ video: { facingMode: newFacingMode }, audio: false })
            .then(stream => {
                videoElement.srcObject = stream;
                component.set("v.showCaptureButton", true);
                component.set("v.showStartButton", false);
                component.set("v.showSaveButton", false);
                this.hideImageElement(component);
            })
            .catch(error => {
                console.error('Error switching camera: ', error);
            });
    },

    stopCamera: function(component, event, helper) {
        const videoElement = component.find("videoElement").getElement();
        if (videoElement.srcObject) {
            videoElement.srcObject.getTracks().forEach(track => track.stop());
            videoElement.srcObject = null;
        }
        this.hideImageElement(component);
        component.set("v.showCaptureButton", false);
        component.set("v.showStartButton", true);
        component.set("v.buttonLabel", 'Take Photo');
    },

    hideImageElement: function(component, event, helper) {
        const imageElement = component.find("imageElement").getElement();
        imageElement.setAttribute('src', "");
        imageElement.classList.add('slds-hide');
        imageElement.classList.remove('slds-show');
    },

    initCamera: function(component, event, helper) {
        navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' }, audio: false })
            .then(stream => {
                component.set("v.showCaptureButton", true);
                component.set("v.showStartButton", false);
                component.set("v.showSaveButton", false);
                this.hideImageElement(component);
                const videoElement = component.find("videoElement").getElement();
                videoElement.srcObject = stream;
            })
            .catch(error => {
                console.error('Error accessing the camera: ', error);
            });
    },

    captureImage: function(component, event, helper) {
        const videoElement = component.find("videoElement").getElement();
        if (videoElement && videoElement.srcObject !== null) {
            const canvasElement = component.find("canvas").getElement();
            canvasElement.height = videoElement.videoHeight;
            canvasElement.width = videoElement.videoWidth;
            const context = canvasElement.getContext('2d');
            context.drawImage(videoElement, 0, 0, canvasElement.width, canvasElement.height);
            const imageData = canvasElement.toDataURL('image/png');
            const imageElement = component.find("imageElement").getElement();
            imageElement.setAttribute('src', imageData);
            component.set("v.showCaptureButton", false);
            component.set("v.showSaveButton", true);
            component.set("v.showStartButton", true);
            component.set("v.buttonLabel", 'Re-take');
            videoElement.srcObject.getTracks().forEach(track => track.stop());
            videoElement.srcObject = null;
            imageElement.classList.add('slds-show');
            imageElement.classList.remove('slds-hide');
            component.find("camera-container").getElement().classList.add('image-captured');
        }
    },

    saveImage: function(component, event, helper) {
        component.set("v.showSpinner", true);
        const canvasElement = component.find("canvas").getElement();
        const imageData = canvasElement.toDataURL('image/png');
        const fileName = 'captured_image.png';
        const action = component.get("c.saveFile");
        action.setParams({
            parentId: component.get("v.recordId"),
            fileName: fileName,
            base64Data: imageData.split(',')[1]
        });
        action.setCallback(this, response => {
            const state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.buttonLabel", 'Take Photo');
                component.set("v.showCaptureButton", false);
                component.set("v.showStartButton", true);
                component.set("v.showSaveButton", false);
                component.set("v.showSpinner", false);
                this.hideImageElement(component);
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Success',
                    message: 'Image saved successfully',
                    type: 'success'
                });
                toastEvent.fire();
            } else {
                component.set("v.showSpinner", false);
                const errors = response.getError();
                console.error('Error uploading content version:', errors[0].message);
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title: 'Error',
                    message: 'Failed to save image: ' + errors[0].message,
                    type: 'error'
                });
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    }
})