public class FutureInvoiceScheduler implements Schedulable, Database.Stateful  {
    
    private String site;
    private String tm1;
    private String tm2;
    
    
    // Constructor to initialize the parameters
    public FutureInvoiceScheduler(String site,String tm1,String tm2) {
        this.site = site;
        this.tm1 = tm1;
        this.tm2 = tm2;
        
    }
    public void execute(SchedulableContext sc) {
        	
       // DateTime userTime = DateTime.now().addSeconds(UserInfo.getTimeZone().getOffset(DateTime.now()) / 1000);
       // System.debug('User Timezone: ' + userTime);
        
        //Date dtoday = userTime.Date();
        Date dtoday =date.today();
         DateTime dt = DateTime.newInstance(dtoday.year(), dtoday.month(), dtoday.day()); 
        String formattedDate = dt.format('yyyy-MM-dd'); 
        String formattedDates = formattedDate+'T'+tm1+':00:00Z';
        String formattedDatep = formattedDate+'T'+tm2+':00:00Z';

        
      /*  if(tm2=='00' || tm2=='24' || tm2=='23'){	
           date today1= dtoday.addDays(-1);
           DateTime dt1 = DateTime.newInstance(today1.year(), today1.month(), today1.day()); 
           String formattedDate1 = dt1.format('yyyy-MM-dd'); 
            formattedDates = formattedDate1+'T'+tm1+':00:00Z';
            formattedDatep = formattedDate1+'T'+tm2+':00Z';
        }
        
        */
        
        
        TCSIntegrationController.getInvoiceMaster(site,formattedDates,formattedDatep,tm1,tm2);
    }
    
    
    
    public static void InvoicescheduleJobs(string site, String tm1,String tm2, string cronExpression) {
      string timeString=' Time:'+tm1+':'+tm2;
        
        //    List<String> status = new List<String>{'Exported To GL','Reverted'};     
        
        FutureInvoiceScheduler jobScheduler = new FutureInvoiceScheduler(site,tm1,tm2);     
        //  String cronExpression = '0 0 17 * * ?';
        String jobId = System.schedule('InvoiceSchedule-'+timeString+' -site:'+site, cronExpression, jobScheduler);
        
    }
    /*String cronExp4 = '0 11 13 * * ?';
FutureInvoiceScheduler.InvoicescheduleJobs('MEFI  Knr','Exported To GL','5pm',cronExp4);
*/
}