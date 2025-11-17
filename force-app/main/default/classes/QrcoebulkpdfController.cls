public class QrcoebulkpdfController {
    public List<QR_Code__c> qrList { get; set; }
    public Id lastQRId { get; set; }

    // Required constructor when using standardController
    public QrcoebulkpdfController() {
        qrList = new List<QR_Code__c>();

            // 2. Fallback to check URL parameter ?ids=a0zXX,a0zYY
            String idsParam = ApexPages.currentPage().getParameters().get('ids');
            if (idsParam != null) {
                List<Id> idList = new List<Id>();
                for (String sId : idsParam.split(',')) {
                    if (sId != null && sId.trim().startsWith('a0')) {
                        idList.add((Id)sId.trim());
                    }
                }

                if (!idList.isEmpty()) {
                    qrList = [
                        SELECT Id, Name, QR_Code__c, Assigned__c
                        FROM QR_Code__c
                        WHERE Id IN :idList
                    ];
                }
            }
        

        // Sort by Name
        qrList.sort(new QRNameComparator());

        // Set last record ID
        if (!qrList.isEmpty()) {
            lastQRId = qrList[qrList.size() - 1].Id;
        }
    }

    class QRNameComparator implements Comparator<QR_Code__c> {
        public Integer compare(QR_Code__c a, QR_Code__c b) {
            if (a == null && b == null) return 0;
            if (a == null) return -1;
            if (b == null) return 1;
            String nameA = a.Name != null ? a.Name.toLowerCase() : '';
            String nameB = b.Name != null ? b.Name.toLowerCase() : '';
            return nameA.compareTo(nameB);
        }
    }
}