public class FreezerQRListViewbuttonController {
    public List<Freezer_Master__c> freezerList { get; set; }

    public FreezerQRListViewbuttonController(ApexPages.StandardSetController stdSetController) {
        this.freezerList = (List<Freezer_Master__c>)stdSetController.getSelected();
    }
}