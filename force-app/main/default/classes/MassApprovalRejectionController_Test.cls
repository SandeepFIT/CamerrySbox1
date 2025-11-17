@isTest
public class MassApprovalRejectionController_Test {
    @isTest
    public static void testMeth(){
        
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Area Sales Officer' LIMIT 1];
        Profile testProfile1 = [SELECT Id FROM Profile WHERE Name = 'Area Sales Manager' LIMIT 1];
         Profile testProfile2 = [SELECT Id FROM Profile WHERE Name = 'Director' LIMIT 1];	
        
        User newUser1 = new User();
        newUser1.FirstName = 'Test1';
        newUser1.LastName = 'User0051';
        newUser1.Email = 'testuser1@example.com';
        newUser1.Username = 'testus04214@example.com';
        newUser1.Alias = 'tuser';
        newUser1.CommunityNickname = 'testus1er';
        newUser1.TimeZoneSidKey = 'America/Los_Angeles';
        newUser1.LocaleSidKey = 'en_US';
        newUser1.EmailEncodingKey = 'UTF-8';
        newUser1.ProfileId = testProfile.Id; 
        newUser1.LanguageLocaleKey = 'en_US';
      
        insert newUser1;
        
          
        User newUser11 = new User();
        newUser11.FirstName = 'Tes11t1';
        newUser11.LastName = 'User001151';
        newUser11.Email = 'testuser111@example.com';
        newUser11.Username = 'testus04214111@example.com';
        newUser11.Alias = 'tuse11r';
        newUser11.CommunityNickname = 'testu11s1er';
        newUser11.TimeZoneSidKey = 'America/Los_Angeles';
        newUser11.LocaleSidKey = 'en_US';
        newUser11.EmailEncodingKey = 'UTF-8';
        newUser11.ProfileId = testProfile2.Id; 
        newUser11.LanguageLocaleKey = 'en_US';
      
        insert newUser11;
        
        User newUser2 = new User();
        newUser2.FirstName = 'Test2';
        newUser2.LastName = 'User0052';
        newUser2.Email = 'testuser2@example.com';
        newUser2.Username = 'testus04224@example.com';
        newUser2.Alias = 'tuse2r';
        newUser2.CommunityNickname = 'test2user';
        newUser2.TimeZoneSidKey = 'America/Los_Angeles';
        newUser2.LocaleSidKey = 'en_US';
        newUser2.EmailEncodingKey = 'UTF-8';
        newUser2.ProfileId = testProfile1.Id; 
        newUser2.LanguageLocaleKey = 'en_US';
        newUser2.ManagerId = newUser1.Id;
      
        insert newUser2;
        
        User newUser = new User();
        newUser.FirstName = 'Test';
        newUser.LastName = 'User005';
        newUser.Email = 'testuser@example.com';
        newUser.Username = 'testus0424@example.com';
        newUser.Alias = 'tuser';
        newUser.CommunityNickname = 'testuser';
        newUser.TimeZoneSidKey = 'America/Los_Angeles';
        newUser.LocaleSidKey = 'en_US';
        newUser.EmailEncodingKey = 'UTF-8';
        newUser.ProfileId = testProfile.Id; 
        newUser.LanguageLocaleKey = 'en_US';
        newUser.ManagerId = newUser1.Id;
      
        insert newUser;
        
        Account acc= new Account();
        acc.Name='Test Account';
		acc.Customer_Code__c='test123';
        acc.Email__c='sample@asd.com';
        acc.State__c='Goa';
        acc.Customer_Type__c='Dealer';
        acc.District1__c='South Goa';
        insert acc;
        
       // string recCon =[select id, name from  recordtype where name='DefaultRecordType' and sobjecttype='lead__c'].id;
  
   
   
        
            
        Lead__c ld = new Lead__c();
        ld.Name= 'Test';
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        insert ld;
        
        Lead__c ld1=new Lead__c();
        ld1.Name= 'Test';
        ld1.Lead_Type__c='Distributor';
        ld1.Price_Group__c='Distributer';
        ld1.Approval_Status__c='Admin Approved';
        insert ld1;
        
        Expense__c ee= new  Expense__c();
        ee.Expense_Date__c= system.today();
        ee.ownerId=UserInfo.getUserId();
        insert ee;
        Beat__c beat = new Beat__c();
        //beat.lead__c = vis.Id;
        beat.Year__c = '2024';
        beat.Approval_Status__c='Not Submitted';
        beat.Month__c = '5';
        insert beat;
        approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();     
        req.setComments('Submitting record for approval.');
        req.setNextApproverIds(new Id[] {UserInfo.getUserId()});	
        req.setObjectId(beat.id);
        req.setSubmitterId(UserInfo.getUserId());
        approval.ProcessResult result = Approval.process(req);
        
        approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();     
        req1.setComments('Submitting record for approval.');
        req1.setNextApproverIds(new Id[] {UserInfo.getUserId()});	
        req1.setObjectId(ld1.id);
        req1.setSubmitterId(UserInfo.getUserId());
        approval.ProcessResult result1 = Approval.process(req1);
        
        system.runAs(newUser){
            string relate='Lead__c';
            string usr=userinfo.getuserid();
            date sDate=system.today();
            MassApprovalRejectionController.getDetailss(relate, usr, sDate,null,null,null,null,null,null);
        }
        date sDate11=system.today();
        date todayval  =  Date.newInstance(sDate11.year(),sDate11.month(),1);
        date todayval2 = Date.newInstance(sDate11.year(),sDate11.month(),21);
        string relate11='Beat__c';
        string usr11=userinfo.getuserid();
      
        MassApprovalRejectionController.getDetailss(relate11, usr11, sDate11,null,null,todayval,todayval2,null,null);
        
        
        date sDate111=system.today();
        date todayval21  =  Date.newInstance(sDate111.year(),sDate111.month(),1);
        date todayval22 = Date.newInstance(sDate111.year(),sDate111.month(),31);
        string relate111='Expense__c';
        string usr111=userinfo.getuserid();
        
        MassApprovalRejectionController.getDetailss(relate111, usr11, sDate11,todayval21,todayval22,null,null,null,null);
        
        string relate1='Lead__c';
        string usr1='';
        date sDate1=system.today();
        MassApprovalRejectionController.getDetailss(relate1, usr1, sDate1,null,null,null,null,null,null);
        
        string relate2='Lead__c';
        string usr2=userinfo.getuserid();
        date sDate2=null;
        MassApprovalRejectionController.getDetailss(relate2, usr2, sDate2,null,null,null,null,null,null);
        
        string relate3='';
        string usr3=userinfo.getuserid();
        date sDate3=system.today();
        MassApprovalRejectionController.getDetailss(relate3, usr3, sDate3,null,null,null,null,null,null);
        
        string relate4='Lead__c';
        string usr4='';
        date sDate4=null;
        MassApprovalRejectionController.getDetailss(relate4, usr4, sDate4,null,null,null,null,null,null);
        
        string relate5='';
        string usr5='';
        date sDate5=system.today();
        MassApprovalRejectionController.getDetailss(relate5, usr5, sDate5,null,null,null,null,null,null);
        
        string relate6='';
        string usr6=userinfo.getuserid();
        date sDate6=null;
        MassApprovalRejectionController.getDetailss(relate6, usr6, sDate6,null,null,null,null,null,null);
        
        string relate7='';
        string usr7='';
        date sDate7=null;
        MassApprovalRejectionController.getDetailss(relate7, usr7, sDate7,null,null,null,null,null,null);
        
        string reason='test comment';
        string app='Approve'; 
        List<String> lstWorkItemIds=new List<string>{'test'};   
            MassApprovalRejectionController.processRecords(lstWorkItemIds,app,reason);
        
        MassApprovalRejectionController.getUserList();
        MassApprovalRejectionController.getSubmittedRecords();
        MassApprovalRejectionController.getObjectName(ld1.id);
        //MassApprovalRejectionController.testmeth();
    } 
}