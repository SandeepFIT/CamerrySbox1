public class AccountOwnershipBatchProcessor implements Queueable, Database.AllowsCallouts {
    private Map<Id, Id> distributorToOwnerMap;

    public AccountOwnershipBatchProcessor(Map<Id, Id> distributorToOwnerMap) {
        this.distributorToOwnerMap = distributorToOwnerMap;
    }

    public void execute(QueueableContext context) {
        // Group related records by distributor owner
        Map<Id, List<Account>> dealerMapByOwner = new Map<Id, List<Account>>();
        Map<Id, List<Lead__c>> leadMapByOwner = new Map<Id, List<Lead__c>>();

        // Query related dealers and leads
        List<Account> relatedDealers = [
            SELECT Id, OwnerId, Distributor__c 
            FROM Account 
            WHERE Distributor__c IN :distributorToOwnerMap.keySet() 
            AND Customer_Type__c = 'Dealer'
        ];

        List<Lead__c> relatedLeads = [
            SELECT Id, OwnerId, Distributor__c 
            FROM Lead__c 
            WHERE Distributor__c IN :distributorToOwnerMap.keySet()
        ];

        // Organize records by distributor's new owner
        for (Account dealer : relatedDealers) {
            Id newOwnerId = distributorToOwnerMap.get(dealer.Distributor__c);
            if (newOwnerId != null) {
                if (!dealerMapByOwner.containsKey(newOwnerId)) {
                    dealerMapByOwner.put(newOwnerId, new List<Account>());
                }
                dealerMapByOwner.get(newOwnerId).add(dealer);
            }
        }

        for (Lead__c lead : relatedLeads) {
            Id newOwnerId = distributorToOwnerMap.get(lead.Distributor__c);
            if (newOwnerId != null) {
                if (!leadMapByOwner.containsKey(newOwnerId)) {
                    leadMapByOwner.put(newOwnerId, new List<Lead__c>());
                }
                leadMapByOwner.get(newOwnerId).add(lead);
            }
        }

        // Update dealers owner by owner
        for (Id ownerId : dealerMapByOwner.keySet()) {
            List<Account> dealersToUpdate = dealerMapByOwner.get(ownerId);
            for (Account dealer : dealersToUpdate) {
                dealer.OwnerId = ownerId;
            }
            update dealersToUpdate;
        }

        // Update leads owner by owner
        for (Id ownerId : leadMapByOwner.keySet()) {
            List<Lead__c> leadsToUpdate = leadMapByOwner.get(ownerId);
            for (Lead__c lead : leadsToUpdate) {
                lead.OwnerId = ownerId;
            }
            update leadsToUpdate;
        }
    }
}