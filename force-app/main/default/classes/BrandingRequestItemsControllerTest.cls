@isTest
public class BrandingRequestItemsControllerTest {

    @testSetup
    static void setupData() {
        // Create test Branding Request
        Branding_Request__c brandingRequest = new Branding_Request__c(
          Description__c = 'Test description',
            Requested_Date__c = Date.today(),
            Status__c = 'Requested'
        );
        insert brandingRequest;

        // Create some Branding Request Items
        List<Branding_Request_Item__c> itemList = new List<Branding_Request_Item__c>();
        for (Integer i = 0; i < 3; i++) {
            itemList.add(new Branding_Request_Item__c(
              
                Description__c = 'Item Desc ' + i,
                Requested_Date__c = Date.today(),
                UOM__c = 'Box',
                Quantity__c = 10 + i,
                Unit_Price__c = 50.0,
                Amount__c = (10 + i) * 50,
                Branding_Request__c = brandingRequest.Id
            ));
        }
        insert itemList;
    }

    @isTest
    static void testGetBrandingItems_validId() {
        Branding_Request__c req = [SELECT Id FROM Branding_Request__c LIMIT 1];
        Test.startTest();
        List<Branding_Request_Item__c> items = BrandingRequestItemsController.getBrandingItems(req.Id);
        Test.stopTest();
        System.assert(items.size() > 0);
    }

    @isTest
    static void testGetBrandingItems_blankId() {
        Test.startTest();
        List<Branding_Request_Item__c> items = BrandingRequestItemsController.getBrandingItems(null);
        Test.stopTest();
        System.assertEquals(0, items.size());
    }

    @isTest
    static void testSaveBrandingItems() {
        Branding_Request__c req = [SELECT Id FROM Branding_Request__c LIMIT 1];

        List<Branding_Request_Item__c> newItems = new List<Branding_Request_Item__c>();
        newItems.add(new Branding_Request_Item__c(
            Description__c = 'New Item',
            Requested_Date__c = Date.today(),
            UOM__c = 'Piece',
            Quantity__c = 5,
            Unit_Price__c = 100.0,
            Amount__c = 500.0
        ));

        Test.startTest();
        BrandingRequestItemsController.saveBrandingItems(req.Id, newItems);
        Test.stopTest();

        List<Branding_Request_Item__c> insertedItems = [SELECT Id FROM Branding_Request_Item__c WHERE Branding_Request__c = :req.Id];
        System.assert(insertedItems.size() > 0);
    }

    @isTest
    static void testGetBrandingRequestDetails() {
        Branding_Request__c req = [SELECT Id FROM Branding_Request__c LIMIT 1];
        Test.startTest();
        Branding_Request__c result = BrandingRequestItemsController.getBrandingRequestDetails(req.Id);
        Test.stopTest();
        System.assertEquals(req.Id, result.Id);
    }

    @isTest
    static void testGetParentRequestedDate() {
        Branding_Request__c req = [SELECT Id FROM Branding_Request__c LIMIT 1];
        Test.startTest();
        Date requestedDate = BrandingRequestItemsController.getParentRequestedDate(req.Id);
        Test.stopTest();
        System.assertEquals(Date.today(), requestedDate);
    }
}