@isTest
public class periodCreator_Test {
    @isTest
    public static void testMeth(){
        periodCreator.createPeriodRecords();
        date dt=system.today();     
        period__c pe= new period__c();
        pe.section__c='Monthly';
        pe.Start_Date__c=Date.newInstance(2021,03, 1);  
        pe.end_Date__c=Date.newInstance(2021,03, 31);  
        insert pe;
  
        pe.Start_Date__c=Date.newInstance(2022,05, 1);  
        pe.end_Date__c=Date.newInstance(2022,05, 31);  
        update pe;
    }
}