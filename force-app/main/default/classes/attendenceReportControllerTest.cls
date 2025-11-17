@IsTest(SeeAllData=true)
public class attendenceReportControllerTest {
    public static testmethod void samp1(){
        date dt=system.today();
        date Start_Date =Date.newInstance(dt.year(),dt.month(), 1);  
        date end_Date =Date.newInstance(dt.year(),dt.month()+1, 1);  
        String uid = UserInfo.getUserId();

		order__c ord =new order__c();    
        insert ord;
        
        Order_Item__c ordline =new Order_Item__c();
        ordline.order__c = ord.id;
        insert ordline;
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Lead',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Order',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Visit',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Attendence',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Degrowing Distributors',Start_Date,end_Date,'Test');
        attendenceReportController.getUserData(Start_Date,end_Date,uid,'Top Performers',Start_Date,end_Date,'Test');
        try {
            attendenceReportController.GetAllData();
            //attendenceReportController.getUserList();
          
        } catch (Exception e) {
            System.debug('Error during approval submission: ' + e.getMessage());
            
        }
    
    }
    public static testmethod void samp2(){
        date dt=system.today();
        date Start_Date =Date.newInstance(dt.year(),dt.month(), 1);  
        date end_Date =Date.newInstance(dt.year(),dt.month()+1, 1);  
        String uid = UserInfo.getUserId();
        
        order__c ord =new order__c();    
        insert ord;
        
        Order_Item__c ordline =new Order_Item__c();
        ordline.order__c = ord.id;
        insert ordline;
     
        try {
            
            attendenceReportController.getUserData(Start_Date,end_Date,uid,'Target Vs Actual',Start_Date,end_Date,'Test');
        } catch (Exception e) {
            System.debug('Error during approval submission: ' + e.getMessage());
            
        }
        
    }
}