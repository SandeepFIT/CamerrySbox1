public without sharing class myTripController {
    
    public class dataBox1{ 
        
        
        @AuraEnabled
        public  Trip__c DailyLog {get; set;}
        @AuraEnabled
        public  List<Visit__c> TodaysVisits {get; set;}
        @AuraEnabled
        public  List<User> User {get; set;}
        
        
        
        @AuraEnabled
        public List<String> TodayPlan {get; set;}
        @AuraEnabled
        public List<String> TripType {get; set;}         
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
    
    
    public class dailyLogBox{
        @AuraEnabled
        public Trip__c Dailylog {get; set;}
        @AuraEnabled
        public String IsSuccess {get; set;} 
    }
    
    @AuraEnabled
    public static dataBox1 AllRecords(id tripId)
    {
        dataBox1 db = new dataBox1();
        
        
        
        //db.Invoices=[select Id,Name,Invoice_Date__c,Due_Date__c,Balance__c,Age_in_days__c,Grand_Total__c,Payment_Status__c from Invoice__c where CreatedDate >= LAST_N_DAYS:60];
        db.TodaysVisits=[SELECT Id,OrderCreated__c,Lead__c,Account1__c,	CustomerPreference__c,Lead__r.Price_Group__c,Account1__r.Name,Account1__r.Site__c,Account1__r.Price_Group__c,EId__c,Miss_visit__c,Visit_Type__c,
                         Missed_PostPone_Reason__c,Lead__r.Name,Vehicle_Used__c,Visit_for__c,Approval_Status__c,Account1__r.Customer_Preference__c,Lead__r.Lead_Preference__c,
                         opportunity__r.Name,Distributor__r.Name,Dealer__r.Name,Other_Visit__c,OwnerId,Missed_Reason__c,Account1__r.State__c,Account1__r.Credit_limit__c,
                         PostPoned_Start_Time__c,CheckedOutLatitude__c,CheckedOutLongitude__c,Comments__c,name,ClockIn_Latitude__c,Clockin_Longitude__c,
                         Actual_Start_Time__c,Actual_End_Time__c,Status__c,Planned_Start_Time__c,AccountName__c
                         from Visit__c where  Planned_Start_Time__c = TODAY and Approval_StatusFor__c ='Approved' and  OwnerId =:userinfo.getUserId()  ORDER BY status__c desc, createddate desc ];
        
        db.User = [SELECT Id,Name from User WHERE IsActive = true AND (Profile.UserLicense.Name = 'Salesforce Platform' OR Profile.UserLicense.Name ='Salesforce')];
        
        
        
        List<Trip__c> clockinClockout = [SELECT Id,Todays_Plan__c,With_Companion__c,Mode_of_transport__c,Trip_Type__c,Vehicle_Used__c,Clock_In_Location__Latitude__s,Clock_In_Location__Longitude__s,
                                         Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,Day_started_time__c,Day_ended_time__c from  Trip__c  WHERE
                                         id = :tripId AND OwnerId =:UserInfo.getUserId()  ORDER BY createddate desc limit 1]; 
        if(clockinClockout.size() == 0){
            Trip__c dlog = new Trip__c();
            db.DailyLog= dlog;
            
            db.WithCompanion = getPicklistValuesForField('Trip__c','With_Companion__c');
            //db.ModeOfTransportPersonal = getPicklistValuesForField('Trip__c','Mode_of_transport_Personal__c');
            //db.ModeOfTransportPublic = getPicklistValuesForField('Trip__c','Mode_of_transport_Public__c');
            db.ModeOfTransport = getPicklistValuesForField('Trip__c','Mode_of_transport__c');
            db.VehiclUsed = getPicklistValuesForField('Trip__c','Vehicle_Used__c');
            db.TripType = getPicklistValuesForField('Trip__c','Trip_Type__c');
            db.TodayPlan = getPicklistValuesForField('Trip__c','Todays_Plan__c');
            
        }else{
            db.DailyLog= clockinClockout[0]; 
        } 
        db.visitFor = getPicklistValuesForField('Visit__c','Visit_for__c');
        
        
        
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
    
    
    @auraEnabled
    public static dataBox1 getIntialData(){
        dataBox1 db = new dataBox1();
        List<Trip__c> clockinClockout = [SELECT Id,Todays_Plan__c,With_Companion__c,Mode_of_transport__c,Trip_Type__c,Vehicle_Used__c,Clock_In_Location__Latitude__s,Clock_In_Location__Longitude__s,Clock_Out_Location__Latitude__s,Clock_Out_Location__Longitude__s,Day_started_time__c,Day_ended_time__c from  Trip__c  WHERE DAY_ONLY(Day_started_time__c) = TODAY AND OwnerId =:UserInfo.getUserId()  ORDER BY createddate desc  limit 1]; 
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
    public static dailyLogBox upsertDailyLog(Trip__c dailylog, String Operation, List<User> Companions,id tripId) {
        system.debug('Input dailylog: ' + dailylog);
        system.debug('Input Operation: ' + Operation);
        
        String status = 'false';
        Trip__c existingTrip;
        
        // Only proceed if valid input and today's date
        if (dailylog != null ) {
            
            // Check if a Trip already exists for ID
            try {
                existingTrip = [
                    SELECT Id, Day_started_time__c, Day_ended_time__c
                    FROM Trip__c
                    WHERE id = :tripId AND OwnerId = :UserInfo.getUserId()
                    LIMIT 1
                ];
                system.debug('existingTrip' + existingTrip);
            } catch (QueryException e) {
                existingTrip = null;
            }
            
            // Check if starting day and already started
            if (Operation == 'Startday' && existingTrip == null) {
                system.debug('1============================================================>');
                status = 'daystarted';
                
            }
            // Check if ending day and already ended
            else if (Operation == 'endDay' && existingTrip.Day_ended_time__c != null) {
                system.debug('============================================================>');
                status = 'endstarted';
            } else {
                system.debug('123============================================================>');
                // Perform insert/update only when necessary
                if (existingTrip != null) {
                    dailylog.Id = existingTrip.Id; // Prepare for update
                }
                system.debug('2============================================================>');
                
                upsert dailylog;
                system.debug('3============================================================>');
                
                status = 'true';
                
                
            }
        }
        
        // Always return the latest Trip record for today
        Trip__c todayTrip;
        try {
            system.debug('try');
            todayTrip = [
                SELECT Id, Todays_Plan__c, With_Companion__c, Mode_of_transport__c, Trip_Type__c, Vehicle_Used__c,
                Clock_In_Location__Latitude__s, Clock_In_Location__Longitude__s,
                Clock_Out_Location__Latitude__s, Clock_Out_Location__Longitude__s,
                Day_started_time__c, Day_ended_time__c,Advance_Amount__c, Incentive_per_Km__c, Total_KM_travelled__c, Total_incentives__c, Balance_amount__c, Total_Fuel_Card_expense_amount__c, Total_Expense_amount_exc_Fuel_card__c, Total_Expense_amount__c
                FROM Trip__c
                WHERE id = :tripId AND OwnerId = :UserInfo.getUserId()
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
        } catch (QueryException e) {
            todayTrip = null;
        }
        system.debug('status========>'+status );
        dailyLogBox response = new dailyLogBox();
        response.Dailylog = todayTrip;
        response.IsSuccess = status;
        
        return response;
    }
    
    
   
 
    
    @AuraEnabled
    public static Boolean isFileUploaded(Id recordId, String titleLike) {
        try {
            // Step 1: Validate recordId
            if (recordId == null || String.valueOf(recordId).length() < 15) {
                System.debug(' Invalid recordId: ' + recordId);
                return false;
            }
            System.debug(' titleLike: ' + titleLike);
            
            // Step 2: Validate titleLike
            if (String.isBlank(titleLike)) {
                System.debug(' Invalid titleLike: ' + titleLike);
                return false;
            }
            
            // Step 3: Fetch ContentDocumentIds linked to this record
            List<ContentDocumentLink> cdlList = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :recordId
            ];
            if (cdlList.isEmpty()) {
                System.debug('No ContentDocumentLinks found for recordId: ' + recordId);
                return true;
            }
            
            // Step 4: Collect IDs
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink cdl : cdlList) {
                docIds.add(cdl.ContentDocumentId);
            }
            
            // Step 5: Query ContentDocument for Title check
            List<ContentDocument> docs = [
                SELECT Id
                FROM ContentDocument
                WHERE Id IN :docIds
                AND Title LIKE :('%' + titleLike + '%')
                LIMIT 1
            ];
            System.debug(' ' + docs.isEmpty());
            return docs.isEmpty();
        } catch (Exception e) {
            System.debug(' Error in isFileUploaded: ' + e.getMessage() + ' | Stack Trace: ' + e.getStackTraceString());
            return false;
        }
    }
    
    //======================to update Store Location ================================================================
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
    
    
    public class TripWithDispatchSummaryWrapper {
        @AuraEnabled public Trip__c trip;
        @AuraEnabled public Map<String, Integer> dispatchSummary;
        @AuraEnabled public List<Dispatch__c> items; // Add this
        
        public TripWithDispatchSummaryWrapper(Trip__c trip, Map<String, Integer> dispatchSummary, List<Dispatch__c> items) {
            this.trip = trip;
            this.dispatchSummary = dispatchSummary;
            this.items = items;
        }
    }
    
    @AuraEnabled
    public static TripWithDispatchSummaryWrapper getTodayTripWithDispatchSummary(String tripId) {
        Id userId = UserInfo.getUserId();
        System.debug('Current User: ' + userId);
        System.debug('Current tripId: ' + tripId);
        
        // Step 1: Get today's trip
        List<Trip__c> trips = [
            SELECT Id, Name, Assigned_To__c,Clock_Out_Location__Latitude__s,Day_ended_time__c,Clock_In_Location__Latitude__s,Day_started_time__c, Trip_Date__c 
            FROM Trip__c 
            WHERE OwnerId = :userId 
             AND Id = :tripId
           
        ];
        system.debug('-------------------->' + trips);
        if (trips.isEmpty()) {
            return new TripWithDispatchSummaryWrapper(null, new Map<String, Integer>(), new List<Dispatch__c>());
        }
        
        Trip__c trip = trips[0];
        
        // Step 2: Dispatch Summary
        Map<String, Integer> result = new Map<String, Integer>();
        for (AggregateResult ar : [
            SELECT Status__c status, COUNT(Id) total
            FROM Dispatch__c
            WHERE Trip__c = :trip.Id
            GROUP BY Status__c
        ]) {
            result.put(String.valueOf(ar.get('status')), (Integer)ar.get('total'));
        }
        
        // Step 3: Dispatch Items
        List<Dispatch__c> items = [
            SELECT Id, Name,Status__c,invoice__r.Name,invoice__r.Invoice_No__c,Trip__r.Name,Trip__r.Trip_Date__c,Trip__c
            
            FROM Dispatch__c 
            WHERE Trip__c = :trip.Id
        ];
        system.debug('items'+ items);
        
        return new TripWithDispatchSummaryWrapper(trip, result, items);
    }
    
    @AuraEnabled
    public static Map<String, Object> getDispatchWithItems(Id dispatchId) {
        Map<String, Object> result = new Map<String, Object>();
        
        Dispatch__c dispatch = [
            SELECT Id, Name, Invoice__r.Name,invoice__r.Invoice_No__c, Trip__r.Name, Customer__c, Status__c,Trip__r.Trip_Date__c,Remarks__c
            FROM Dispatch__c
            WHERE Id = :dispatchId
            LIMIT 1
        ];
        
        List<Dispatch_Items__c> items = [
            SELECT Id, Name, Invoice_item__r.Name, Product_Name__c, Quantity__c, Total_value__c, Dispatch_Quantity__c, Remarks__c, Dispatch__r.Name,Dispatch__c,Received_Quantity__c,Reason_For_Return__c,Returned_Quantity__c
            FROM Dispatch_Items__c
            WHERE Dispatch__c = :dispatchId
        ];
        
        result.put('dispatch', dispatch);
        result.put('items', items);
        system.debug(result);
        
        return result;
    }
    
    @AuraEnabled
    public static void updateDispatch(Dispatch__c dispatch) {
        system.debug('dispatch'+ dispatch);
        if (dispatch != null) {
            upsert dispatch;
        }
    }
    @AuraEnabled
    public static void saveDispatchDetails(List<Dispatch_Items__c> itemList, Dispatch__c dispatch) {
        if (itemList != null) {
            update itemList;
        }
        if (dispatch != null) {
            update dispatch;
        }
    }
    public class OdoResponse {
        @AuraEnabled public Decimal startOdo { get; set; }
        @AuraEnabled public Boolean hasEndTripFile { get; set; }
    }
    
    @AuraEnabled
    public static OdoResponse getStartOdometer(Id tripId) {
        OdoResponse resp = new OdoResponse();
        
        // 1. Get Start Odo
        Trip__c trip = [
            SELECT Id, Start_Odo_Meter__c 
            FROM Trip__c 
            WHERE Id = :tripId
            LIMIT 1
        ];
        resp.startOdo = trip.Start_Odo_Meter__c;
        
        // 2. Get ContentDocumentLinks for this trip
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :tripId
        ];
        
        Boolean found = false;
        if (!links.isEmpty()) {
            Set<Id> docIds = new Set<Id>();
            for (ContentDocumentLink l : links) {
                docIds.add(l.ContentDocumentId);
            }
            
            // 3. Check ContentDocuments for matching title
            List<ContentDocument> docs = [
                SELECT Id
                FROM ContentDocument
                WHERE Id IN :docIds
                AND Title LIKE '%_EndTrip%'
                LIMIT 1
            ];
            
            found = !docs.isEmpty();
        }
        
        resp.hasEndTripFile = found;
        return resp;
    }
    
    @AuraEnabled
    public static Map<Id, Boolean> checkFilesForItems(List<Id> itemIds) {
        Map<Id, Boolean> fileStatusMap = new Map<Id, Boolean>();
        
        if (itemIds == null || itemIds.isEmpty()) {
            return fileStatusMap;
        }
        
        // Query files linked to items
        Set<Id> itemsWithFiles = new Set<Id>();
        for (ContentDocumentLink cdl : [
            SELECT LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :itemIds
        ]) {
            itemsWithFiles.add(cdl.LinkedEntityId);
        }
        
        // Populate map with true/false
        for (Id itmId : itemIds) {
            fileStatusMap.put(itmId, itemsWithFiles.contains(itmId));
        }
        
        return fileStatusMap;
    }
    
  @AuraEnabled
public static Id hasActiveTrip() {
    List<Trip__c> activeTrips = [
        SELECT Id
        FROM Trip__c
        WHERE OwnerId = :UserInfo.getUserId()
        AND Day_started_time__c != null
        AND Day_ended_time__c = null
        LIMIT 1
    ];
    
    return activeTrips.isEmpty() ? null : activeTrips[0].Id;
}

// Update getUserTrips to include Start_Date__c
@AuraEnabled
public static List<Trip__c> getUserTrips() {
    try {
        return [
            SELECT Id, Name,Trip_Name__c, Status__c, Day_started_time__c, Day_ended_time__c
            FROM Trip__c 
            WHERE OwnerId = :UserInfo.getUserId()
            ORDER BY Day_started_time__c DESC
            LIMIT 50
        ];
    } catch (Exception e) {
        throw new AuraHandledException('Error fetching trips: ' + e.getMessage());
    }
}
    
    
    
    
}