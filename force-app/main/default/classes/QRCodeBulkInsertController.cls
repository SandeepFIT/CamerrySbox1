public with sharing class QRCodeBulkInsertController {

   @AuraEnabled(cacheable=true)
public static Integer getLastAutoNumber() {
    List<QR_Code__c> qrList = [
        SELECT Name 
        FROM QR_Code__c 
        WHERE Name != null 
        ORDER BY CreatedDate DESC 
        LIMIT 1
    ];

    system.debug('qrList' + qrList);
    if (!qrList.isEmpty()) {
        String nameVal = qrList[0].Name;
        // Extract digits only from Name (e.g., "QR-000009" => "000009")
        String numericPart = nameVal.replaceAll('\\D+', ''); 
        if (isNumeric(numericPart)) {
             system.debug( '==================>' + Integer.valueOf(numericPart));
            return Integer.valueOf(numericPart);
           
        }
    }
    return 0;
}

    @AuraEnabled
    public static List<Id> createQRRecords(Integer numberOfRecords) {
        if (numberOfRecords == null || numberOfRecords <= 0) {
            throw new AuraHandledException('Please provide a valid number of records to create.');
        }

        List<QR_Code__c> newQRs = new List<QR_Code__c>();
        for (Integer i = 0; i < numberOfRecords; i++) {
            newQRs.add(new QR_Code__c());
        }
        insert newQRs;

        List<Id> ids = new List<Id>();
        for (QR_Code__c qr : newQRs) {
            ids.add(qr.Id);
        }

        return ids;
    }

    // Helper method to check if a string is numeric
    private static Boolean isNumeric(String str) {
        if (String.isBlank(str)) return false;
        try {
            Decimal d = Decimal.valueOf(str);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}