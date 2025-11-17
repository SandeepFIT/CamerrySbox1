@IsTest(SeeAllData=true)
public class leadApprovalprocessApex_TestClass {

    static testMethod void testClass(){
        
        Lead__c ld = new Lead__c();
        ld.Name= 'Test'; 
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Not Submitted';
        insert ld;
        
        Freezer__c frz  = new Freezer__c();
        frz.Lead__c = ld.ID;
        insert frz;
            
        leadApprovalprocessApex.isFileUploaded(ld.Id);
        leadApprovalprocessApex.submitForApproval(ld.Id,'test');
    }
}