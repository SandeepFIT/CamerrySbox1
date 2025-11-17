public class QRCodePDFController {
    public List<QR_Code__c> qrList { get; set; }
    public Id lastQRId { get; set; }

    public QRCodePDFController(ApexPages.StandardSetController stdSetController) {
        qrList = new List<QR_Code__c>();

        // Try getting selected records from the StandardSetController (List Button)
        List<QR_Code__c> selected = (List<QR_Code__c>)stdSetController.getSelected();

        if (selected != null && !selected.isEmpty()) {
            for (QR_Code__c qr : selected) {
                if (qr != null) {
                    qrList.add(qr);
                }
            }
        } else {
            // Fallback: Check if 'ids' is passed in URL (e.g., ?ids=xxx,yyy,zzz)
            String idsParam = ApexPages.currentPage().getParameters().get('ids');
            if (idsParam != null) {
                List<String> idList = idsParam.split(',');
                qrList = [
                    SELECT Id, Name, QR_Code__c /* add more fields here if needed */
                    FROM QR_Code__c
                    WHERE Id IN :idList
                ];
            }
        }

        // Sort the list by Name
        qrList.sort(new QRNameComparator());

        // Set the last record Id for future reference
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