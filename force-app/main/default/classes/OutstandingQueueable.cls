public class OutstandingQueueable implements Queueable {
    private List<string> accIds;

    // Constructor to accept the list of IDs
    public OutstandingQueueable(List<string> accIds) {
        this.accIds = accIds;
    }

    public void execute(QueueableContext context) {
        if (accIds != null && !accIds.isEmpty()) {
            Database.executeBatch(new OutstandingBulkBatch(accIds), 5);
        } else {
            System.debug('No Account IDs to process.');
        }
    }
}