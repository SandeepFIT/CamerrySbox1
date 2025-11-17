public class receiptApi_Scheduler implements Schedulable{
  public void execute(SchedulableContext sc) {
      // Format: yyyy-MM-dd
      String startDay = String.valueOf(Date.today()); 
     
        TCSIntegrationController.getReceipts(startDay,startDay);
    }
}