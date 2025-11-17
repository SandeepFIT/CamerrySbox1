@isTest
private class CreateNewBeatCmpApexControllerTest {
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
        
        
        Beat__c beat1 = new Beat__c();
        //beat.lead__c = vis.Id;
        beat1.Year__c = '2025';
        beat1.Month__c = '9';
        insert beat1;
        
        delete beat1;
        
        Lead__c ld = new Lead__c();
        ld.Name= 'Test22';
        ld.Lead_Type__c='Distributor';
        ld.Price_Group__c='Distributer';
        ld.Approval_Status__c='Admin Approved';
        insert ld;

        list<Beat_Template__c> btlist = new list<Beat_Template__c>();
        Beat_Template__c  bttemp = new Beat_Template__c();
        bttemp.Name='TEST TEMP';
        insert bttemp;
        btlist.add(bttemp);
        
        list<Beat_Item__c> btItemlist = new list<Beat_Item__c>();
        Beat_Item__c  btItem= new Beat_Item__c();
        btItem.Name='BEEAT ITEM 2';
        insert btItem;
        btItemlist.add(btItem);
        
        Template_Customer__c TC = new Template_Customer__c();
        TC.Beat_Template__c= bttemp.id;
        TC.Day__c='Monday';
        TC.Customer__c=acc11.id;
        insert TC;
        
        list<string> ids = new list<string>();
        Template_Customer__c TC2 = new Template_Customer__c();
        TC2.Beat_Template__c= bttemp.id;
        TC2.Day__c='Monday';
        TC2.Customer__c=acc11.id;
        insert TC2;
        ids.add(TC2.Id);
        
       
        daily_log__c daily = new Daily_log__c();
        
        insert daily;
        
        list<visit__c> vsList = new  list<visit__c>();
        visit__c vs = new visit__c();
        vs.Daily_Log__c=daily.id;
        insert vs;
        visit__c vs2 = new visit__c();
        vs2.Daily_Log__c=daily.id;
        insert vs2;
        visit__c vs3 = new visit__c();
        vs3.Daily_Log__c=daily.id;
        insert vs3;
        visit__c vs4 = new visit__c();
        vs4.Daily_Log__c=daily.id;
        insert vs4;
        list<String> deleteList = new  list<String>();
        deleteList.add(vs2.Id);
        vsList.add(vs);
        
        Beat_Template__c  bttemp3 = new Beat_Template__c();
        bttemp.Name='TEST TEMP';
        
        List<BeatTemplateApexController.BeatTemplateData> LeadsList = new List<BeatTemplateApexController.BeatTemplateData>(); 
        BeatTemplateApexController.BeatTemplateData Leads = new BeatTemplateApexController.BeatTemplateData();
        Leads.dayName = 'Monday';
        Leads.recId = ld.Id;
        Leads.recOwnerId=testUser.Id;
        LeadsList.add(Leads);
        
        List<BeatTemplateApexController.BeatTemplateData> DealersList = new List<BeatTemplateApexController.BeatTemplateData>(); 
        BeatTemplateApexController.BeatTemplateData Dealers = new BeatTemplateApexController.BeatTemplateData();
        Dealers.dayName = 'Monday';
        Dealers.recId = acc11.Id;
        Dealers.recOwnerId=testUser.Id;
        DealersList.add(Dealers);
        
       List<BeatTemplateApexController.BeatTemplateData> DistributorsList = new List<BeatTemplateApexController.BeatTemplateData>(); 
        BeatTemplateApexController.BeatTemplateData Distributors = new BeatTemplateApexController.BeatTemplateData();
        Distributors.dayName = 'Monday';
        Distributors.recId = acc11.Id;
        Distributors.recOwnerId=testUser.Id;
        DistributorsList.add(Distributors);
        
        
        
        List<BeatTemplateApexController.BeatTemplateData> ModrenTradeList = new List<BeatTemplateApexController.BeatTemplateData>(); 
        BeatTemplateApexController.BeatTemplateData ModrenTrade = new BeatTemplateApexController.BeatTemplateData();
        ModrenTrade.dayName = 'Monday';
        ModrenTrade.recId = acc11.Id;
        ModrenTrade.recOwnerId=testUser.Id;
        ModrenTradeList.add(ModrenTrade);
        
        
        
        CreateNewBeatCmpApexController.getAllRecords(beat.Id);
        CreateNewBeatCmpApexController.getTemplateCustomers(bttemp.Id);
        CreateNewBeatCmpApexController.checkDuplicate('3','2025',testUser.Id);
        CreateNewBeatCmpApexController.createBeatPlans(beat.Id,'3','2026',testUser.Id,btItemlist,vsList,deleteList);
        
        BeatTemplateApexController.createBeatPlans(bttemp3,LeadsList,DealersList,DistributorsList,ModrenTradeList,ids);
        BeatTemplateApexController.getTemplateData('Monday',bttemp.id);
        BeatTemplateApexController.getBeatRecords(bttemp.id);
    }
}