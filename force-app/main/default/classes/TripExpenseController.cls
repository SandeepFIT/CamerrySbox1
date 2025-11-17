public class TripExpenseController { 
@AuraEnabled(cacheable=true)
public static Map<String, Object> getExpenseConfig() {
    Map<String, Object> response = new Map<String, Object>();

    // Picklist values
    Map<String, List<String>> picklists = new Map<String, List<String>>();
    List<String> fields = new List<String>{ 'Expense_type__c', 'Mode_of_payment__c' };

    Schema.DescribeSObjectResult objDescribe = Trip_Expense_Item__c.SObjectType.getDescribe();
    Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();

    for (String fieldName : fields) {
        if (fieldMap.containsKey(fieldName)) {
            List<String> values = new List<String>();
            for (Schema.PicklistEntry entry : fieldMap.get(fieldName).getDescribe().getPicklistValues()) {
                values.add(entry.getLabel());
            }
            picklists.put(fieldName, values);
        }
    }

    response.put('picklists', picklists);

    // ListView Id for "This Month" on Expense__c
    List<ListView> listviews = [
        SELECT Id 
        FROM ListView 
        WHERE SobjectType = 'Trip_Expense_Item__c' AND Name = 'This Month' 
        LIMIT 1
    ];
    if (!listviews.isEmpty()) {
        response.put('listViewId', listviews[0].Id);
    } else {
        response.put('listViewId', null);
    }

    return response;
}

    
   @AuraEnabled
public static List<Trip_Expense_Item__c> saveExpenses(Id recordId, List<Trip_Expense_Item__c> expenseLines) {
    System.debug(' saveExpenses called');
    System.debug('recordId: ' + recordId);
    System.debug('️ expenseLines (input): ' + expenseLines);

    if (recordId == null || expenseLines == null || expenseLines.isEmpty()) {
        throw new AuraHandledException('Invalid input. recordId and expenses are required.');
    }

    // attach parent Id only if Trip__c is not already set
    for (Trip_Expense_Item__c line : expenseLines) {
        if (line.Trip__c == null) {
            line.Trip__c = recordId;
            System.debug(' Trip__c set to recordId for line: ' + line);
        } else {
            System.debug(' Skipped setting Trip__c (already has value): ' + line.Trip__c);
        }
    }

    upsert expenseLines;
    System.debug(' Successfully upserted: ' + expenseLines);

    return expenseLines;
}
    
    @AuraEnabled
public static Boolean isFileUploaded(Id expItemId) {
    Integer countFiles = [
        SELECT COUNT() 
        FROM ContentDocumentLink 
        WHERE LinkedEntityId = :expItemId
    ];
    return countFiles > 0; // true if file exists
}


}