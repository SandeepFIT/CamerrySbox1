public class FreezerQRControllers {
    public List<Freezer_Master__c> freezerList { get; set; }
    public Id lastFreezerId { get; set; }
    
    public FreezerQRControllers(ApexPages.StandardController controller) {
        this(); // Call the existing logic in no-arg constructor
    }
    
    public FreezerQRControllers() {
        freezerList = new List<Freezer_Master__c>();
        String idsParam = ApexPages.currentPage().getParameters().get('ids');
        
        if (!String.isBlank(idsParam)) {
            List<Id> ids = new List<Id>();
            for (String sid : idsParam.split(',')) {
                if (!String.isBlank(sid)) {
                    ids.add((Id)sid.trim());
                }
            }
            
            freezerList = [SELECT Id, Name, QR_Code__c, Freezer_Type__c, Capacity_Litre__c 
                           FROM Freezer_Master__c 
                           WHERE Id IN :ids];
            
            freezerList.sort(new FreezerNameComparator());
            if (!freezerList.isEmpty()) {
                lastFreezerId = freezerList[freezerList.size() - 1].Id;
            }
        }
    }
    
    class FreezerNameComparator implements Comparator<Freezer_Master__c> {
        public Integer compare(Freezer_Master__c a, Freezer_Master__c b) {
            if (a == null && b == null) return 0;
            if (a == null) return -1;
            if (b == null) return 1;
            
            String nameA = a.Name != null ? a.Name : '';
            String nameB = b.Name != null ? b.Name : '';
            return nameA.toLowerCase().compareTo(nameB.toLowerCase());
        }
        
        
    }
}