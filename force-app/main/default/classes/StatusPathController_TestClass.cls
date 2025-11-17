@IsTest(SeeAllData=true)
public class StatusPathController_TestClass {
    static testMethod void testClass(){
        
        Lead__c ld = new Lead__c();
        ld.Name= 'Test';
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        insert ld;
        
        StatusPathController.getAllData(ld.id);
        StatusPathController.MarkStatusAPex(ld.id,'Working');
        StatusPathController.SaveRatingpop(null,ld.id);
        StatusPathController.SaveRatingpop('Cold',ld.id);
         StatusPathController.Savelostpop('test','Budget issue','test',ld.id);
        StatusPathController.LeadRecord(ld.id);
    }
}