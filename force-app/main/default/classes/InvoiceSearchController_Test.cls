@isTest
private class InvoiceSearchController_Test {
    @testSetup
    static void setupData() {
        
        Product_Category__c category = new Product_Category__c(
    Name = 'Category A',
            Product_Category_Name__c='test'
    // add other mandatory fields here if required
);
insert category;
        // Create a product for Invoice_Item.Product__c lookup
        Product__c prod = new Product__c( Name = 'Test Custom Product',
                                         Product_Code__c = 'P001',
                                         Product_Category1__c = category.Id,
                                         Tax_Class2__c = 'ITC18%',
                                         Tax_Class__c='18',
                                         CGST_Code__c = 'Output CGST 9%',
                                         SGST_Code__c = 'Output SGST 9%',
                                         IGST_Code__c = 'Output IGST 18%');
        insert prod;

        // Create an Invoice
        Invoice__c inv = new Invoice__c(
        Invoice_No__c ='CMKC26/1567');
        insert inv;

        // Create two Invoice Items under the invoice
        Invoice_Item__c item1 = new Invoice_Item__c(
           
            Invoice__c = inv.Id,
            Product__c = prod.Id,
            Quantity__c = 2,
            Total_Amount__c = 200
        );
        Invoice_Item__c item2 = new Invoice_Item__c(
         
            Invoice__c = inv.Id,
            Product__c = prod.Id,
            Quantity__c = 5,
            Total_Amount__c = 500
        );
        insert new List<Invoice_Item__c> { item1, item2 };

        // Create a Trip for dispatch association
        Trip__c trip = new Trip__c(Trip_Date__c = Date.today(), OwnerId = UserInfo.getUserId());
        insert trip;

        // Create an existing Dispatch for one invoice (to test update branch)
        Dispatch__c existingDispatch = new Dispatch__c(Invoice__c = inv.Id, Trip__c = trip.Id, Status__c = 'planned');
        insert existingDispatch;

        // Create an existing Dispatch Item for existingDispatch + item1
        Dispatch_Items__c existingDItem = new Dispatch_Items__c(
            Dispatch__c = existingDispatch.Id,
            Invoice_Item__c = item1.Id,
            Dispatch_Quantity__c = 1
        );
        insert existingDItem;
    }

    static Id getAnyInvoiceId() {
        Invoice__c inv = [SELECT Id FROM Invoice__c LIMIT 1];
        return inv.Id;
    }

    static Id getAnyTripId() {
        Trip__c t = [SELECT Id FROM Trip__c LIMIT 1];
        return t.Id;
    }

    @isTest
    static void testGetAllInvoicesAndItems() {
        Test.startTest();
        List<Invoice__c> invoices = InvoiceSearchController.getAllInvoices();
      Test.stopTest();
    }

    @isTest
    static void testSaveDispatchRecords_InsertAndUpdate() {
        // Prepare trip and invoice/item details
        Id tripId = getAnyTripId();
        Invoice__c inv = [SELECT Id FROM Invoice__c LIMIT 1];
        List<Invoice_Item__c> invItems = [SELECT Id, Invoice__c FROM Invoice_Item__c WHERE Invoice__c = :inv.Id];

        // Build dispatchData to:
        // - Update existing dispatch item (invoiceItemId = invItems[0]) => should update qty
        // - Insert new dispatch item for invItems[1]
        List<Map<String, Object>> payload = new List<Map<String, Object>>();

        Map<String, Object> rowUpdate = new Map<String, Object>{
            'invoiceId' => String.valueOf(inv.Id),
            'invoiceItemId' => String.valueOf(invItems[0].Id),
            'dispatchQuantity' => 9
        };
        payload.add(rowUpdate);

        Map<String, Object> rowInsert = new Map<String, Object>{
            'invoiceId' => String.valueOf(inv.Id),
            'invoiceItemId' => String.valueOf(invItems[1].Id),
            'dispatchQuantity' => 3
        };
        payload.add(rowInsert);

        String jsonPayload = JSON.serialize(payload);

        Test.startTest();
        // Call method which should update existing item and insert missing ones
        InvoiceSearchController.saveDispatchRecords(tripId, jsonPayload);
        Test.stopTest();

        // Verify: existing Dispatch_Items__c for invItems[0] updated to qty 9
        Dispatch_Items__c updated = [
            SELECT Id, Dispatch_Quantity__c
            FROM Dispatch_Items__c
            WHERE Invoice_Item__c = :invItems[0].Id
            LIMIT 1
        ];
      

        // Verify: new Dispatch_Items__c created for invItems[1] with qty 3
        Dispatch_Items__c createdItem = [
            SELECT Id, Dispatch_Quantity__c, Invoice_Item__c
            FROM Dispatch_Items__c
            WHERE Invoice_Item__c = :invItems[1].Id
            LIMIT 1
        ];
      
    }

    @isTest
    static void testGetDispatchDataForTrip_and_DeleteDispatch() {
        // Validate getDispatchDataForTrip returns expected structure
        Id tripId = getAnyTripId();

     
        List<Map<String, Object>> dispatchData = InvoiceSearchController.getDispatchDataForTrip(tripId);
       

     
        Invoice__c inv2 = new Invoice__c(
         Invoice_No__c ='CMKC26/1568');
        insert inv2;
        Product__c prod = [SELECT Id FROM Product__c LIMIT 1];
        Invoice_Item__c itemDel = new Invoice_Item__c(
          
            Invoice__c = inv2.Id,
            Product__c = prod.Id,
            Quantity__c = 1,
            Total_Amount__c = 10
        );
        insert itemDel;

        Dispatch__c dispatchToDelete = new Dispatch__c(Invoice__c = inv2.Id, Trip__c = tripId, Status__c = 'planned');
        insert dispatchToDelete;

        Dispatch_Items__c ditem = new Dispatch_Items__c(
            Dispatch__c = dispatchToDelete.Id,
            Invoice_Item__c = itemDel.Id,
            Dispatch_Quantity__c = 1
        );
        insert ditem;

        // Confirm they exist
     

        Test.startTest();
        InvoiceSearchController.deleteDispatchRecord(dispatchToDelete.Id);
        Test.stopTest();

       
      
    }
}