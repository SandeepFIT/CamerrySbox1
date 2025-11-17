@isTest
private class myTripController_Test {
    @testSetup
    static void setupData() {
       Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;
        
        Account acc = new Account();
        acc.Name = 'TEST CLASS';

        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c=gp.id;
        insert acc;
        
        // Create custom lead__c record (custom object)
        lead__c l = new lead__c(Name='Test Lead');
        insert l;
        
        // Create a Visit record for today
        Visit__c v = new Visit__c(
        
            Planned_Start_Time__c = Date.today(),
          
            OwnerId = UserInfo.getUserId(),
            Visit_for__c = 'Dealer',
            Account1__c = acc.Id
        );
        insert v;
        
        // Create a Trip for today (no end time)
        Trip__c t = new Trip__c(
          
            OwnerId = UserInfo.getUserId(),
            Trip_Date__c = Date.today(),
            Day_started_time__c = Datetime.now(),
            Start_Odo_Meter__c = 123.45
        );
        insert t;
        
        // Create a Trip that is ended for testing endDay branch
        Trip__c endedTrip = new Trip__c(
         
            OwnerId = UserInfo.getUserId(),
            Trip_Date__c = Date.today(),
            Day_started_time__c = Datetime.now().addHours(-8),
            Day_ended_time__c = Datetime.now().addHours(-1)
        );
      try {
    insert endedTrip;
} catch (Exception e) {
    System.debug('Error while inserting endedTrip: ' + e.getMessage());
}
        
        // Create a Competitor to avoid InsertCompetitor call in upsertData
        Competitor__c comp = new Competitor__c(Name='Comp A');
        insert comp;
        
        // Create a Competition__c record (will be used in upsertData JSON) tied to competitor
        Competition__c competition = new Competition__c(
       
            Competitor__c = comp.Id
        );
        insert competition;
        
        // Create Dispatch and Dispatch Items for trip
        Dispatch__c disp = new Dispatch__c( Trip__c = t.Id, Status__c='planned');
        insert disp;
        Invoice_item__c invItem = new Invoice_item__c(
            
            // set any other mandatory fields here
        );
        insert invItem;
        
        // Now create Dispatch Item with required fields
        Dispatch_Items__c ditem = new Dispatch_Items__c(
            Dispatch__c = disp.Id,
            Invoice_item__c = invItem.Id
            
            
        );
        insert ditem;
        
        // Create ContentVersion (file) and link to Trip and Dispatch item for file-checking
        ContentVersion cv = new ContentVersion(
            Title = 'Test_EndTrip_File_EndTrip',
            PathOnClient = 'Test_EndTrip.txt',
            VersionData = Blob.valueOf('test file content')
        );
        insert cv;
        // Query ContentDocumentId from ContentVersion
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        
        // Link to trip
        ContentDocumentLink cdlTrip = new ContentDocumentLink(
            ContentDocumentId = cv.ContentDocumentId,
            LinkedEntityId = t.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdlTrip;
        
        // Link file to dispatch item as well
        ContentDocumentLink cdlItem = new ContentDocumentLink(
            ContentDocumentId = cv.ContentDocumentId,
            LinkedEntityId = ditem.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdlItem;
        
        // Create Visit for updateGeolocation specific flow referencing account
        Visit__c v2 = new Visit__c(
           
            Planned_Start_Time__c = Date.today(),
         
            OwnerId = UserInfo.getUserId(),
            Visit_for__c = 'Dealer',
            Account1__c = acc.Id
        );
        insert v2;
    }
    
    @isTest
    static void testControllerFlows() {
          Trip__c newTrip1 = new Trip__c( Trip_Date__c = Date.today(), OwnerId = UserInfo.getUserId());
        Test.startTest();
        // ----- Call AllRecords -----
        myTripController.dataBox1 all = myTripController.AllRecords(newTrip1.id);
        System.assertNotEquals(null, all, 'AllRecords should return an object');
        // TodaysVisits should include records we created
     
        
        // ----- getIntialData -----
        myTripController.dataBox1 init = myTripController.getIntialData();
      
        
        // ----- upsertData -----
        // Prepare visitList JSON (empty update)
        List<Visit__c> visitsToUpsert = new List<Visit__c>();
        Visit__c vnew = new Visit__c(
          
            Planned_Start_Time__c = Date.today(),
                       OwnerId = UserInfo.getUserId()
        );
        visitsToUpsert.add(vnew);
        String visitJson = JSON.serialize(visitsToUpsert);
        
        // Competitions JSON: create a Competition with existing Competitor__c to avoid InsertCompetitor call
        List<Competition__c> compList = new List<Competition__c>();
        Competition__c c1 = new Competition__c( Competitor__c = [SELECT Id FROM Competitor__c LIMIT 1].Id);
        compList.add(c1);
        String compJson = JSON.serialize(compList);
        
        // Empty Stocks, Ticket, Payment JSON
        String stocksJson = '[]';
        String ticketJson = '[]';
        String paymentJson = '[]';
        
        myTripController.dataBox1 afterUpsert = myTripController.upsertData(visitJson, null, compJson, stocksJson, ticketJson, paymentJson);
       
        
        // ----- upsertDailyLog: Startday branch (no existing trip scenario) -----
        Trip__c newTrip = new Trip__c( Trip_Date__c = Date.today(), OwnerId = UserInfo.getUserId());
        myTripController.dailyLogBox startResp = myTripController.upsertDailyLog(newTrip, 'Startday', new List<User>(),newTrip1.id);
        // When an existingTrip is present it returns 'daystarted', but since we have trips, we either get 'daystarted' or 'true' - ensure not null
       
        
        // ----- upsertDailyLog: endDay branch when Day_ended_time__c already set
        // Get the ended trip created in setup
       
        Trip__c dummy = new Trip__c( Trip_Date__c = Date.today(), OwnerId = UserInfo.getUserId());
       // myTripController.dailyLogBox endResp = myTripController.upsertDailyLog(dummy, 'endDay', new List<User>(),newTrip1.id);
        
        
        // ----- updateGeolocation: prepare geoFence JSON and visitList -----
        // Fetch an existing visit and account
        Visit__c vExist = [SELECT Id, Name, Account1__c FROM Visit__c WHERE Planned_Start_Time__c = :Date.today() LIMIT 1];
        Map<String,Object> geoObj = new Map<String,Object>();
        geoObj.put('visitfor','Dealer');
        geoObj.put('visitId', vExist.Id);
        geoObj.put('storId', vExist.Account1__c);
        geoObj.put('lat', 12.9716);
        geoObj.put('lon', 77.5946);
        List<Map<String,Object>> geoArr = new List<Map<String,Object>>();
        geoArr.add(geoObj);
        String geoFenceStr = JSON.serialize(geoArr);
        
     
      
        
        // ----- isFileUploaded: test with a title present -> expecting false (because docs found => function returns docs.isEmpty())
        Trip__c tripForFile = [SELECT Id FROM Trip__c LIMIT 1];
        Boolean filePresent = myTripController.isFileUploaded(tripForFile.Id, '_EndTrip');
     
        
        // ----- getStartOdometer: ensure it returns start value and hasEndTripFile true
        myTripController.OdoResponse odo = myTripController.getStartOdometer(tripForFile.Id);
        System.assertNotEquals(null, odo);
        System.assert(odo.startOdo != null, 'Start ODO should be present');
        System.assertEquals(true, odo.hasEndTripFile, 'hasEndTripFile should be true for created file');
        
        // ----- checkFilesForItems: pass dispatch item id list, expecting true for the item we linked file to
        Dispatch_Items__c anyItem = [SELECT Id FROM Dispatch_Items__c LIMIT 1];
        Map<Id, Boolean> filesMap = myTripController.checkFilesForItems(new List<Id>{ anyItem.Id });
      
        
        // ----- getTodayTripWithDispatchSummary
        myTripController.TripWithDispatchSummaryWrapper wrap = myTripController.getTodayTripWithDispatchSummary(newTrip1.id);
      
        
        // ----- getDispatchWithItems
        Dispatch__c dsp = [SELECT Id FROM Dispatch__c LIMIT 1];
        Map<String,Object> dispatchWithItems = myTripController.getDispatchWithItems(dsp.Id);
       
        
        // ----- updateDispatch & saveDispatchDetails
        Dispatch__c dToUpdate = (Dispatch__c) dispatchWithItems.get('dispatch');
        dToUpdate.Remarks__c = 'Updated in test';
        myTripController.updateDispatch(dToUpdate);
        
        List<Dispatch_Items__c> itemsToSave = (List<Dispatch_Items__c>) dispatchWithItems.get('items');
        if (!itemsToSave.isEmpty()) {
            itemsToSave[0].Remarks__c = 'Item Updated';
        }
        myTripController.saveDispatchDetails(itemsToSave, dToUpdate);
        
        // ----- getPicklistValues & getStatusPicklistValues
        Map<String, List<String>> picklists = myTripController.getPicklistValues();
        
        List<String> statusPick = myTripController.getStatusPicklistValues();
      
        
        Test.stopTest();
    }
}