public with sharing class FreezerQRListController {
    public List<QR_Code__c> qrCodes { get; set; }
    
    public FreezerQRListController() {
        String idsParam = ApexPages.currentPage().getParameters().get('ids');
        system.debug(idsParam);
        List<string> qrCodeIds = new List<string>();
        
        if (idsParam != null) {
            qrCodeIds = new List<string>(idsParam.split(','));
        }
        system.debug(qrCodeIds);
        qrCodes = [SELECT Id, Name 
                    FROM QR_Code__c 
                    WHERE Id IN :qrCodeIds];
    }
}