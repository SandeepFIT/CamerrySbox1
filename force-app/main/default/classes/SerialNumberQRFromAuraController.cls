/**
 * Class Name     : SerialNumberQRFromAuraController
 * Description    : Generates ZPL text for printing QR codes (two per label).
 *                  Supports download via Visualforce page.
 *
 * Created By     : Rakesh Reddy
 * Created Date   : 20-Aug-2025
 *
 * Modified By    : Rakesh Reddy
 * Modified Date  : 21-Aug-2025
 * Modification   : Code Updated to support 2 QR codes per row and Added Custom Label support for dynamic ZPL templates.
 *
 * Notes:
 * - Uses Custom Labels QR_LeftSide and QR_RightSide
 * - Dynamically generates file name with timestamp
 * - Handles odd/even number of records (last record single QR if odd count)
 * - This class is used in SerialNumberQRFromAura.vfp
 */


public class SerialNumberQRFromAuraController {
    
    public List<QR_Code__c> serials { get; set; }

    public String getZplData() {
        String idsParam = ApexPages.currentPage().getParameters().get('ids');
        if (String.isBlank(idsParam)) {
            return 'No IDs provided.';
        }
        
        Datetime now = Datetime.now();
        String formatted = now.format('yyyyMMdd_HHmmss'); 
        String fileName = 'SerialNumbers_' + formatted + '.txt';
        
        // Set header for download
        ApexPages.currentPage().getHeaders().put(
            'Content-Disposition',
            'attachment; filename=' + fileName
        );

        List<Id> recordIds = new List<Id>();
        for (String s : idsParam.split(',')) {
            if (String.isNotBlank(s)) {
                try {
                    recordIds.add(Id.valueOf(s.trim()));
                } catch (Exception e) {
                    // ignore invalid id strings
                }
            }
        }

        if (recordIds.isEmpty()) {
            return 'No valid record IDs found.';
        }

        serials = [
            SELECT Id, Name
            FROM QR_Code__c
            WHERE Id IN :recordIds
        ];

        String zpl = '';
        Integer i = 0;

        while (i < serials.size()) {
            QR_Code__c first = serials[i];
            QR_Code__c second = (i + 1 < serials.size()) ? serials[i + 1] : null;

            zpl += '^XA\n';
            zpl += '^SZ2^JMA\n';
            zpl += '^MCY^PMN\n';
            zpl += '^PW812\n'; // double width for 2 QR codes
            zpl += '^JZY\n';
            zpl += '^LH0,0^LRN\n';
            zpl += '^XA\n';

            // First QR (left side)
            string leftSideDeafultCode = System.Label.QR_LeftSide;
            leftSideDeafultCode = leftSideDeafultCode.replace('\\n', '\n'); // convert literal "\n" to actual newline
            string leftSideFinalCode1 = leftSideDeafultCode.replace('{!QRCode}', first.Id + '/' +first.Name); 
            string leftSideFinalCode2 = leftSideFinalCode1.replace('{!QRText}', first.Name); 
            
            zpl +=leftSideFinalCode2;
            /*zpl += '^FO113,50^BQN,2,5^FDLA,' + first.Name + '^FS\n';
            zpl += '^FT113,43^CI0^A0N,23,30^FD' + first.Name + '^FS\n';
            zpl += '^FO270,15^XGR:CAMERRY.BMP,1,1^FS\n';*/

            // Second QR (right side) if available
            if (second != null) {
                string rightSideDeafultCode = System.Label.QR_RightSide;
                rightSideDeafultCode = rightSideDeafultCode.replace('\\n', '\n'); // convert literal "\n" to actual newline
            string rightSideFinalCode1 = rightSideDeafultCode.replace('{!QRCode}',second.Id + '/' + second.Name); 
            string rightSideFinalCode2 = rightSideFinalCode1.replace('{!QRText}', second.Name); 
            zpl +=rightSideFinalCode2;
                /*zpl += '^FO520,50^BQN,2,5^FDLA,' + second.Name + '^FS\n';
                zpl += '^FT520,43^CI0^A0N,23,30^FD' + second.Name + '^FS\n';
                zpl += '^FO670,10^XGR:CAMERRY.BMP,1,1^FS\n';*/
            }

            zpl += '^PQ1,0,1,Y\n';
            zpl += '^XZ\n';

            i += 2; // move to next pair
        }

        return zpl.trim();
    }

}