public class FutureSchedulerQueueable implements Queueable, Database.AllowsCallouts {
    private List<String> params;
//Exported To GL
//Reverted
    public FutureSchedulerQueueable(List<String> params) {
        this.params = params;
    }

    public void execute(QueueableContext context) {
        Date today = Date.today();
        DateTime dt = DateTime.newInstance(today.year(), today.month(), today.day()); 
        String formattedDate = dt.format('dd-MM-yyyy'); 
        List<String> status = new List<String>{'Exported To GL','Reverted'};
        for (String st : status) {
            for (String param : params) {
                TCSIntegrationController.getInvoiceMaster(param,formattedDate,formattedDate);
            }
        }
    }

}