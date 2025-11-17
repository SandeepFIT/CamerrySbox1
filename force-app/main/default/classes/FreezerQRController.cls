public class FreezerQRController {
    public List<Freezer_Master__c> freezerList { get; set; }
    public Id lastFreezerId { get; set; }

    public FreezerQRController(ApexPages.StandardSetController stdSetController) {
        List<Freezer_Master__c> selected = (List<Freezer_Master__c>)stdSetController.getSelected();
        system.debug(selected);

        // Filter out null records manually
        freezerList = new List<Freezer_Master__c>();
        for (Freezer_Master__c f : selected) {
            if (f != null) {
                freezerList.add(f);
            }
        }

        // Sort the filtered list
        freezerList.sort(new FreezerNameComparator());

        //  Set lastFreezerId for conditional page break
        if (!freezerList.isEmpty()) {
            lastFreezerId = freezerList[freezerList.size() - 1].Id;
        }
    }

    // Comparator class that handles null Name fields safely
    public class FreezerNameComparator implements Comparator<Freezer_Master__c> {
        public Integer compare(Freezer_Master__c a, Freezer_Master__c b) {
            if (a == null && b == null) return 0;
            if (a == null) return -1;
            if (b == null) return 1;

            String nameA = a.Name != null ? a.Name.toLowerCase() : '';
            String nameB = b.Name != null ? b.Name.toLowerCase() : '';
            return nameA.compareTo(nameB);
        }
    }
}