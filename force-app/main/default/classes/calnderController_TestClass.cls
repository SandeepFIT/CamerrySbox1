@IsTest(SeeAllData=true)
public class calnderController_TestClass {
    static testMethod void testClass(){
         Beat__c beat = new Beat__c();
        //beat.lead__c = vis.Id;
        beat.Year__c = '2024';
        beat.Month__c = '6';
        insert beat;
        
        Day__c day = new Day__c();
        day.Date__c = system.today();
        day.Beat__c = beat.Id;
        insert day;
        
        list<Visit__c> vislist =new list<Visit__c>();
        Visit__c vis=new Visit__c();
        vis.Status__c='Planned';
        vis.Day__c=day.id;
        insert vis;
        vislist.add(vis);
        
        date newDate = system.today();
        calnderController.getApprovalStatus(beat.id,newDate);
         calnderController.saveSwapedVisits(vislist,day.id);
        calnderController.deleteVisit(vis.id);
        calnderController.getvisitList(beat.id);
        calnderController.getdayvisitList(day.id);
        calnderController.saveVisitsMissed(day.id);
        calnderController.deleteVisit(vis.id);
        calnderController.getVisits(system.today(),beat.Id);
    }
}