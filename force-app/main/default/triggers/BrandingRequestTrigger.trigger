trigger BrandingRequestTrigger on Branding_request__c (after insert) {
    for (Branding_Request__c req : Trigger.New) {
        BrandingRequestNotificationHelper.sendNotification(req);
    }
}