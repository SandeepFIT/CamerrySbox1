public class InvoiceSearchController {
 @AuraEnabled(cacheable=true)
    public static List<Invoice__c> getAllInvoices() {
        return [
            SELECT Id, Name,Invoice_No__c
            FROM Invoice__c
            ORDER BY CreatedDate DESC
            LIMIT 1000
        ];
    }

    @AuraEnabled
    public static List<Invoice_Item__c> getInvoiceItems(Id invoiceId) {
        return [
            SELECT Id, Name, Quantity__c, Product__r.Name, Total_Amount__c
            FROM Invoice_Item__c
            WHERE Invoice__c = :invoiceId
        ];
    }
@AuraEnabled
public static void saveDispatchRecords(Id tripId, String dispatchData) {
    if (String.isBlank(dispatchData) || tripId == null) return;

    List<Object> rawList = (List<Object>) JSON.deserializeUntyped(dispatchData);

    // Group by InvoiceId
    Map<Id, List<Map<String, Object>>> invoiceToItemData = new Map<Id, List<Map<String, Object>>>();
    for (Object obj : rawList) {
        Map<String, Object> row = (Map<String, Object>) obj;
        if (!row.containsKey('invoiceId') || row.get('invoiceId') == null) continue;

        Id invoiceId;
        try {
            invoiceId = (String) row.get('invoiceId');
            if (invoiceId == null) continue;
        } catch (Exception e) {
            continue;
        }

        if (!invoiceToItemData.containsKey(invoiceId)) {
            invoiceToItemData.put(invoiceId, new List<Map<String, Object>>());
        }
        invoiceToItemData.get(invoiceId).add(row);
    }

    // Step 1: Fetch existing Dispatch__c
    Map<Id, Dispatch__c> existingDispatchMap = new Map<Id, Dispatch__c>();
    if (!invoiceToItemData.isEmpty()) {
        for (Dispatch__c d : [
            SELECT Id, Invoice__c
            FROM Dispatch__c
            WHERE Trip__c = :tripId AND Invoice__c IN :invoiceToItemData.keySet()
        ]) {
            existingDispatchMap.put(d.Invoice__c, d);
        }
    }

    // Step 2: Insert missing Dispatch__c
    List<Dispatch__c> dispatchToInsert = new List<Dispatch__c>();
    Map<Id, Id> invoiceToDispatchId = new Map<Id, Id>();

    for (Id invoiceId : invoiceToItemData.keySet()) {
        if (existingDispatchMap.containsKey(invoiceId)) {
            invoiceToDispatchId.put(invoiceId, existingDispatchMap.get(invoiceId).Id);
        } else {
            Dispatch__c newDispatch = new Dispatch__c(Invoice__c = invoiceId, Trip__c = tripId);
            dispatchToInsert.add(newDispatch);
        }
    }

    if (!dispatchToInsert.isEmpty()) {
        insert dispatchToInsert;
        for (Dispatch__c d : dispatchToInsert) {
            invoiceToDispatchId.put(d.Invoice__c, d.Id);
        }
    }

    // Step 3: Fetch existing Dispatch Items
    Map<String, Dispatch_Items__c> existingItemMap = new Map<String, Dispatch_Items__c>(); // Key = DispatchId + '_' + InvoiceItemId
    if (!invoiceToDispatchId.isEmpty()) {
        List<Dispatch_Items__c> existingItems = [
            SELECT Id, Dispatch__c, Invoice_Item__c, Dispatch_Quantity__c
            FROM Dispatch_Items__c
            WHERE Dispatch__c IN :invoiceToDispatchId.values()
        ];
        for (Dispatch_Items__c item : existingItems) {
            String key = item.Dispatch__c + '_' + item.Invoice_Item__c;
            existingItemMap.put(key, item);
        }
    }

    // Step 4: Update or Insert Items
    List<Dispatch_Items__c> itemsToUpdate = new List<Dispatch_Items__c>();
    List<Dispatch_Items__c> itemsToInsert = new List<Dispatch_Items__c>();

    for (Id invoiceId : invoiceToItemData.keySet()) {
        Id dispatchId = invoiceToDispatchId.get(invoiceId);
        if (dispatchId == null) continue;

        for (Map<String, Object> row : invoiceToItemData.get(invoiceId)) {
            if (!row.containsKey('invoiceItemId') || !row.containsKey('dispatchQuantity')) continue;

            Id invoiceItemId = (String) row.get('invoiceItemId');
            Decimal qty = Decimal.valueOf(String.valueOf(row.get('dispatchQuantity')));

            if (invoiceItemId == null || qty == null) continue;

            String key = dispatchId + '_' + invoiceItemId;

            if (existingItemMap.containsKey(key)) {
                Dispatch_Items__c existing = existingItemMap.get(key);
                existing.Dispatch_Quantity__c = qty;
                itemsToUpdate.add(existing);
            } else {
                Dispatch_Items__c newItem = new Dispatch_Items__c(
                    Dispatch__c = dispatchId,
                    Invoice_Item__c = invoiceItemId,
                    Dispatch_Quantity__c = qty
                );
                itemsToInsert.add(newItem);
            }
        }
    }

    if (!itemsToUpdate.isEmpty()) {
        update itemsToUpdate;
    }
    if (!itemsToInsert.isEmpty()) {
        insert itemsToInsert;
    }
}

    
    //newleyadded

    @AuraEnabled
    public static List<Map<String, Object>> getDispatchDataForTrip(Id tripId) {
        List<Dispatch__c> dispatches = [SELECT Id, Invoice__c, Invoice__r.Name,Invoice__r.Invoice_No__c FROM Dispatch__c WHERE Trip__c = :tripId];
        
        if (dispatches.isEmpty()) return new List<Map<String, Object>>();
        Map<Id, Id> invoiceToDispatchMap = new Map<Id, Id>();
    for (Dispatch__c d : dispatches) {
        invoiceToDispatchMap.put(d.Invoice__c, d.Id);
    }
        
        Set<Id> invoiceIds = new Set<Id>();
        for (Dispatch__c d : dispatches) {
            invoiceIds.add(d.Invoice__c);
        }
        
        List<Invoice__c> invoices = [
            SELECT Id, Name,Invoice_No__c,
            (SELECT Id, Name, Product__r.Name, Quantity__c, Total_Amount__c FROM Invoice_Items__r)
            FROM Invoice__c
            WHERE Id IN :invoiceIds
        ];
        
        Map<Id, List<Dispatch_Items__c>> dispatchMap = new Map<Id, List<Dispatch_Items__c>>();
        for (Dispatch_Items__c dItem : [
            SELECT Id, Invoice_Item__c, Dispatch_Quantity__c
            FROM Dispatch_Items__c
            WHERE Dispatch__r.Trip__c = :tripId
        ]) {
            if (!dispatchMap.containsKey(dItem.Invoice_Item__c)) {
                dispatchMap.put(dItem.Invoice_Item__c, new List<Dispatch_Items__c>());
            }
            dispatchMap.get(dItem.Invoice_Item__c).add(dItem);
        }
        system.debug('invoices'+invoices);
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (Invoice__c inv : invoices) {
            Map<String, Object> row = new Map<String, Object>();
            row.put('selectedInvoiceId', inv.Id);
            row.put('selectedInvoiceName', inv.Invoice_No__c);
              row.put('dispatchId', invoiceToDispatchMap.get(inv.Id));
                    system.debug('entered11');
            
            List<Map<String, Object>> invoiceItems = new List<Map<String, Object>>();
            for (Invoice_Item__c item : inv.Invoice_Items__r) {
                Map<String, Object> itemMap = new Map<String, Object>();
                itemMap.put('Id', item.Id);
                itemMap.put('Name', item.Name);
                itemMap.put('Product__r', new Map<String, Object>{ 'Name' => item.Product__r.Name });
                itemMap.put('Quantity__c', item.Quantity__c);
                itemMap.put('Total_Amount__c', item.Total_Amount__c);
                itemMap.put('Dispatch_Quantity__c',
                            dispatchMap.containsKey(item.Id) ? dispatchMap.get(item.Id)[0].Dispatch_Quantity__c : null);
                invoiceItems.add(itemMap);
            }
            
            row.put('invoiceItems', invoiceItems);
            result.add(row);
        }
        
        return result;
    }
    
    @AuraEnabled
public static void deleteDispatchRecord(Id dispatchId) {
    if (dispatchId != null) {
        List<Dispatch_Items__c> itemsToDelete = [
            SELECT Id FROM Dispatch_Items__c WHERE Dispatch__c = :dispatchId
        ];
        delete itemsToDelete;

        Dispatch__c dispatchToDelete = [SELECT Id FROM Dispatch__c WHERE Id = :dispatchId LIMIT 1];
        delete dispatchToDelete;
    }
}

    


}