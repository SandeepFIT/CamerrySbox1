public with sharing class SingleQRController {
    public QR_Code__c qr { get; set; }
    
    public SingleQRController(ApexPages.StandardController controller) {
        Id recordId = controller.getId();
        
        // Explicitly query the fields you need
        qr = [
            SELECT Id, Name 
            FROM QR_Code__c 
            WHERE Id = :recordId
            LIMIT 1
        ];

        // Generate filename with timestamp
        Datetime now = Datetime.now();
        String formatted = now.format('yyyyMMdd_HHmmss'); 
        String fileName = 'SerialNumber_' + qr.Name + '_' + formatted + '.txt';

        ApexPages.currentPage().getHeaders().put(
            'Content-Disposition',
            'attachment; filename=' + fileName
        );
    }

    public String getZPLData() {
        String zpl = '';

        
        zpl += '^XA\n';
        zpl += '^SZ2^JMA\n';
        zpl += '^MCY^PMN\n';
        zpl += '^PW812\n'; // double width for 2 QR codes
        zpl += '^JZY\n';
        zpl += '^LH0,0^LRN\n';
        zpl += '^XA\n';

        // Use Custom Label (Left Side)
        String template = System.Label.QR_LeftSide;
        template = template.replace('\\n', '\n'); 
        template = template.replace('{!QRCode}', qr.Id + '/' + qr.Name);
        template = template.replace('{!QRText}', qr.Name);
        zpl += template;

        zpl += '^PQ1,0,1,Y\n';
        zpl += '^XZ\n';

        return zpl.trim();
    }
}