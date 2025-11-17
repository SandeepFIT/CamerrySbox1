@IsTest(SeeAllData=true)
public class myVisitsControllerTest 
{
    static testMethod void testClass(){
      
        
        
        
        Daily_Log__c log =new Daily_Log__c();
        log.Day_started_time__c = system.today();
        insert log;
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
        
        Visit__c vis = new visit__C();
        vis.Account1__c = acc.Id;
        vis.Status__c = 'In Progress';
        vis.Actual_Start_Time__c = system.today();
        vis.Daily_Log__c = log.Id;
        insert vis;
        
        List<Visit__c> visitList = new List<Visit__c>();
        visitList.add(vis);
        String visitData1 = JSON.serialize(visitList);
        
        competition__c comp = new competition__c();
        insert comp;
        String compData1 = JSON.serialize(comp);
        
        Dealer_stock__c stk = new Dealer_stock__c();
        insert stk;
        String stkData1 = JSON.serialize(stk);
        List<Dealer_Stock__c> stks = new List<Dealer_Stock__c>();
        stks.add(stk);
        
        Ticket__c tick = new Ticket__c();
        insert tick;
        String tickData1 = '['+ JSON.serialize(tick) +']';
        
        Payment_follow_up__c pay = new Payment_follow_up__c();
        insert pay;
        String payData1 = '['+ JSON.serialize(pay) +']';
        
        order__c ord = new order__c();
        ord.Order_Date__c = system.today();
        ord.Visit__c = vis.Id;
        ord.Store__c = acc.Id;
        insert ord;
        
        Order_Item__c ordItms = new Order_Item__c();
        ordItms.Visit__c = vis.Id;
        ordItms.Order__c = ord.Id;
        insert ordItms;
        
        List<Order_Item__c> orderItemList = new List<Order_Item__c>();
        orderItemList.add(ordItms);
        
        Lead__c ld = new Lead__c();
        insert ld;
        
        Site__c site = new Site__c();
        insert site;
        
        Invoice__c inv = new Invoice__c();
        inv.Customer_Name__c ='Teat';
        inv.Invoice_No__c='1232';
        insert inv;
        
        Invoice_item__c invItem = new Invoice_item__c();
        invItem.Invoice__c = inv.Id;
        insert invItem;
        List<Invoice_item__c> invIntem1 = [SELECT id,name from Invoice_item__c where Invoice__c =: inv.Id];
        
        
        
        List <Competition__c> comps =new List<Competition__c>();
        comps.add(comp);
        
        PriceBook__c pric = new PriceBook__c();    
        insert pric;
        
        Inventory_Location__c loc = new Inventory_Location__c();
        loc.Master_Site__c = site.Id;
        loc.Category__c = 'Finished Good';
        loc.Name = 'test class';
        insert loc;
        
        Pricebook_item__c pricItems = new Pricebook_item__c();
        pricItems.PriceBook__c = pric.Id;
        
        String geoFenceJson1 = '[{"visitfor":"Dealer","visitId":"'+vis.Id+'","storId":"'+acc.Id+'","lat":37.7749,"lon":-122.4194}]';
        String geoFenceJson2 = '[{"visitfor":"Distributor","visitId":"'+vis.Id+'","storId":"'+acc.Id+'","lat":37.7749,"lon":-122.4194}]';
        String geoFenceJson3 = '[{"visitfor":"Lead","visitId":"'+vis.Id+'","storId":"'+ld.Id+'","lat":37.7749,"lon":-122.4194}]';
        //  String geoFenceJson1 = '[{"visitfor":"Dealer","visitId":"'+vis.Id+'","storId":"'+acc.Id+'","lat":37.7749,"lon":-122.4194}]';
        list<user> lst = new list<user>();
        
        
        
        
        
        
     
   
        myVisitsController.AllRecords();
        myVisitsController.getPicklistValuesForOtherClass('Order__c','Customer_Preference__c');
        myVisitsController.getOrderData();
        myVisitsController.getIntialData();
        myVisitsController.upsertData(visitData1,log,compData1,stkData1,tickData1,payData1); 
        //myVisitsController.upsertDailyLog(log,'Startday',lst); 
        myVisitsController.upsertDailyLog(log,'endDay',lst); 
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson1);
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson2);
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson3);
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson1);
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson2);
        myVisitsController.upsertVisits(visitData1,'checkin',geoFenceJson3);
        myVisitsController.getProductCat();
        myVisitsController.isFileUploaded(vis.Id);
        NewFeezersController.isFileUploaded(vis.Id);
        myVisitsController.upsertOrderItem(orderItemList,acc.Id,'Comments',vis.Id,site.Id,'Dealer','Ice Cream','','','',false);
        //myVisitsController.upsertInvoiceItem(invIntem1,acc.Id,vis.Id);
        myVisitsController.savePaymentFollowUp(pay);
        myVisitsController.getComplaintTypes();
        myVisitsController.saveTicket(tick);
        myVisitsController.getCompetitors();
        myVisitsController.getComplaintTypes();
        myVisitsController.saveCompetition(comps,vis.Id);
        myVisitsController.getUOM();
        myVisitsController.saveStock(stks);
        myVisitsController.getOrderLineItems(vis.Id);
        myVisitsController.getpriceBook(site.Id,'Counter Sales');
        myVisitsController.updateGeolocation(geoFenceJson1,visitData1);
        myVisitsController.updateGeolocation(geoFenceJson2,visitData1);
        myVisitsController.testMeth();
        //myVisitsController.getaddress(acc.id);
        
        myVisitsController.dataBox1 dt = new   myVisitsController.dataBox1();
        
        dt.WithCompanion = new  list<string>();
        dt.ModeOfTransport = new  list<string>();
        dt.ModeOfTransportPublic = new  list<string>();
        dt.ModeOfTransportPersonal = new  list<string>();
        dt.VehiclUsed = new list<string>();
        dt.TodayPlan = new list<string>();
        dt.InventoryLocationCode = '';
        //dt.RetId = '';
        dt.VisitType = new list<string>();
       // myVisitsController.getpriceInventoryLocation('MEFI Knr Cold Room Finished Good','Finished Good');
        
        //myVisitsController.updateGeolocation(geoFenceJson3,visitData1);
        //myVisitsController.UpsertCheckinVisits(visitData1,'checkin',geoFenceJson1,true);
        //myVisitsController.UpsertCheckinVisits(visitData1,'checkin',geoFenceJson1,false);
        //myVisitsController.UpsertCheckinVisits(visitData1,'checkin',geoFenceJson3,false);
    }
     static testMethod void testAllControllerMethods() {
        // Create test User
        User u = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1];
        System.runAs(u) {
             Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;

            // Create Account
            Account acc = new Account();
              acc.Name = 'TEST CLASS';
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c=gp.id;
            insert acc;

            // Create Lead
            Lead lead = new Lead(LastName = 'Test Lead', Company = 'Test', Status = 'Open - Not Contacted');
            insert lead;

            // Create Freezer
            Freezer_Master__c freezer = new Freezer_Master__c(
              Status__c = 'Available',
                Freezer_Type__c = 'Vertical',
                Brand__c = 'Voltas',
                Door_Type__c = 'Single Door',
                Condition__c = 'Good',
                Capacity_Litre__c = 250,
                Is_Active__c = true
            );
            insert freezer;
            QR_Code__c QR = new QR_Code__c();
              insert QR;
              QR_Code__c QR1 = new QR_Code__c();
              insert QR1;

            
            freezer.QR_Code_Lookup__c = QR.Id;
            update freezer;

            // Create Secondary Sales
            List<Secondary_Sales__c> salesList = new List<Secondary_Sales__c>();
            Integer currentMonth = Date.today().month();
            Integer lastMonth = currentMonth - 1 <= 0 ? 12 : currentMonth - 1;
            Integer secondLastMonth = currentMonth - 2 <= 0 ? 12 + (currentMonth - 2) : currentMonth - 2;

            salesList.add(new Secondary_Sales__c(Customer__c = acc.Id, Sales_Value__c = 1000, Month__c = String.valueOf(lastMonth)));
            salesList.add(new Secondary_Sales__c(Customer__c = acc.Id, Sales_Value__c = 2000, Month__c = String.valueOf(secondLastMonth)));
            insert salesList;

            Test.startTest();

            // Test getLastTwoMonthsSales
            List<Secondary_Sales__c> lastSales = myVisitsController.getLastTwoMonthsSales(acc.Id);
            System.assertNotEquals(0, lastSales.size());

            // Test saveSecondarySalesRecords
            lastSales[0].Sales_Value__c = 1500;
            myVisitsController.saveSecondarySalesRecords(lastSales);

            // Test getFreezerMasterById
            Freezer_Master__c fetchedFreezer = myVisitsController.getFreezerMasterById(QR.Id);
          

            // Test getCurrentUserDetails
            User currentUser = myVisitsController.getCurrentUserDetails();
            System.assertEquals(u.Id, currentUser.Id);

            // Test getStatusPicklistValues
            List<String> statusPicklist = myVisitsController.getStatusPicklistValues();
            System.assert(statusPicklist != null);

            // Test getFreezerHistory
            List<Freezer_Assignment_History__c> freezerHistory = myVisitsController.getFreezerHistory(acc.Id, null);
            System.assertEquals(0, freezerHistory.size());

            // Test getPicklistValues
            Map<String, List<String>> picklistMap = myVisitsController.getPicklistValues();
            System.assert(picklistMap.containsKey('Freezer_Type__c'));

            // Test updateFreezer
            myVisitsController.updateFreezer(QR1.Id, 'Vertical', 'Voltas', 'Single Door', 'Needs Repair', 300, 5, 'Model123', 'SN123', 'Updated Description', Date.today(), Date.today(), true, 'Assigned', 'Updated notes', acc.Id, null);

            // Test upsertFreezerHistoryRecords
            Freezer_Assignment_History__c history = new Freezer_Assignment_History__c(
                Freezer_Master__c = freezer.Id,
                Current_Status__c = 'Assigned',
                Assigned_By__c = u.Id,
                Remarks__c = 'Initial assignment',
                Customer__c = acc.Id
            );
            List<Freezer_Assignment_History__c> historyList = new List<Freezer_Assignment_History__c>{ history };

            List<Freezer_Assignment_History__c> returnedHistory = myVisitsController.upsertFreezerHistoryRecords(historyList, acc.Id, null);
            System.assert(returnedHistory.size() > 0);

            // Test createBrandingRequest and getBrandingRequests
            List<Branding_Request__c> brandingRequests = myVisitsController.createBrandingRequest('Test Branding', acc.Id);
            System.assert(brandingRequests.size() > 0);

            // Test getBrandingRequestAndItems
            Map<String, Object> brandingMap = myVisitsController.getBrandingRequestAndItems(brandingRequests[0].Id);
            System.assert(brandingMap.containsKey('request'));

            // Test saveBrandingItem
            Branding_Request_Item__c brandingItem = new Branding_Request_Item__c(
                Branding_Request__c = brandingRequests[0].Id,
                Description__c = 'Item 1',
                Quantity__c = 5,
                UOM__c = 'Box',
                Status__c = 'Accept',
                Amount__c = 500
            );
            myVisitsController.saveBrandingItem(new List<Branding_Request_Item__c>{ brandingItem });

            myVisitsController.getBrandingRequests(acc.Id);

            Test.stopTest();
        }
     }
    
}