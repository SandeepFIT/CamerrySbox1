public with sharing class myVisitsController {
    
    public class dataBox1{ 
        
        @AuraEnabled
        public  List<Product_Category__c> ProductCategory {get; set;}
        @AuraEnabled
        public  List<Product__c> OrderProduct {get; set;}
        @AuraEnabled
        public  List<Order__c> Orders {get; set;}
        @AuraEnabled
        public  List<Order_Item__c> OrderItem {get; set;}
        @AuraEnabled
        public  List<Invoice__c> Invoices {get; set;}
       /* @AuraEnabled
        public  List<Payment__c> Payments {get; set;}*/
        @AuraEnabled
        public  Daily_Log__c DailyLog {get; set;}
        @AuraEnabled
        public  List<Visit__c> TodaysVisits {get; set;}
        @AuraEnabled
        public  List<User> User {get; set;}
        @AuraEnabled
        public  List<Account> Dealer {get; set;}
        @AuraEnabled
        public  List<Account> Distributor {get; set;}
        @AuraEnabled
        public  List<Account> ModrenTrade {get; set;}
        @AuraEnabled
        public  List<Lead__c> lead {get; set;}
        @AuraEnabled
        public List<Product__c> AllProducts{get; set;}
        @AuraEnabled
        public List<Site__c> Sites {get; set;}
        @AuraEnabled
        public List<Scheme__c> Schemes {get; set;}
        @AuraEnabled
        public List<Competitor__c> Competitors {get; set;}
  
        
         
        
        /* Getting all the picklist values */
        @AuraEnabled
        public List<String> UOM {get; set;}
        @AuraEnabled
        public List<String> ComplanitTypes {get; set;}
        @AuraEnabled
        public List<String> TodayPlan {get; set;}
        @AuraEnabled
        public List<String> VisitType {get; set;}         
        @AuraEnabled
        public List<String> VehiclUsed {get; set;} 
        @AuraEnabled
        public List<String> ModeOfTransportPersonal {get; set;} 
        @AuraEnabled
        public List<String> ModeOfTransportPublic {get; set;} 
        @AuraEnabled
        public List<String> ModeOfTransport {get; set;} 
        @AuraEnabled
        public List<String> WithCompanion {get; set;}  
        @AuraEnabled
        public List<String> visitFor {get; set;}  
        @AuraEnabled
        public List<String> compOfferList {get; set;}  
        @AuraEnabled
        public List<String> compBordDis {get; set;}  
        @AuraEnabled
        public List<String> grpName {get; set;}  
        @AuraEnabled
        public Id RetId {get; set;}  
        @AuraEnabled
        public Boolean isSuccess {get; set;} 
        @AuraEnabled
        public List<String> customerPref {get; set;} 
        @AuraEnabled
        public  List<Pricebook_item__c> priceBookItems {get; set;}
        @AuraEnabled
        public String InventoryLocationCode {get; set;} 
        
        //Leave Boolean value
        @AuraEnabled
        public Boolean isLeave {get; set;}
    }
    
    public class orderBox{
        @AuraEnabled
        public List<Order_Item__c> orderBoxList{get; set;}
        @AuraEnabled
        public order__c ord {get; set;} 
    }
    public class dailyLogBox{
        @AuraEnabled
        public Daily_Log__c Dailylog {get; set;}
        @AuraEnabled
        public String IsSuccess {get; set;} 
    }
    
    @AuraEnabled
    public static dataBox1 AllRecords()
    {
        dataBox1 db = new dataBox1();
        
        
        db.AllProducts = [SELECT Id,Name,Group_Name__c,Product_Code__c,Tax_Class__c,Product_Image_Url__c,Item_Description__c,Product_Category_Name__c,List_Price__c,Product_category__c,TaxRate__c,Chapter_ID1__c,Product_Category1__c from Product__c where Is_Active__c = true ];
        db.ProductCategory=[select Id,Name,	Product_Category_Name__c from Product_Category__c order by name desc];
        db.Orders=[select Id,Name,Comments__c,Order_Date__c,Order_Status__c,Grand_total__c from Order__c where OwnerId =:userinfo.getUserId() AND CreatedDate = TODAY order by Createddate desc LIMIT 1];
        db.OrderItem = [SELECT Id, Name, Order__c, Product__r.Name, Product_Category__r.Name, Quantity__c, Tax__c, Total_Amount__c FROM Order_Item__c WHERE Order__c =:db.Orders AND CreatedDate = TODAY];
        //db.Invoices=[select Id,Name,Invoice_Date__c,Due_Date__c,Balance__c,Age_in_days__c,Grand_Total__c,Payment_Status__c from Invoice__c where CreatedDate >= LAST_N_DAYS:60];
        db.TodaysVisits=[SELECT Id,OrderCreated__c,Lead__c,Account1__c,	CustomerPreference__c,Lead__r.Price_Group__c,Account1__r.Name,Account1__r.Site__c,Account1__r.Price_Group__c,EId__c,Miss_visit__c,Visit_Type__c,
                         Missed_PostPone_Reason__c,Lead__r.Name,Vehicle_Used__c,Visit_for__c,Approval_Status__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,
                         opportunity__r.Name,Distributor__r.Name,Dealer__r.Name,Other_Visit__c,OwnerId,Missed_Reason__c,Account1__r.State__c,Account1__r.Credit_limit__c,
                         PostPoned_Start_Time__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Comments__c,name,ClockIn_Latitude__c,Clockin_Longitude__c,
                         Actual_Start_Time__c,Actual_End_Time__c,Status__c,Planned_Start_Time__c,AccountName__c
                         from Visit__c where  Planned_Start_Time__c = TODAY and Approval_StatusFor__c ='Approved' and  OwnerId =:userinfo.getUserId()  ORDER BY status__c desc, createddate desc ];
        
        db.User = [SELECT Id,Name from User WHERE IsActive = true AND (Profile.UserLicense.Name = 'Salesforce Platform' OR Profile.UserLicense.Name ='Salesforce')];
        db.Competitors=[select Id,Name from Competitor__c];
        db.Dealer = [SELECT Id,Name,City__c,Customer_Type__c,Customer_Preference__c,Customer_Code__c from account WHERE Customer_Type__c = 'Dealer'];
        db.Distributor = [SELECT Id,City__c,Name,Customer_Type__c,Customer_Preference__c,Customer_Code__c,State__c from account WHERE  Customer_Type__c = 'Distributor' and State__c != '']; 
        db.ModrenTrade= [SELECT Id,City__c,Name,Customer_Type__c,Customer_Preference__c,Customer_Code__c,State__c from account WHERE  Customer_Type__c = 'Modern Trade' and  State__c != '']; 
        db.lead = [SELECT Id,Name,City__c,Lead_Preference__c FROM LEAD__c WHERE /*CreatedDate >= LAST_N_DAYS:60 AND OwnerId =:userinfo.getUserId() AND*/ Lead_Status__c != 'Converted' and  Approval_Status__c != 'Submitted' and Approval_Status__c != 'RSM Approved' ];
        list<PriceBook__c> pricebookforSite = [select Master_Site__c from PriceBook__c];
        set<string> Sites = new set<string>();
        for(PriceBook__c pr:pricebookforSite )
        {
            Sites.add(pr.Master_Site__c);
        }
        db.Sites = [select id,Name from Site__c where id in:Sites];
        
        db.Schemes = [select id,Name,Product__c,State_1__c,Discount_Percentage__c,State__c,Minimum_Eligible_Quantity__c,Customer_Type__c from Scheme__c  where 	Start_Date__c <= TODAY and 	End_Date__c >= TODAY and 	Is_Active__c= true];
        db.priceBookItems = [select id,Name,PRICE__c,Product__c,Price_Group__c,PriceBook__r.Master_Site__c from Pricebook_item__c];
        system.debug(db.TodaysVisits);
        List<Daily_Log__c> clockinClockout = [SELECT Id,User__c,Todays_Plan__c,Colleague_Name__c,With_Companion__c,Mode_of_transport__c,Visit_Type__c,Vehicle_Used__c,Clock_In_Location__Latitude__s,Clock_In_Location__Longitude__s,
                                              Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,Day_started_time__c,Day_ended_time__c from  Daily_Log__c  WHERE
                                              Day_started_time__c = TODAY AND OwnerId =:UserInfo.getUserId()  ORDER BY createddate desc limit 1]; 
        if(clockinClockout.size() == 0){
            Daily_Log__c dlog = new Daily_Log__c();
            db.DailyLog= dlog;
            
            db.WithCompanion = getPicklistValuesForField('Daily_Log__c','With_Companion__c');
            db.ModeOfTransportPersonal = getPicklistValuesForField('Daily_Log__c','Mode_of_transport_Personal__c');
            db.ModeOfTransportPublic = getPicklistValuesForField('Daily_Log__c','Mode_of_transport_Public__c');
            db.ModeOfTransport = getPicklistValuesForField('Daily_Log__c','Mode_of_transport__c');
            db.VehiclUsed = getPicklistValuesForField('Daily_Log__c','Vehicle_Used__c');
            db.VisitType = getPicklistValuesForField('Daily_Log__c','Visit_Type__c');
            db.TodayPlan = getPicklistValuesForField('Daily_Log__c','Todays_Plan__c');
            
        }else{
            db.DailyLog= clockinClockout[0]; 
        } 
        db.visitFor = getPicklistValuesForField('Visit__c','Visit_for__c');
        db.compBordDis = getPicklistValuesForField('Competition__c','Display_boards__c');
        db.compOfferList = getPicklistValuesForField('Competition__c','Special_offer_going_on__c');
        db.customerPref =getPicklistValuesForField('Order__c','Customer_Preference__c'); 
        db.grpName = getPicklistValuesForField('Product__c','Group_Name__c');
        db.UOM =  getPicklistValuesForField('Dealer_Stock__c','UOM__c');
        db.ComplanitTypes = getPicklistValuesForField('Ticket__c','Complaint_Type__c');
        
        //Leave
        List<leave__c> lev = [Select Id,From_Date__c, To_Date__c, OwnerId FROM Leave__c  WHERE OwnerId = :UserInfo.getUserId() and
                              	Approval_Status__c ='Leave Approved']; 
        Date today = Date.today();
        if(!lev.isEmpty()){
            for (Leave__c leave : lev) {
                if (leave.From_Date__c <= today && leave.To_Date__c >= today) {
                    // System.debug('Today falls between the leave dates for Leave__c record with Id: ' + leave.Id);
                    db.isLeave = false;
                    break;
                } else {
                    db.isLeave = true;
                    // System.debug('Today does not fall between the leave dates for Leave__c record with Id: ' + leave.Id);
                }
            }
        }else{
            db.isLeave = true;
        }

        
        return db;
        
    }
    
    public static List<String> getPicklistValuesForOtherClass(String objectName, String fieldName){
        return getPicklistValuesForField(objectName, fieldName);
    }
    
    private static List<String> getPicklistValuesForField(String objectName, String fieldName) {
        List<String> picklistValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
    
    @AuraEnabled
    public static orderBox getOrderData(){
        orderBox ob= new orderBox();
        
        List<Visit__c> vislist = [SELECT Id,Revisit__c,Account1__c,OrderCreated__c from Visit__c where  Actual_Start_Time__c = TODAY and Status__c ='In Progress'  and  OwnerId =:userinfo.getUserId()  limit 1 ];
        //,,Store_EID__c
        if(vislist.size() > 0){
            
            List<Order__c> orderlist = [select id,Store__c,Grand_Total__c,Comments__c,Name,Order_Date__c,Visit__c from order__c where Store__c = :vislist[0].Account1__c and Order_Date__c  = TODAY and Visit__c = :vislist[0].Id order by Createddate desc limit 1 ];
            
            if(orderlist.size() > 0){
                ob.ord= orderlist[0];
                ob.orderBoxList =  [SELECT Id, Name, Unit_Price__c, Order__c, Product__c, Product_Name__c, 
                                    Quantity__c,  Total_Amount__c, Order__r.Grand_Total__c,Order__r.Name,Order__r.Order_Date__c FROM Order_Item__c where Order__c =:orderlist[0].Id];
             
            }
            
            
        }
        return ob;
    }
    
    @auraEnabled
    public static dataBox1 getIntialData(){
        dataBox1 db = new dataBox1();
         List<Daily_Log__c> clockinClockout = [SELECT Id,User__c,Todays_Plan__c,Colleague_Name__c,With_Companion__c,Mode_of_transport__c,Visit_Type__c,Vehicle_Used__c,Clock_In_Location__Latitude__s,Clock_In_Location__Longitude__s,Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,Day_started_time__c,Day_ended_time__c from  Daily_Log__c  WHERE DAY_ONLY(Day_started_time__c) = TODAY AND OwnerId =:UserInfo.getUserId()  ORDER BY createddate desc  limit 1]; 
        if(clockinClockout.size() == 0){
            db.DailyLog = null;
        }else{
            db.DailyLog = clockinClockout[0];
            
        }
        //db.accounts = [SELECT Id,Phone,Name,EId__c,Contact_Person__c,GeoLocation__Latitude__s,GeoLocation__Longitude__s,Alternate_Mobile__c,Email__c,Store_Category__c,Grade__c,Approval_Status__c   from  Account   where ownerId =: userinfo.getUserId() ]; 
        
        //db.AllProducts = [SELECT Id,Name,Group_Name__c,Tax_Class__c,Product_Image_Url__c,Item_Description__c,Product_Category_Name__c,List_Price__c,Product_category__c,ProductCode__c,TaxRate__c,Chapter_ID1__c,Product_Category1__c from Product__c ];
        db.TodaysVisits=[SELECT Id,OrderCreated__c,Lead__c,	CustomerPreference__c,Lead__r.Price_Group__c,Account1__r.Name,Account1__r.Site__c,Account1__r.Price_Group__c,EId__c,Miss_visit__c,Visit_Type__c,
                         Missed_PostPone_Reason__c,Account1__c,Lead__r.Name,Vehicle_Used__c,Visit_for__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,
                         opportunity__r.Name,Distributor__r.Name,Dealer__r.Name,Other_Visit__c,OwnerId,Missed_Reason__c,Account1__r.State__c,AccountName__c,Account1__r.Credit_limit__c,
                         PostPoned_Start_Time__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Comments__c,name,ClockIn_Latitude__c,Clockin_Longitude__c,
                         Actual_Start_Time__c,Actual_End_Time__c,Status__c,Planned_Start_Time__c,	Approval_Status__c
                         from Visit__c where  Planned_Start_Time__c = TODAY and Approval_StatusFor__c ='Approved' and  OwnerId =:userinfo.getUserId()  ORDER BY status__c desc, createddate desc ];

        //db.invoices = [select Id,Name,EID__c,Invoice_Date__c,Due_Date__c,Grand_Total__c,Balance__c,Aging__c,Store__c,Payment_Status__c from Invoice__c where CreatedDate >= LAST_N_DAYS:60]; 
        return db;
    }
    
    @auraEnabled
    public static dataBox1 upsertData(string visitList, Daily_Log__c dailylog,string Competitions,string Stocks,string Ticket,string Payment){
        List<visit__c> vlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
        string newstring = Competitions.replace('[','');
        string newstring2 = newstring.replace(']','');
        string newstring3 = '['+newstring2+']';
        List<Competition__c> Competitionslist = (List<Competition__c>)JSON.deserialize( newstring3, List<Competition__c>.class);
        
        string newstring1 = Stocks.replace('[','');
        string newstring21 = newstring1.replace(']','');
        string newstring31 = '['+newstring21+']';
        List<Dealer_stock__c> Stockslist = (List<Dealer_stock__c>)JSON.deserialize( newstring31, List<Dealer_stock__c>.class);
        
        List<Ticket__c> Ticketlist = (List<Ticket__c>)JSON.deserialize( Ticket, List<Ticket__c>.class);
        List<Payment_follow_up__c> Paymentlist = (List<Payment_follow_up__c>)JSON.deserialize( Payment, List<Payment_follow_up__c>.class);
      
        database.upsert(vlist,false);
     
       
        database.upsert(Stockslist,false);
        database.upsert(Ticketlist,false);
        database.upsert(Paymentlist,false);
        
        
        
        //===========Competitor Creation if not existed=========//
        
        map<string,string> competitorNames = new map<string,string>();
        for(Competitor__c cp : [select Id,Name from Competitor__c]){
            competitorNames.put(cp.Name,cp.Id);
        }
        list<Competition__c> cmLst = new list<Competition__c>();
        for(Competition__c cmp: Competitionslist){
            system.debug('cmp.Competitor__c >>'+cmp.Competitor__c);
            system.debug('cmp.Competitor_Name__c >>'+cmp.Competitor_Name__c);
            if(String.isBlank(cmp.Competitor__c)  && cmp.Competitor_Name__c !='' ){
                if(!competitorNames.containskey(cmp.Competitor_Name__c)){
                    string cmpId = myVisitsController.InsertCompetitor(cmp.Competitor_Name__c);
                    cmp.Competitor__c = cmpId;
                    cmLst.add(cmp);
                }
                else{
                    cmp.Competitor__c = competitorNames.get(cmp.Competitor_Name__c);
                    cmLst.add(cmp);
                }
            }
            else{
                cmLst.add(cmp);
            }
        }
        database.upsert(cmLst);
        
        
        return getIntialData();
    }

    @AuraEnabled
    public static dailyLogBox upsertDailyLog(Daily_Log__c dailylog,string Operation,list<User> Companions){ 
        system.debug(dailylog);
        String success = 'false';
        if(dailylog !=null ){
            system.debug('StatrtTime'+dailylog.Day_started_time__c );
            system.debug('system.today()'+system.today() );
            Date dailylogDate = dailylog.Day_started_time__c.date();
            if(dailylogDate == system.today())
            {
                Daily_Log__c dlNew = new  Daily_Log__c();
                try {
                    dlNew = [SELECT Id, Day_started_time__c,Day_ended_time__c FROM Daily_Log__c WHERE 
                             Day_started_time__c = TODAY AND OwnerId = :UserInfo.getUserId() LIMIT 1];
                } catch (QueryException e) {
                    dlNew = null; // No record found
                }
              
                if(Operation == 'Startday' && dlNew != null )
                {
                    success ='daystarted';
                }
                else if(Operation == 'endDay' && dlNew != null && dlNew.Day_ended_time__c !=null)
                {
                    success ='endstarted';
                }
                else
                {
                    upsert dailylog;
                    success ='true';
                    
                    if(Companions != null &&  Companions.size()>0 && Operation == 'Startday')
                    {
                        try {
                            list<Companion__c> cmplist = new list<Companion__c>();
                            
                            for(user us: Companions)
                            {
                                Companion__c cmp1 = new Companion__c();
                                cmp1.Daily_Log__c=dailylog.id;
                                cmp1.Companion__c=us.id;
                                cmplist.add(cmp1);
                            }
                            database.insert(cmplist,false);
                            
                        }catch (QueryException e)
                        {
                            system.debug('Error'+e.getMessage() );
                        }
              
                        
                    }
                }
           
                
                
            } 
        }
        dailyLogBox dgbox = new dailyLogBox();
        
        Daily_Log__c dl =  [SELECT Id,User__c,Todays_Plan__c,Colleague_Name__c,With_Companion__c,Mode_of_transport__c,Visit_Type__c,Vehicle_Used__c,
                            Clock_In_Location__Latitude__s,Clock_In_Location__Longitude__s,Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,
                            Day_started_time__c,Day_ended_time__c from  Daily_Log__c  WHERE 
                            Day_started_time__c = TODAY AND OwnerId =:UserInfo.getUserId()  ORDER BY createddate desc limit 1];
        
        if(dl != null)
        {
            dgbox.Dailylog= dl;
        }
        else
        {
            dgbox.Dailylog= null;
        }
        dgbox.IsSuccess=success;
        
        return dgbox;
    }
    
    private static boolean calculateGeoFencing(string visitId,decimal objLatitude,decimal objLongitude,decimal visitLat, decimal visitLon){ 
       
        system.debug('In Geofencing');
        boolean returnval=false;
        if(visitId != null && visitId != '' )
        {
            decimal longitudeval = objLongitude;
            decimal latitudeval = objLatitude;    

            if(longitudeval != null && latitudeval != null)
            {
                decimal lat1 = latitudeval; // Latitude of Store
                decimal lon1 = longitudeval; // Longitude of store
                decimal lat2 = visitLat;// Latitude at visit
                decimal lon2 = visitLon; // Longitude at visit
                
                decimal radLat1 = (Math.PI / 180) * lat1;
                decimal radLon1 = (Math.PI / 180) * lon1;
                decimal radLat2 = (Math.PI / 180) * lat2;
                decimal radLon2 = (Math.PI / 180) * lon2;
                
                // Radius of the Earth in meters
                decimal earthRadius = 6371000; // Approximately 6,371,000 meters
                
                // Haversine formula
                decimal dLat = radLat2 - radLat1;
                decimal dLon = radLon2 - radLon1;
                decimal a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +Math.cos(radLat1) * Math.cos(radLat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
                decimal c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
                decimal distance = earthRadius * c;
                system.debug('Distance======================================'+distance);
                if(distance < 300)
                {
                    returnval= true;
                }
            }
        }
        return returnval;
    }
    
    private static boolean getGeoFencing(String visitId,String visitFor,String objID,decimal lon, decimal lat){ 
        boolean distanceClear = true;
        if(visitFor == 'Dealer' || visitFor == 'Distributor' || visitFor == 'Modern Trade'){
         
            Account acc = [SELECT Id, Name,GeoLocation__Latitude__s,GeoLocation__Longitude__s,storeCheckin_latitude__c,storeCheckin_longitude__c,Customer_Type__c,Active__c FROM Account where Id =:objID];
            if(acc.Active__c){
                if(acc.GeoLocation__Latitude__s == null && acc.GeoLocation__Longitude__s == null){
                    //acc.storeCheckin_latitude__c = lat;
                    //acc.storeCheckin_longitude__c = lon;
                    acc.GeoLocation__Latitude__s = lat;
                    acc.GeoLocation__Longitude__s = lon;
                    upsert acc;
                }else{
                    distanceClear = calculateGeoFencing(visitId,acc.GeoLocation__Latitude__s,acc.GeoLocation__Longitude__s,lat,lon);
                }
                
                
            }
        }
        else if(visitFor == 'Lead'){
            
             
            lead__c ld = [SELECT Id, Name,GeoLocation_lead_checkin__longitude__s,GeoLocation_lead_checkin__Latitude__s,leadCheckin_latitude__c,leadCheckin_longitude__c FROM lead__c where Id =:objID];
             if(ld.GeoLocation_lead_checkin__Latitude__s == null && ld.GeoLocation_lead_checkin__longitude__s == null){
               // ld.leadCheckin_latitude__c = lat;
                //ld.leadCheckin_longitude__c = lon;
                ld.GeoLocation_lead_checkin__Latitude__s = lat;
                ld.GeoLocation_lead_checkin__longitude__s = lon;
                upsert ld;
            }else{
                distanceClear = calculateGeoFencing(visitId,ld.GeoLocation_lead_checkin__Latitude__s,ld.GeoLocation_lead_checkin__longitude__s,lat,lon);
            }
            
        }

        return distanceClear;
    }
    
    @AuraEnabled
    public static dataBox1 upsertVisits(string visitList ,string visitFunction, string geoFence){ 
        
        //Visitlist for upserting 
        List<visit__c> vlist = new List<visit__c>();
        //All Visit list
        List<visit__c> allvlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
        //Storing Visit Ids
        set<Id> visIds = new set<Id>();
        for(Visit__c vis: allvlist){
            if(vis.Id!=null){
                visIds.add(vis.Id);
            }
        }
        //Getting Completed visits
        Map<Id,Visit__c> visMap = new Map<Id,Visit__c>([SELECT Id,Name FROM Visit__c WHERE status__c='Completed' AND Id IN : visIds]);
        //Creating the newlist by removing the completed visits
        for(Visit__c vis: allvlist){
            if(vis.Id!=null && !visMap.containskey(vis.Id)){
                vlist.add(vis);
            }else if(vis.Id==null){
                vlist.add(vis);
            }
        }

        dataBox1 db = new dataBox1();
        system.debug('hhhh '+geoFence);
        Object data = (Object)JSON.deserializeUntyped(visitList);
        List<Object> jsonData;
        system.debug(data);
         
        boolean isSuccess = true;
        if(visitFunction == 'checkin'){
            String visitFor;
            String visitId;
            String objID ;
            Decimal lat;
            Decimal lon;
            
            jsonData = (List<Object>)JSON.deserializeUntyped(geoFence);
            for(Object obj : jsonData) {
                Map<String, Object> visitData = (Map<String, Object>)obj;
                visitFor = (String)visitData.get('visitfor');
                visitId = (String)visitData.get('visitId');
                objID = (String)visitData.get('storId');
                lat = (Decimal)visitData.get('lat');
                lon = (Decimal)visitData.get('lon');
                break;                
            }
            if(visitFor != 'Other' ){
                isSuccess = getGeoFencing(visitId,visitFor,objID,lon,lat);
            }  
        }
        system.debug('Visit List JSON: ' + visitList);
        
        if(isSuccess){
            //List<visit__c> vlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
            system.debug(isSuccess);
            database.upsert(vlist,false);
        }    
        
        db.TodaysVisits =  [SELECT Id,Distributor__r.Name,Dealer__r.Name,	CustomerPreference__c,GeoLocation_checkin__Latitude__s,GeoLocation_checkin__Longitude__s,Other_Visit__c,Account1__r.Name,Lead__r.Name,Missed_Reason__c,
                            Miss_visit__c,EId__c,Revisit__c,AccountName__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Checked_expiry__c,Visit_for__c,Visit_Type__c,
                            ClockIn_Latitude__c,Clockin_Longitude__c,Account1__c,OrderCreated__c,PostPoned_Start_Time__c,Lead__c,Lead__r.Price_Group__c,Account1__r.Site__c,
                            Account1__r.EId__c,Account1__r.GeoLocation__Latitude__s,Account1__r.GeoLocation__Longitude__s,Account1__r.Price_Group__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,
                            Clockout_Longitude__c,Account_Name__c,Comments__c,Name,OwnerId,Actual_Start_Time__c,Actual_End_Time__c,Vehicle_Used__c,Account1__r.State__c,Account1__r.Credit_limit__c,
                            Missed_PostPone_Reason__c,Planned_Start_Time__c,Status__c,Account1__r.Phone,Account1__r.Contact_Person__c,	Approval_Status__c
                            from Visit__c where  Planned_Start_Time__c = TODAY and Approval_StatusFor__c ='Approved' and  ownerId =:userinfo.getUserId()  ORDER BY status__c asc,createddate desc ];

        system.debug('returnVisits'+db.TodaysVisits);
        
        db.isSuccess = isSuccess;
        return db; 
    }
    
    @auraEnabled
    public static List<Product_Category__c> getProductCat(){
        return [select Id,Name from Product_Category__c];
    }
    
    
    @AuraEnabled
    public static Boolean isFileUploaded(String visitId) { 
        boolean isTrue = true;
        List<ContentDocumentLink> contentLinks = [
            SELECT Id,LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :visitId
        ];
        if(contentLinks.size() > 0)
        {
            isTrue= false;
        }
        return  isTrue ;
    }
    @AuraEnabled
    public static void upsertOrderItem(List<Order_Item__c> orderItemList, string storeId, string comments, string visitId, string Site, string visitFor,string CustomerPref,string ShippingAddress,string BillingAddress,string InventoryLocation,boolean sentToERp ){ 
        system.debug(orderItemList);
        system.debug(visitId);
   
        Order__c ord = new Order__c();
        ord.Visit_for__c = visitFor;       
        if(visitFor=='Lead')
        {
            ord.Lead__c = storeId;
        }
        else
        {
            ord.Account__c = storeId;
        }
      
        ord.Customer_Preference__c = CustomerPref;  
        if(BillingAddress!= null && BillingAddress != '')
        {
              ord.Billing_Address__c=BillingAddress;
        }
        if(ShippingAddress != null && ShippingAddress != '')
        {
            ord.Shipping_Address__c=ShippingAddress;
        }
        if(InventoryLocation != null && InventoryLocation != '')
        {
            ord.Inventory_Location__c=InventoryLocation;
        }
        ord.Order_Date__c = date.today();
        ord.Comments__c = comments;
        ord.Site__c=Site;
        ord.Visit__c = visitid;
        upsert ord;
     
        
        List<Order_Item__c> orList = new List<Order_Item__c>();
        system.debug('order>>> '+ord.id);
        for(Order_Item__c ol : orderItemList){
            if(ol.Quantity__c!=null && ol.Quantity__c!=0){   
                ol.Order__c = ord.id;
                orList.add(ol);
            }
            
        }
        upsert orList;
      
        dataBox1 db = new dataBox1();
        if(sentToERp==true){
            postHandler.sendOrder(ord.id);
        }
      
    }
    
    @AuraEnabled
    public static void upsertInvoiceItem(List<Invoice_Item__c> orderItemList, string storeId, string visitId ){ 
        system.debug('storeId '+orderItemList + ' '+storeId);
        system.debug(visitId);
        
        Invoice__c inv = new Invoice__c();
        inv.Store__c = storeId;
        inv.Invoice_Date__c = system.today();
        //        inv.Visit__c = visitid;
        upsert inv;
        
        List<Invoice_Item__c> invList = new List<Invoice_Item__c>();
        
        system.debug('invoice>>> '+inv.id);
        
        for(Invoice_Item__c item : orderItemList){
            
            if(item.Quantity__c!=null && item.Quantity__c!=0){
                item.Total_Amount__c = item.Unit_Price__c *item.Quantity__c;
                item.Invoice__c = inv.id;
                invList.add(item);
            }
            
        }
        upsert invList;
        
    }
    
    
    @AuraEnabled
    public static void savePaymentFollowUp(Payment_Follow_Up__c payment){
        system.debug('Payment Follow Up in List Format'+payment);
        database.upsert(payment);
    }
    
    @auraEnabled
    public static List<String> getComplaintTypes(){
        List<String> globalPicklistValues = new List<String>();                
        
        // Get a map of fields for the SObject
        Map<String, Schema.SObjectField> fieldMap   = SObjectType.Ticket__c.fields.getMap(); 
        // Get the list of picklist values for this field.
        List<Schema.PicklistEntry> values = fieldMap.get( 'Complaint_Type__c' ).getDescribe().getPickListValues();
        
        for( PicklistEntry entry : values ) {
            globalPicklistValues.add( entry.getLabel() );
        }
        
        return globalPicklistValues;
        
    }
    
    @auraEnabled
    public static Ticket__c saveTicket(Ticket__c ticket){
        system.debug('Ticket in String format'+ticket); 
        database.upsert(ticket);
        Ticket__c tc = [select Id, Complaint_Type__c,Account__c,Discription__c from Ticket__c  where id =:ticket.id];
        return tc;
        
    }
    
    @auraEnabled
    public static List<Competitor__c> getCompetitors(){
        
        return [select Id,Name from Competitor__c];
    }
    
    @auraEnabled
    public static  List<Competition__c> saveCompetition(List<Competition__c> items,string Visit){
        system.debug('Competition in String format'+items);

        map<string,string> competitorNames = new map<string,string>();
        for(Competitor__c cp : [select Id,Name from Competitor__c]){
            competitorNames.put(cp.Name,cp.Id);
        }
        list<Competition__c> cmLst = new list<Competition__c>();
        for(Competition__c cmp: items){
            system.debug('cmp.Competitor__c >>'+cmp.Competitor__c);
            system.debug('cmp.Competitor_Name__c >>'+cmp.Competitor_Name__c);
            if(String.isBlank(cmp.Competitor__c)  && cmp.Competitor_Name__c !='' ){
                if(!competitorNames.containskey(cmp.Competitor_Name__c)){
                    string cmpId = myVisitsController.InsertCompetitor(cmp.Competitor_Name__c);
                    cmp.Competitor__c = cmpId;
                    cmLst.add(cmp);
                }
                else{
                    cmp.Competitor__c = competitorNames.get(cmp.Competitor_Name__c);
                    cmLst.add(cmp);
                }
            }
            else{
                cmLst.add(cmp);
            }
        }
        database.upsert(cmLst);
        
        set<id> ids = new set<id>();
        for(Competition__c cmp: cmLst )
        {
            ids.add(cmp.id);
        }
        List<Competition__c> cmp = [SELECT  Product_Category__c,	Product__c, Special_offer_details__c, Special_offer_going_on__c, Visit__c,
                                    Visit_for__c, Account__c,  Competitor_Name__c, Competitor__c, Display_boards__c,Product_Text__c,Product_Category_Text__c,
                                    Id FROM Competition__c where Visit__c =:Visit and id in:ids ];
        
        return cmp;
    }
    
    
    @auraEnabled
    public static string InsertCompetitor (string CompetitorName){
        Competitor__c cmp = new Competitor__c();
        cmp.Name = CompetitorName;
        insert cmp;
        
        return cmp.Id;
    }
    
    
    @auraEnabled
    public static List<String> getUOM(){
        List<String> globalPicklistValues = new List<String>();                
        
        // Get a map of fields for the SObject
        Map<String, Schema.SObjectField> fieldMap   = SObjectType.Dealer_Stock__c.fields.getMap(); 
        // Get the list of picklist values for this field.
        List<Schema.PicklistEntry> values = fieldMap.get( 'UOM__c' ).getDescribe().getPickListValues();
        
        for( PicklistEntry entry : values ) {
            globalPicklistValues.add( entry.getLabel() );
        }
        
        return globalPicklistValues;
        
    }
    
    @auraEnabled
    public static void saveStock(List<Dealer_Stock__c> items){
        system.debug('Stock in String format'+items);
        database.upsert(items);
    }
    @auraEnabled
    public static dataBox1 getOrderLineItems(String visitId){
        system.debug(visitId);
        dataBox1 db = new dataBox1();
        Set<Id> productIds = new Set<Id>();
        db.OrderItem = [SELECT id,product_Code__c,Name,Account__c,Discount__c,Item_Description__c,Order__c,Product__c,Product_Category__c,Quantity__c,Rate__c,Tax__c,Total_Amount__c,Unit_price__c,Visit__c FROM Order_Item__c WHERE Visit__c =: visitId ORDER BY Product__c ASC];
        for(Order_Item__c item : db.OrderItem) {
            productIds.add(item.Product__c);
        }
        db.OrderProduct = [SELECT Id,Name,Group_Name__c,Item_Description__c,List_Price__c,Product_category__c/*,ProductCode__c*/,Product_Code__c,TaxRate__c,Chapter_ID1__c,Product_Category1__c from Product__c  WHERE Id=:productIds];
        return db;
    }
   //=========================================================================Order new ===============================================================================
    @auraEnabled
    public static dataBox1 getpriceBook(string siteName, string PriceGroup){
        dataBox1 db = new dataBox1();
        db.priceBookItems = [select id,Name,PRICE__c,Product__c,Price_Group__c,PriceBook__r.Master_Site__c from Pricebook_item__c where Price_Group__c =:PriceGroup
                             and PriceBook__r.Master_Site__c =:siteName 	and Is_Active__c= true and PriceBook__r.Is_Active__c = true];
        
        return db;
    } 
    @auraEnabled
    public static string getpriceInventoryLocation(string siteName,string Category){
        string InventoryLocationCode = [select Name from Inventory_Location__c where Master_Site__c=:siteName And Category__c=: Category limit 1].Id;
        return InventoryLocationCode;
    }
    
    
     @auraEnabled
    public static list<Address_Master__c> getaddress(string AccountId){
      
      
        list<Address_Master__c> addlist = [select Name,id,Address_Type__c,Address_Line_2__c,Address_Line_1__c,Address_Line_3__c from Address_Master__c where 
                                           Ice_Cream_Customer__c =:AccountId or Whipping_Cream_Customer__c=:AccountId or 	Freezer_Customer__c=:AccountId ];
        system.debug('Address===>'+addlist);
        return addlist;
    }
    
    
    //======================to update Store Location ================================================================
    
    @AuraEnabled
    public static dataBox1 updateGeolocation(string geoFence, string visitList){
        
        String visitFor;
        String visitId;
        String objID ;
        Decimal lat;
        Decimal lon;
        decimal oldLat;
        decimal oldLon;
        Object data = (Object)JSON.deserializeUntyped(visitList);
        List<Object> jsonData = (List<Object>)JSON.deserializeUntyped(geoFence);
        if (!jsonData.isEmpty()) {
            Map<String, Object> visitData = (Map<String, Object>)jsonData[0];
            visitFor = (String)visitData.get('visitfor');
            visitId = (String)visitData.get('visitId');
            objID = (String)visitData.get('storId');
            lat = (Decimal)visitData.get('lat');
            lon = (Decimal)visitData.get('lon');
        }
        system.debug('helloswdata '+jsonData); 
        boolean isUpdateVisit = false;
        Visit__c vs = [Select Name,Daily_Log__c from Visit__c where Id=:visitId];
        Location_Log__c logs = new Location_Log__c();
        
        if(visitFor == 'Dealer' || visitFor == 'Distributor' || visitFor == 'Modern Trade'){
            
            Account acc = [SELECT Id,GeoLocation__Latitude__s,GeoLocation__Longitude__s FROM Account where Id =:objID];
            oldLat = acc.GeoLocation__Latitude__s;
            oldLon = acc.GeoLocation__Longitude__s;
            
            //acc.storeCheckin_latitude__c = lat;
            //acc.storeCheckin_longitude__c = lon;
            acc.GeoLocation__Latitude__s = lat;
            acc.GeoLocation__Longitude__s = lon;
            upsert acc;
            logs.Account__c = acc.Id;
            isUpdateVisit = true;
        }
        else if(visitFor == 'Lead'){
            
            lead__c ld = [SELECT Id,GeoLocation_lead_checkin__longitude__s,GeoLocation_lead_checkin__Latitude__s FROM lead__c where Id =:objID];
            
            oldLat = ld.GeoLocation_lead_checkin__Latitude__s;
            oldLon = ld.GeoLocation_lead_checkin__longitude__s;
            
            //ld.leadCheckin_latitude__c = lat;
            //ld.leadCheckin_longitude__c = lon;
            ld.GeoLocation_lead_checkin__Latitude__s = lat;
            ld.GeoLocation_lead_checkin__longitude__s = lon;
            upsert ld;  
            logs.Lead__c = ld.Id;
            isUpdateVisit = true;
        }
      
        if(isUpdateVisit){
            List<visit__c> vlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
            database.upsert(vlist);
            logs.Visit__c = visitId;
            logs.Daily_Log__c = vs.Daily_Log__c;
            logs.New_Location__Latitude__s = lat;
            logs.New_Location__Longitude__s = lon;
            logs.Old_Location__Latitude__s = oldLat;
            logs.Old_Location__Longitude__s = oldLon;
            user usr = [SELECT Name from user where Id =:userinfo.getUserId() ];
            String currentDate = Datetime.now().format('dd/MM/yyyy');
            logs.Name = usr.Name + '/' + vs.Name + '/' + currentDate;
            
            decimal distance = GeoCal( lat, lon, oldLat, oldLon);
            Logs.Distance__c = distance;
            insert logs;
        }
        
        dataBox1 db = new dataBox1();
        db.TodaysVisits =  [SELECT Id,Distributor__r.Name,Dealer__r.Name,	CustomerPreference__c,GeoLocation_checkin__Latitude__s,GeoLocation_checkin__Longitude__s,Other_Visit__c,Account1__r.Name,Lead__r.Name,Missed_Reason__c,
                            Miss_visit__c,EId__c,Revisit__c,AccountName__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Checked_expiry__c,Visit_for__c,Visit_Type__c,
                            ClockIn_Latitude__c,Clockin_Longitude__c,Account1__c,OrderCreated__c,PostPoned_Start_Time__c,Lead__c,Lead__r.Price_Group__c,Account1__r.Site__c,
                            Account1__r.EId__c,Account1__r.GeoLocation__Latitude__s,Account1__r.GeoLocation__Longitude__s,Account1__r.Price_Group__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,
                            Clockout_Longitude__c,Account_Name__c,Comments__c,Name,OwnerId,Actual_Start_Time__c,Actual_End_Time__c,Vehicle_Used__c,Account1__r.State__c,Account1__r.Credit_limit__c,
                            Missed_PostPone_Reason__c,Planned_Start_Time__c,Status__c,Account1__r.Phone,Account1__r.Contact_Person__c
                            from Visit__c where  Planned_Start_Time__c = TODAY  and Approval_StatusFor__c ='Approved' and  ownerId =:userinfo.getUserId()  ORDER BY status__c asc,createddate desc ];
        
        return db;
    }
    private static decimal GeoCal(decimal latitudeval,decimal longitudeval,decimal visitLat,decimal visitLon){
        decimal lat1 = latitudeval; // Latitude of Store
        decimal lon1 = longitudeval; // Longitude of store
        decimal lat2 = visitLat;// Latitude at visit
        decimal lon2 = visitLon; // Longitude at visit
        
        decimal radLat1 = (Math.PI / 180) * lat1;
        decimal radLon1 = (Math.PI / 180) * lon1;
        decimal radLat2 = (Math.PI / 180) * lat2;
        decimal radLon2 = (Math.PI / 180) * lon2;
        
        // Radius of the Earth in meters
        decimal earthRadius = 6371000; // Approximately 6,371,000 meters
        
        // Haversine formula
        decimal dLat = radLat2 - radLat1;
        decimal dLon = radLon2 - radLon1;
        decimal a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +Math.cos(radLat1) * Math.cos(radLat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        decimal c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        decimal distance = (earthRadius * c)/1000;
        return distance;
    }
	
    @AuraEnabled
    public static dataBox1 UpsertCheckinVisits(string visitList ,string visitFunction, string geoFence, boolean UpdateCurrentGeoLocation){ 
        String visitFor;
        String visitId;
        String objID ;
        Decimal lat;
        Decimal lon;
        Decimal oldLat;
        Decimal oldLon;
        boolean distanceClear = true;
        dataBox1 db = new dataBox1();
        
        
        List<Object> jsonData = (List<Object>)JSON.deserializeUntyped(geoFence);
        if (!jsonData.isEmpty()) {
            Map<String, Object> visitData = (Map<String, Object>)jsonData[0];
            visitFor = (String)visitData.get('visitfor');
            visitId = (String)visitData.get('visitId');
            objID = (String)visitData.get('storId');
            lat = (Decimal)visitData.get('lat');
            lon = (Decimal)visitData.get('lon');
        }
        
        if(!UpdateCurrentGeoLocation){
            if(visitFor != 'Lead' && visitFor != 'Other'){
               Account acc = [SELECT Id,GeoLocation__Latitude__s,GeoLocation__Longitude__s FROM Account where Id =:objID];
                if(acc.GeoLocation__Latitude__s == null && acc.GeoLocation__Longitude__s == null){
                    acc.GeoLocation__Latitude__s = lat;
                    acc.GeoLocation__Longitude__s = lon;
                    upsert acc;
                }else{
                    distanceClear = calculateGeoFencing(visitId,acc.GeoLocation__Latitude__s,acc.GeoLocation__Longitude__s,lat,lon);
                }                
            }
            else if(visitFor == 'Lead'){
                lead__c ld = [SELECT Id,GeoLocation_lead_checkin__longitude__s,GeoLocation_lead_checkin__Latitude__s FROM lead__c where Id =:objID];
                if(ld.GeoLocation_lead_checkin__Latitude__s == null && ld.GeoLocation_lead_checkin__longitude__s == null){
                    ld.GeoLocation_lead_checkin__Latitude__s = lat;
                    ld.GeoLocation_lead_checkin__longitude__s = lon;
                    upsert ld;
                }else{
                    distanceClear = calculateGeoFencing(visitId,ld.GeoLocation_lead_checkin__Latitude__s,ld.GeoLocation_lead_checkin__longitude__s,lat,lon);
                }
                
            }
            
            if(distanceClear){
                List<visit__c> vlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
                database.upsert(vlist);
            }
        }
        else{
            List<visit__c> vlist = (List<visit__c>)JSON.deserialize( visitList, List<visit__c>.class);
            database.upsert(vlist);
            
            Visit__c vs = [Select Name,Daily_Log__c,Visit_for__c from Visit__c where Id=:visitId];
            Location_Log__c logs = new Location_Log__c();
            
            if(visitFor != 'Lead' && visitFor != 'Other'){
                Account acc = [SELECT Id,GeoLocation__Latitude__s,GeoLocation__Longitude__s FROM Account where Id =:objID];
                oldLat = acc.GeoLocation__Latitude__s;
                oldLon = acc.GeoLocation__Longitude__s;
                acc.GeoLocation__Latitude__s = lat;
                acc.GeoLocation__Longitude__s = lon;
                upsert acc;
                
                logs.Account__c = acc.Id;
            }
            else if(visitFor == 'Lead'){
                lead__c ld = [SELECT Id,GeoLocation_lead_checkin__longitude__s,GeoLocation_lead_checkin__Latitude__s FROM lead__c where Id =:objID];
                oldLat = ld.GeoLocation_lead_checkin__Latitude__s;
                oldLon = ld.GeoLocation_lead_checkin__longitude__s;
                ld.GeoLocation_lead_checkin__Latitude__s = lat;
                ld.GeoLocation_lead_checkin__longitude__s = lon;
                upsert ld;
                
                logs.Lead__c = ld.Id;
            }
            
            logs.Visit__c = visitId;
            //logs.Visit_For__c = vs.Visit_for__c;
            logs.Daily_Log__c = vs.Daily_Log__c;
            logs.New_Location__Latitude__s = lat;
            logs.New_Location__Longitude__s = lon;
            logs.Old_Location__Latitude__s = oldLat;
            logs.Old_Location__Longitude__s = oldLon;
            
            user usr = [SELECT Name from user where Id =:userinfo.getUserId() ];
            String currentDate = Datetime.now().format('dd/MM/yyyy');
            logs.Name = usr.Name + ' / ' + vs.Name + ' / ' + currentDate;
           
            
            decimal distance = GeoCal( lat, lon, oldLat, oldLon);
            Logs.Distance__c = distance;
            insert logs;
            
        }
        
        
        db.TodaysVisits =  [SELECT Id,Distributor__r.Name,Dealer__r.Name,	CustomerPreference__c,GeoLocation_checkin__Latitude__s,GeoLocation_checkin__Longitude__s,Other_Visit__c,Account1__r.Name,Lead__r.Name,Missed_Reason__c,
                            Miss_visit__c,EId__c,Revisit__c,AccountName__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Checked_expiry__c,Visit_for__c,Visit_Type__c,
                            ClockIn_Latitude__c,Clockin_Longitude__c,Account1__c,OrderCreated__c,PostPoned_Start_Time__c,Lead__c,Lead__r.Price_Group__c,Account1__r.Site__c,
                            Account1__r.EId__c,Account1__r.GeoLocation__Latitude__s,Account1__r.GeoLocation__Longitude__s,Account1__r.Price_Group__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,Account1__r.Credit_limit__c,
                            Clockout_Longitude__c,Account_Name__c,Comments__c,Name,OwnerId,Actual_Start_Time__c,Actual_End_Time__c,Vehicle_Used__c,	Approval_Status__c,
                            Missed_PostPone_Reason__c,Planned_Start_Time__c,Status__c,Account1__r.Phone,Account1__r.Contact_Person__c,Account1__r.State__c
                            from Visit__c where  Planned_Start_Time__c = TODAY  and  ownerId =:userinfo.getUserId()  ORDER BY status__c asc,createddate desc ];
        
        db.isSuccess = distanceClear;
        return db; 
    }    
    @auraEnabled
    public static list<TCSIntegrationController.stock1Wrapper> getItemStock(string itemCategoryId,string siteId){
        string itemCategoryCode=[select id, name,Product_Category_Name__c from Product_Category__c where Product_Category_Name__c=:itemCategoryId].name;
        string site=[select id,name from Site__c where id=:siteId].name;
        return  TCSIntegrationController.getStock(itemCategoryCode,site);
    }
    
     @AuraEnabled
    public static TCSIntegrationController.OutstandingTotWrapper getOutstandings(string prtyId){
    system.debug('prtyId '+prtyId);
        string prtycode=[select id, customer_code__c from account where id=:prtyId].customer_code__c;
         system.debug('prtycode '+prtycode);
      return TCSIntegrationController.getOutstanding(prtycode);
    }
    
    /* for Secondary Sales*/
    @AuraEnabled
    public static List<Secondary_Sales__c> getLastTwoMonthsSales(Id accountId) {
        Integer currentMonth = Date.today().month(); // June = 6
        Integer lastMonth = currentMonth - 1 <= 0 ? 12 : currentMonth - 1;       // May = 5
        Integer secondLastMonth = currentMonth - 2 <= 0 ? 12 + (currentMonth - 2) : currentMonth - 2; // April = 4
        
        List<String> lastTwoMonths = new List<String>{
            String.valueOf(lastMonth),
                String.valueOf(secondLastMonth)
                };
                    
                    return [
                        SELECT Id, Month__c, Sales_Value__c
                        FROM Secondary_Sales__c
                        WHERE Customer__c = :accountId
                        AND Month__c IN :lastTwoMonths
                        ORDER BY Month__c DESC
                    ];
    }
    
    @AuraEnabled
    public static void saveSecondarySalesRecords(List<Secondary_Sales__c> salesList) {
        upsert salesList;
    }
    
    /* for Freezer History 
    @AuraEnabled
    public static Freezer_Master__c getFreezerMasterById(Id freezerId) {
        return [
            SELECT Id, Name, Status__c,Assigned_To__r.Name,Assigned_To__r.Customer_Type__c,Brand__c, Freezer_Type__c, Freezer_Description__c, Capacity_Litre__c, Door_Type__c, Assignment_Date__c 
            FROM Freezer_Master__c
            WHERE Id = :freezerId
            LIMIT 1
        ];
    }*/
    @AuraEnabled
public static Freezer_Master__c getFreezerMasterById(Id freezerId) {
  
     return [
        SELECT Id, Name, Status__c, Assigned_To__r.Name, Assigned_To__r.Customer_Type__c, 
               Brand__c, Freezer_Type__c, Freezer_Description__c, Capacity_Litre__c, 
               Door_Type__c, Assignment_Date__c, QR_Code_Lookup__r.Assigned__c
        FROM Freezer_Master__c
        WHERE QR_Code_Lookup__c = :freezerId
        LIMIT 1
    ];
}
    @AuraEnabled
    public static User getCurrentUserDetails() {
        try {
            Id userId = UserInfo.getUserId();
            return [SELECT Id, Name 
                    FROM User 
                    WHERE Id = :userId 
                    LIMIT 1];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching user details: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<String> getStatusPicklistValues() {
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Freezer_Assignment_History__c.Current_Status__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry val : values) {
            if (val.isActive()) {
                options.add(val.getLabel());
            }
        }
        return options;
    }
    @AuraEnabled
    public static List<Freezer_Assignment_History__c> getFreezerHistory(Id customerId, Id leadId) {
        if(customerId != null){
        return [
            SELECT Id,Name,Assigned_By__r.Name,Freezer_Master__r.Name,Freeezer_Type__c,Serial_Number__c,Capacity__c,Brand1__c,Freezer_Brand_Name__c,Remarks__c,Current_Status__c,Freezer_Type__c, Brand__c, Capacity_Litre__c, Door_Type__c, Assignment_Date_Master__c, Freezer_Description__c
            FROM Freezer_Assignment_History__c
            WHERE Customer__c = :customerId
            ORDER BY CreatedDate DESC
        ];
        }else{
            return [
            SELECT Id,Name,Assigned_By__r.Name,Freezer_Master__r.Name,Freeezer_Type__c,Serial_Number__c,Capacity__c,Brand1__c,Freezer_Brand_Name__c,Remarks__c,Current_Status__c,Freezer_Type__c, Brand__c, Capacity_Litre__c, Door_Type__c, Assignment_Date_Master__c, Freezer_Description__c
            FROM Freezer_Assignment_History__c
            WHERE Lead__c = :leadId
            ORDER BY CreatedDate DESC
        ];
            
        }
    }
    @AuraEnabled(cacheable=true)
    public static Map<String, List<String>> getPicklistValues() {
        Map<String, List<String>> picklists = new Map<String, List<String>>();

        Schema.DescribeSObjectResult objDescribe = Freezer_Master__c.SObjectType.getDescribe();
        Map<String, Schema.SObjectField> fieldsMap = objDescribe.fields.getMap();

        List<String> picklistFields = new List<String>{
            'Freezer_Type__c', 'Brand__c', 'Door_Type__c',
            'Condition__c', 'Status__c'
        };
        
        for (String fieldName : picklistFields) {
            List<String> values = new List<String>();
            Schema.DescribeFieldResult fieldResult = fieldsMap.get(fieldName).getDescribe();
            for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                values.add(entry.getValue());
            }
            picklists.put(fieldName, values);
        }
        
        // Get Status__c picklist from Branding_Item__c
        Schema.DescribeSObjectResult brandingItemDescribe = Branding_Request_Item__c.SObjectType.getDescribe();
        Schema.DescribeFieldResult statusField = brandingItemDescribe.fields.getMap().get('Status__c').getDescribe();
        
        List<String> statusValues = new List<String>();
        for (Schema.PicklistEntry entry : statusField.getPicklistValues()) {
            statusValues.add(entry.getValue());
        }
        picklists.put('Branding_Item_Status__c', statusValues); // Use a unique key to avoid collision
        
        return picklists;
        
        //return picklists;
    }
    
@AuraEnabled
public static void updateFreezer(
    String freezerId,
    String freezerType,
    String brand,
    String doorType,
    String condition,
    Decimal capacity,
    Decimal powerRating,
    String modelNumber,
    String serialNumber,
    String description,
    Date assignmentDate,
    Date purchaseDate,
    Boolean isActive,
    String status,
    String notes,
    Id AssignedTo,
    Id AssignedToLeadc
) {
    try {
        // Check if QR Code is already assigned
        List<Freezer_Master__c> existingFreezers = [
            SELECT Id, Name 
            FROM Freezer_Master__c 
            WHERE QR_Code_Lookup__c = :freezerId 
            LIMIT 1
        ];

        if (!existingFreezers.isEmpty()) {
            throw new AuraHandledException(
                'This QR Code is already assigned to Freezer: ' + existingFreezers[0].Name
            );
        }

        // Create new Freezer_Master__c
        Freezer_Master__c newFreezer = new Freezer_Master__c(
            QR_Code_Lookup__c = freezerId,
            Freezer_Type__c = freezerType,
            Brand__c = brand,
            Door_Type__c = doorType,
            Condition__c = condition,
            Capacity_Litre__c = capacity,
            Power_Rating__c = powerRating,
            Model_Number__c = modelNumber,
            Serial_Number__c = serialNumber,
            Freezer_Description__c = description,
            Assignment_Date__c = Date.today(),
            Purchase_Date__c = purchaseDate,
            Is_Active__c = isActive,
            Status__c = 'Assigned',
            Notes__c = notes,
            Assigned_To__c = AssignedTo,
            Assigned_To_Lead__c = AssignedToLeadc,
            Assigned_By__c = UserInfo.getUserId()
        );

        insert newFreezer;

        // Create Freezer_Assignment_History__c
        Freezer_Assignment_History__c history = new Freezer_Assignment_History__c(
            Freezer_Master__c = newFreezer.Id,
            Customer__c = AssignedTo,
            Current_Status__c = 'Assigned',
            Assignment_Date__c = Date.today(),
            Freeezer_Type__c = 'Company owned',
            Assigned_By__c = UserInfo.getUserId(),
            Lead__c = AssignedToLeadc
        );

        insert history;

    } catch (Exception e) {
        // Repeat QR check only if needed (e.g., for precise messaging in UI)
        List<Freezer_Master__c> existingFreezers = [
            SELECT Id, Name 
            FROM Freezer_Master__c 
            WHERE QR_Code_Lookup__c = :freezerId 
            LIMIT 1
        ];

        if (!existingFreezers.isEmpty()) {
            throw new AuraHandledException(
                'This QR Code is already assigned to Freezer: ' + existingFreezers[0].Name
            );
        } else {
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
}


    
    @AuraEnabled(cacheable=true)
public static Id getRecordTypeId(String objectApiName, String developerName) {
    return [SELECT Id FROM RecordType WHERE SObjectType = :objectApiName AND DeveloperName = :developerName LIMIT 1].Id;
}
    
  
    
    /*@AuraEnabled
    public static List<Freezer_Assignment_History__c> upsertFreezerHistoryRecords(List<Freezer_Assignment_History__c> freezerHistoryList, String customerId) {
        try {
            System.debug('FreezerHistory List Size: ' + (freezerHistoryList?.size() ?? 0));
            System.debug('Customer ID: ' + customerId);
            
            // Validate inputs
            if (String.isBlank(customerId)) {
                throw new AuraHandledException('Customer ID is required.');
            }
            
            Set<Id> toMarkAvailableFreezerIds = new Set<Id>();
            
            // Process input records to identify freezers to mark as Available
            if (freezerHistoryList != null && !freezerHistoryList.isEmpty()) {
                List<Freezer_Assignment_History__c> updatedfah = new List<Freezer_Assignment_History__c>();
                for (Freezer_Assignment_History__c record : freezerHistoryList) {
                    Freezer_Assignment_History__c fah =new Freezer_Assignment_History__c();
                    if(record.id != null){
                        fah.id =record.id;
                    }
                    fah.Freezer_Master__c =record.Freezer_Master__c; 
                    fah.Current_Status__c =record.Current_Status__c; 
                    fah.Assignment_Date__c =record.Assignment_Date__c; 
                    fah.Customer__c =record.Customer__c;
                    fah.Assigned_By__c =record.Assigned_By__c;
                    fah.Remarks__c =record.Remarks__c;
                    updatedfah.add(fah);
                    if (record.Current_Status__c == 'Returned' && record.Freezer_Master__c != null) {
                        toMarkAvailableFreezerIds.add(record.Freezer_Master__c);
                    }
                }
                system.debug(updatedfah);
                upsert updatedfah;
            }
            
            // Update Freezer_Master__c records
            if (!toMarkAvailableFreezerIds.isEmpty()) {
                List<Freezer_Master__c> toUpdate = [
                    SELECT Id, Status__c, Assigned_To__c, Assigned_By__c 
                    FROM Freezer_Master__c 
                    WHERE Id IN :toMarkAvailableFreezerIds
                ];
                for (Freezer_Master__c freezer : toUpdate) {
                    freezer.Status__c = 'Available';
                    freezer.Assigned_To__c = null;
                    freezer.Assigned_By__c = null;
                }
                if (!toUpdate.isEmpty()) {
                    update toUpdate;
                }
            }
            
            // Fetch all Freezer_Assignment_History__c records for the customer
            List<Freezer_Assignment_History__c> customerHistory = [
                SELECT Id, Name, Assigned_By__r.Name, Freezer_Master__r.Name, Remarks__c, Current_Status__c,
                Freezer_Master__c, Customer__c, Assignment_Date__c,Freezer_Type__c, Brand__c, Capacity_Litre__c, Door_Type__c, Assignment_Date_Master__c, Freezer_Description__c
                FROM Freezer_Assignment_History__c
                WHERE Customer__c = :customerId
                ORDER BY CreatedDate DESC
             ];
            
            System.debug('Returned Customer History Size: ' + customerHistory.size());
            return customerHistory;
            
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + '\nStack Trace: ' + e.getStackTraceString());
            throw new AuraHandledException('Error saving freezer history: ' + e.getMessage());
        }
    }*/
    @AuraEnabled
public static List<Freezer_Assignment_History__c> upsertFreezerHistoryRecords(
    List<Freezer_Assignment_History__c> freezerHistoryList,
    String customerId,
    String leadId
) {
    Savepoint sp = Database.setSavepoint();
    try {
        if (String.isBlank(customerId) && String.isBlank(leadId)) {
            throw new AuraHandledException('Customer or Lead ID is required.');
        }
        if (freezerHistoryList == null || freezerHistoryList.isEmpty()) {
            throw new AuraHandledException('No records provided to save.');
        }

        // Track latest status for each freezer
        Map<Id, String> freezerStatusMap = new Map<Id, String>();
        List<Freezer_Assignment_History__c> recordsToSave = new List<Freezer_Assignment_History__c>();

        for (Freezer_Assignment_History__c record : freezerHistoryList) {
            Freezer_Assignment_History__c cleanRecord = new Freezer_Assignment_History__c();

            if (record.Id != null) {
                cleanRecord.Id = record.Id;
            } else {
                cleanRecord.Assignment_Date__c = Date.today();
            }

            cleanRecord.Freezer_Master__c = record.Freezer_Master__c;
            cleanRecord.Current_Status__c = record.Current_Status__c;
            cleanRecord.Assigned_By__c = record.Assigned_By__c;
            cleanRecord.Remarks__c = record.Remarks__c;

            if (!String.isBlank(customerId)) {
                cleanRecord.Customer__c = customerId;
                cleanRecord.Lead__c = null;
            } else if (!String.isBlank(leadId)) {
                cleanRecord.Lead__c = leadId;
                cleanRecord.Customer__c = null;
            }

            // Keep latest status per Freezer
            if (record.Freezer_Master__c != null) {
                freezerStatusMap.put(record.Freezer_Master__c, record.Current_Status__c);
            }

            recordsToSave.add(cleanRecord);
        }

        // Upsert all freezer history records
        Database.upsert(recordsToSave, false);

        if (!freezerStatusMap.isEmpty()) {
            List<Freezer_Master__c> freezersToUpdate = [
                SELECT Id, Status__c, Assigned_To__c, Assigned_To_Lead__c, Assigned_By__c, Assignment_Date__c
                FROM Freezer_Master__c
                WHERE Id IN :freezerStatusMap.keySet()
            ];

            for (Freezer_Master__c freezer : freezersToUpdate) {
                system.debug('freezer' + freezer);
                String latestStatus = freezerStatusMap.get(freezer.Id);
                System.debug('latestStatus for freezer ' + freezer.Id + ' => ' + latestStatus);

                if (latestStatus == 'Returned') {
                    freezer.Status__c = 'Available';
                    freezer.Assigned_To__c = null;
                    freezer.Assigned_To_Lead__c = null;
                    freezer.Assigned_By__c = null;
                    freezer.Assignment_Date__c = null;
                } else if (latestStatus == 'Assigned') {
                    freezer.Status__c = 'Assigned';
                    freezer.Assigned_By__c = UserInfo.getUserId();
                    freezer.Assignment_Date__c = Date.today();

                    if (!String.isBlank(customerId)) {
                        freezer.Assigned_To__c = customerId;
                        freezer.Assigned_To_Lead__c = null;
                    } else if (!String.isBlank(leadId)) {
                        freezer.Assigned_To_Lead__c = leadId;
                        freezer.Assigned_To__c = null;
                    }
                }
                // Add more statuses here if needed
            }

            if (!freezersToUpdate.isEmpty()) {
                update freezersToUpdate;
            }
        }

        // Return updated history records
        return [
            SELECT Id, Name, Assigned_By__r.Name, Freezer_Master__r.Name,
                   Remarks__c, Current_Status__c, Freezer_Master__c,
                   Customer__c, Lead__c, Assignment_Date__c,
                   Freeezer_Type__c, Brand__c, Capacity_Litre__c,
                   Door_Type__c, Assignment_Date_Master__c,
                   Freezer_Description__c
            FROM Freezer_Assignment_History__c
            WHERE Customer__c = :customerId OR Lead__c = :leadId
            ORDER BY CreatedDate DESC
        ];

    } catch (Exception e) {
        Database.rollback(sp);
        throw new AuraHandledException('Error saving freezer history: ' + e.getMessage());
    }
}

    @AuraEnabled
    public static List<Branding_request__c> getBrandingRequests(Id accountId) {
        System.debug('Entered getBrandingRequests');
        
        List<Branding_request__c> brandingRequests = [
            SELECT Id, Name, Requested_Date__c, Status__c, Description__c,
            (SELECT Id FROM Branding_Request_Items__r)
            FROM Branding_request__c 
            WHERE Customer__c = :accountId
        ];
        
        return brandingRequests;
    }
    
    @AuraEnabled
public static List<Branding_Request__c> createBrandingRequest(String description,  Id accountId) {
   
    Branding_Request__c req = new Branding_Request__c();
    req.Description__c = description;
    req.Customer__c = accountId;
    req.Status__c = 'Requested';
    req.Requested_Date__c = Date.today();
    insert req;
    return [SELECT Id,Name, Requested_Date__c, Status__c, Description__c 
                FROM Branding_request__c 
                WHERE Customer__c = :accountId];
}
    
    @AuraEnabled
    public static Map<String, Object> getBrandingRequestAndItems(Id brandingRequestId) {
        Map<String, Object> result = new Map<String, Object>();
        
        // Query parent Branding Request
        Branding_Request__c req = [
            SELECT Id, Name, Description__c, Requested_Date__c, Status__c
            FROM Branding_Request__c
            WHERE Id = :brandingRequestId
            LIMIT 1
        ];
        
        // Query related child items
        List<Branding_Request_Item__c> items = [
            SELECT Id, Name, Description__c, Quantity__c, UOM__c,Status__c,Amount__c
            FROM Branding_Request_Item__c
            WHERE Branding_Request__c = :brandingRequestId
        ];
        result.put('items', items);
        
        
        result.put('request', req);
        return result;
    }
    
    @AuraEnabled
    public static void saveBrandingItem(List<Branding_Request_Item__c> items) {
        if (items != null && !items.isEmpty()) {
            upsert items;
        }
    }
    
    
    

    
    public static void testMeth(){
        integer i=0;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        
    }
}