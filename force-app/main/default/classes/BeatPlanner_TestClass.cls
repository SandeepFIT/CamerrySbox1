@IsTest(SeeAllData=true)
public class BeatPlanner_TestClass {
    static testMethod void testClass(){
        
        Profile profile = [SELECT Id FROM Profile WHERE Name='Area Sales Manager'];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@fingertip.com',
            Username = 'testuse2r@fingertip.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        
        Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;
        
        Account acc = new Account();
        acc.Customer_Code__c = '123wev';
            acc.Customer_Type__c='Modern Trade';
           acc.Price_Group__c='Distributer';
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Group__c=gp.id;
        acc.Name = 'Test';
        insert acc;
        
        Account acc1 = new Account();
        acc1.Customer_Code__c = '123wev22';
            acc1.Customer_Type__c='Modern Trade';
           acc1.Price_Group__c='Distributer';
        acc1.Customer_Preference__c='Ice Cream';
        acc1.Customer_Group__c=gp.id;
        acc1.Name = 'Test22';
        insert acc1;
        
        Account acc11 = new Account();
        acc11.Customer_Code__c = '123w11ev22';
            acc11.Customer_Type__c='Modern Trade';
           acc11.Price_Group__c='Distributer';
        acc11.Customer_Preference__c='Ice Cream';
        acc11.Customer_Group__c=gp.id;
        acc11.Name = 'Te22st';
        insert acc11;
        
        
        Beat__c beat = new Beat__c();
        //beat.lead__c = vis.Id;
        beat.Year__c = '2024';
        beat.Month__c = '8';
        insert beat;
        
        
        Lead__c ld = new Lead__c();
        ld.Name= 'Test22';
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        insert ld;
        
        
        Date dat = system.today() + 1 ;
        
        BeatPlanner.databox lead1 = new BeatPlanner.databox();
        List<BeatPlanner.databox> leads = new List<BeatPlanner.databox>();
        lead1.recId  = ld.ID;
        leads.add(lead1);
        
        //databox dealer = new databox();
        BeatPlanner.databox dealer = new BeatPlanner.databox();
        List<BeatPlanner.databox> dealers = new List<BeatPlanner.databox>();
        dealer.recId  = acc.ID;
        dealers.add(dealer);
        
        BeatPlanner.databox Dist = new BeatPlanner.databox();
        List<BeatPlanner.databox> Dists = new List<BeatPlanner.databox>();
        Dist.recId  = acc11.ID;
        Dists.add(Dist);
        
        BeatPlanner.databox modeOfTrade = new BeatPlanner.databox();
        List<BeatPlanner.databox> modeOfTrades = new List<BeatPlanner.databox>();
        modeOfTrade.recId  = acc1.ID;
        modeOfTrades.add(modeOfTrade);
        
        visit__c vis1 = new visit__c();
        // vis1.Lead__c = ld.ID;
        vis1.Account1__c = acc.ID;
        insert vis1;
        
        List<String> viss = new List<String>();
        viss.add(vis1.Id);
        
        BeatPlanner.getRouteList(testUser.Id);
        BeatPlanner.getScheduledVisits(beat.Id,Date.today(),acc.Id,'Dealer');
        BeatPlanner.getScheduledVisits(beat.Id,Date.today(),acc.Id,'Distributor');
        BeatPlanner.getScheduledVisits(beat.Id,Date.today(),ld.Id,'Dealer');
        BeatPlanner.createBeatPlans(beat.Id,dat,leads,dealers,Dists,modeOfTrades,viss,testUser.Id);
        BeatPlanner.getTodaysData1(beat.Id,dat,testUser.Id);
        
    }
}