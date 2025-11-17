public with sharing class BrandingRequestItemsController {

    @AuraEnabled(cacheable=true)
    public static List<Branding_Request_Item__c> getBrandingItems(Id brandingRequestId) {
        if (String.isBlank(brandingRequestId)) {
            return new List<Branding_Request_Item__c>();
        }

        return [
            SELECT Id, Name, Description__c, Requested_Date__c, UOM__c,
                   Quantity__c, Unit_Price__c, Amount__c, Branding_Request__c
            FROM Branding_Request_Item__c
            WHERE Branding_Request__c = :brandingRequestId
            ORDER BY CreatedDate ASC
        ];
    }

    @AuraEnabled
    public static void saveBrandingItems(Id recordId, List<Branding_Request_Item__c> items) {
        // Associate each item with the parent record if needed
        for (Branding_Request_Item__c item : items) {
            item.Branding_Request__c = recordId; // change field name based on your parent relationship
        }

        upsert items;
    }

    @AuraEnabled(cacheable=true)
    public static Branding_Request__c getBrandingRequestDetails(Id brandingRequestId) {
        return [
            SELECT Id, Name, Description__c, Requested_Date__c, Status__c
            FROM Branding_Request__c
            WHERE Id = :brandingRequestId
            LIMIT 1
        ];
    }
    @AuraEnabled
    public static Date getParentRequestedDate(Id recordId) {
        Branding_Request__c parent = [SELECT Id, Requested_Date__c FROM Branding_Request__c WHERE Id = :recordId LIMIT 1];
        return parent.Requested_Date__c;
    }
}