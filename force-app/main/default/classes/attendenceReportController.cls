public class attendenceReportController {
    
    public class CombinedDataWrapper {
        @AuraEnabled public List<MasterDataWrapper> masterData;
        @AuraEnabled public List<LeadDataWrapper> leadData;
        @AuraEnabled public List<VisitDataWrapper> visitData;
        @AuraEnabled public List<OrderDataWrapper> orderData;
        @AuraEnabled public List<log> AttendanceData;
        @AuraEnabled public List<DistributorSalesData> combinedResults;
        @AuraEnabled public string BlockDataA;
        @AuraEnabled public string BlockDataB;
        @AuraEnabled public List<TopDistributorSalesData> TopDistributorSalesData;
        @AuraEnabled public List<TargetVsActualData> TargetVsActualData;
        @AuraEnabled public decimal TotalActual;
        @AuraEnabled public decimal TotalTarget;
        
        public CombinedDataWrapper(List<MasterDataWrapper> masterData, List<LeadDataWrapper> leadData, List<VisitDataWrapper> visitData, List<OrderDataWrapper> orderData, List<log> AttendanceData,List<DistributorSalesData> combinedResults,string BlockDataA,string BlockDataB,List<TopDistributorSalesData> TopDistributorSalesData, List<TargetVsActualData> TargetVsActualData,decimal TotalTarget, decimal TotalActual ) {
            this.masterData = masterData;
            this.leadData = leadData;
            this.visitData = visitData;
            this.orderData = orderData;
            this.AttendanceData = AttendanceData;
            this.combinedResults = combinedResults;
            this.BlockDataA = BlockDataA;
            this.BlockDataB = BlockDataB;
            this.TopDistributorSalesData = TopDistributorSalesData;
            this.TargetVsActualData = TargetVsActualData;
             this.TotalTarget = TotalTarget;
             this.TotalActual = TotalActual;
        }
    }
    public class MasterDataWrapper {
        @AuraEnabled public String userId;
        @AuraEnabled public String userName;
        @AuraEnabled public String RSMName;
        @AuraEnabled public Integer LeadsCreatedCount;
        @AuraEnabled public Integer AttendanceCount;
        @AuraEnabled public Integer visitCount;
        @AuraEnabled public Integer OrderCount;
        @AuraEnabled public decimal LeaveCount;
        
        public MasterDataWrapper( String userId, String userName,String RSMName, Integer AttendanceCount, Integer LeadsCreatedCount, Integer visitCount, Integer OrderCount,decimal LeaveCount)
        {
            this.userId = userId;
            this.userName = userName;
            this.RSMName = RSMName;
            this.AttendanceCount = AttendanceCount;
            this.LeadsCreatedCount = LeadsCreatedCount;
            this.visitCount = visitCount;
            this.OrderCount = OrderCount;
            this.LeaveCount = LeaveCount;
        }
    }
    public class LeadDataWrapper {
        @AuraEnabled public String userId;
        @AuraEnabled public String userName;
        @AuraEnabled public Integer LeadsCreatedCount;
        @AuraEnabled public Integer LeadsNewCount;
        @AuraEnabled public Integer LeadsWorkingCount;
        @AuraEnabled public Integer LeadsFollowUpCount;
        
        @AuraEnabled public Integer LeadsUnqualifiedCount;
        @AuraEnabled public Integer LeadsQualifiedCount;
        @AuraEnabled public Integer LeadsClosedLostCount;
        @AuraEnabled public Integer LeadsClosedWonCount;
        @AuraEnabled public Integer LeadsConvertedCount;
   
        
        
        
        public LeadDataWrapper( String userId, String userName, Integer LeadsCreatedCount, Integer LeadsNewCount, Integer LeadsWorkingCount, Integer LeadsFollowUpCount,Integer LeadsUnqualifiedCount, Integer LeadsQualifiedCount, Integer LeadsClosedLostCount, Integer LeadsClosedWonCount, Integer LeadsConvertedCount)
        {
            this.userId = userId;
            this.userName = userName;
            this.LeadsCreatedCount = LeadsCreatedCount;
            this.LeadsNewCount = LeadsNewCount;
            this.LeadsWorkingCount = LeadsWorkingCount;
            this.LeadsFollowUpCount = LeadsFollowUpCount;
            this.LeadsUnqualifiedCount = LeadsUnqualifiedCount;
            this.LeadsQualifiedCount = LeadsQualifiedCount;
            this.LeadsClosedLostCount = LeadsClosedLostCount;
            this.LeadsClosedWonCount = LeadsClosedWonCount;
            this.LeadsConvertedCount = LeadsConvertedCount;
        }
    }
    public class VisitDataWrapper {
        @AuraEnabled public String userId;
        @AuraEnabled public String userName;
        @AuraEnabled public Integer TotalVisitCount;
        @AuraEnabled public Integer PlannedVisitCount;
        @AuraEnabled public Integer InProgressVisitCount;
        @AuraEnabled public Integer CompletedVisitCount;
        @AuraEnabled public Integer MissedVisitCount;
        
        public VisitDataWrapper( String userId, String userName, Integer TotalVisitCount, Integer PlannedVisitCount, Integer InProgressVisitCount, Integer CompletedVisitCount, Integer MissedVisitCount)
        {
            this.userId = userId;
            this.userName = userName;
            this.TotalVisitCount = TotalVisitCount;
            this.PlannedVisitCount = PlannedVisitCount;
            this.InProgressVisitCount = InProgressVisitCount;
            this.CompletedVisitCount = CompletedVisitCount;
            this.MissedVisitCount = MissedVisitCount;
        }
    }
    public class OrderDataWrapper {
        @AuraEnabled public String userId;
        @AuraEnabled public String userName;
        @AuraEnabled public Integer OrderCreatedCount;
        @AuraEnabled public Integer OrderSentToERPCount;
        @AuraEnabled public Integer TotalOrderCount;
        
        public OrderDataWrapper( String userId, String userName, Integer OrderCreatedCount, Integer OrderSentToERPCount,Integer TotalOrderCount)
        {
            this.userId = userId;
            this.userName = userName;
            this.OrderCreatedCount = OrderCreatedCount;
            this.OrderSentToERPCount = OrderSentToERPCount;
            this.TotalOrderCount = TotalOrderCount;
        }
    }
    public class log{
        @AuraEnabled
        public date Datecreated{get;set;}
        @AuraEnabled
        public string LogId{get;set;}
        @AuraEnabled
        public String DayStartedTime{get;set;}
        @AuraEnabled
        public String DayEndedTime{get;set;}
        @AuraEnabled
        public date LeaveStartDate{get;set;}
        @AuraEnabled
        public date LeaveEndDate{get;set;}
        
    }
    public class DistributorSalesData {
        @AuraEnabled
        public String distributor { get; set; }
        @AuraEnabled
        public Decimal GrandTotalA { get; set; }
        @AuraEnabled
        public Decimal GrandTotalB { get; set; }
        @AuraEnabled
        public Decimal difference { get; set; }
        
        public DistributorSalesData(String distributor, Decimal block1Sales, Decimal block2Sales, Decimal difference) {
            this.distributor = distributor;
            this.GrandTotalA = block1Sales;
            this.GrandTotalB = block2Sales;
            this.difference = difference;
        }
    }
    public class TopDistributorSalesData {
        @AuraEnabled
        public String distributor { get; set; }
        @AuraEnabled
        public Decimal GrandTotalA { get; set; }
        @AuraEnabled
        public Decimal GrandTotalB { get; set; }
        @AuraEnabled
        public Decimal TotalAmount { get; set; }
        
        public TopDistributorSalesData(String distributor, Decimal block1Sales, Decimal block2Sales, Decimal TotalAmount) {
            this.distributor = distributor;
            this.GrandTotalA = block1Sales;
            this.GrandTotalB = block2Sales;
            this.TotalAmount = TotalAmount;
        }
    }
    public class TargetVsActualData {
        @AuraEnabled
        public String userName { get; set; }
        @AuraEnabled
        public Decimal Target { get; set; }
        @AuraEnabled
        public Decimal Actual { get; set; }
        @AuraEnabled
        public Decimal AchievedPercentage { get; set; }
        @AuraEnabled
        public String ProfileName { get; set; }
        
        public TargetVsActualData(String userName, Decimal Target, Decimal Actual, Decimal AchievedPercentage,string ProfileName) {
            this.userName = userName;
            this.Target = Target;
            this.Actual = Actual;
            this.AchievedPercentage = AchievedPercentage;
            this.ProfileName = ProfileName;
        }
    }
    
    @AuraEnabled
    public static CombinedDataWrapper getUserData(Date startDate, Date endDate, string UsrId, string ReportType,Date startDate2,Date endDate2,string Period){    
        
        CombinedDataWrapper CombinedData = new CombinedDataWrapper(null,null,null,null,null,null,null,null,null,null,null,null);
        
        Id currentuserId = userinfo.getUserId();
        Set<ID> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);
        date endDate1; 
        if(endDate != null)
        {
            endDate1 = endDate.addDays(1);
        }
        
        string Queryval;
        string QueryStartDate;
        string QueryEndDate;
        string Query;
        string startquery = 'SELECT OwnerId UsID, COUNT(Id) countRecords FROM ';
        string endquery = ' WHERE QueryDate__c >= :startDate AND QueryDate__c <= :endDate1 ';
        endquery += (UsrId != '' && UsrId != null) ? 'AND OwnerId = \'' + UsrId + '\'' : '';
        endquery += ' GROUP BY OwnerId';
        
        
        //-----------------------------------------------Report Type = '' ----------------------------------------------------------------
        if(ReportType == ''){
            List<MasterDataWrapper> MasterDataList = new List<MasterDataWrapper>();
            
            Map<String, Integer> attendanceCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsCreatedCountMap = new Map<String, Integer>();
            Map<String, Integer> visitCountMap = new Map<String, Integer>();
            Map<String, Integer> OrderCountMap = new Map<String, Integer>();
            Map<String, Decimal> LeaveCountMap = new Map<String, Decimal>();
            
            
            //Leave Count caluclation
            List<Leave__c> leaveRecords = [SELECT Id,ownerId,OwnerName__c,From_Date__c,To_Date__c FROM Leave__c WHERE 
                                 ((From_Date__c <= :endDate AND To_Date__c >= :startDate) OR
                                 (From_Date__c >= :startDate AND From_Date__c <= :endDate) OR
                                 (To_Date__c >= :startDate AND To_Date__c <= :endDate) )and Approval_Status__c ='Leave Approved'
                                ];
            system.debug('Leave Count==>'+leaveRecords);
            
            // Map<String, Integer> employeeLeaveDays = new Map<String, Integer>();
            for (Leave__c record : leaveRecords) {
                // Calculate the overlap days excluding Sundays
                Date start = (record.From_Date__c > startDate) ? record.From_Date__c : startDate;
                Date endDateval = (record.To_Date__c < endDate) ? record.To_Date__c : endDate;
                
                Integer overlapDays = calculateOverlapDaysExcludingSundays(start, endDateval);
                system.debug('NoDays'+overlapDays);
                if (overlapDays > 0) {	
                    String employeeName = record.ownerId;
                    if (LeaveCountMap.containsKey(employeeName)) {
                        LeaveCountMap.put(employeeName, LeaveCountMap.get(employeeName) + overlapDays);
                    } else {
                        LeaveCountMap.put(employeeName, overlapDays);
                    }
                }
            }

            for (String objName : new List<String>{'Lead__c', 'Daily_Log__c', 'Visit__c', 'Order__c'}){
                Queryval = objName =='Leave__c' ? 'SUM(No_of_Day__c ) countRecords' :'COUNT(Id) countRecords';
                QueryStartDate =  objName =='Leave__c' ? 'From_Date__c' :'QueryDate__c';
                QueryEndDate  = objName =='Leave__c' ? 'To_Date__c' :'QueryDate__c';
                date endDateQuery = endDate;
                
                string Masterstartquery = 'SELECT OwnerId UsID, '+ Queryval +' FROM ';
                string Masterendquery = ' WHERE '+QueryStartDate+' >= :startDate AND '+QueryEndDate+' <= :endDateQuery ';
                Masterendquery += (UsrId != '' && UsrId != null) ? 'AND OwnerId = \'' + UsrId + '\'' : '';
                Masterendquery += ' GROUP BY OwnerId';
                    
                Query = Masterstartquery + objName + Masterendquery;
                List<AggregateResult> records = Database.query(Query);
                
                for (AggregateResult res : records){
                    system.debug('res>> '+res);
                    String userID = (String)res.get('UsID');
                    Decimal recordCountdecimal = (Decimal)res.get('countRecords');
                    Integer recordCount = recordCountdecimal.intValue();
                   
                    
                    switch on objName {
                        when 'Lead__c' {
                            leadsCreatedCountMap.put(userID, leadsCreatedCountMap.containsKey(userID) ? leadsCreatedCountMap.get(userID) + recordCount : recordCount);
                        }
                        when 'Daily_Log__c' {
                            attendanceCountMap.put(userID, attendanceCountMap.containsKey(userID) ? attendanceCountMap.get(userID) + recordCount : recordCount);
                        }
                        when 'Visit__c' {
                            visitCountMap.put(userID, visitCountMap.containsKey(userID) ? visitCountMap.get(userID) + recordCount : recordCount);
                        }
                        when 'Order__c' {
                            orderCountMap.put(userID, orderCountMap.containsKey(userID) ? orderCountMap.get(userID) + recordCount : recordCount);
                        }
                       /* when 'Leave__c' {
                            LeaveCountMap.put(userID, LeaveCountMap.containsKey(userID) ? LeaveCountMap.get(userID) + recordCountdecimal : recordCountdecimal);
                        }*/
                    }
                }
            }
            
            //Output---------
            string OutputQuery = 'select Id, Name,RSM_ZSM_Name__c from user where isactive = true';
            OutputQuery += (UsrId != '' && UsrId != null) ? ' AND Id = \'' + UsrId + '\'' : ' AND Id IN:UserIds';
            OutputQuery+=' order by Name';
            
            //for (user us : [select Id, Name from user where isactive = true and Id IN:UserIds order by Name]) {
            for (user us : Database.query(OutputQuery)) {
                Integer attendanceCount;
                Integer LeadsCreatedCount;
                Integer visitCount;
                Integer OrderCount;
                Decimal LeaveCount;
                
                LeadsCreatedCount = LeadsCreatedCountMap.containsKey(us.Id) ? LeadsCreatedCountMap.get(us.Id) : 0;
                attendanceCount = attendanceCountMap.containsKey(us.Id) ? attendanceCountMap.get(us.Id): 0;
                visitCount = visitCountMap.containsKey(us.Id) ? visitCountMap.get(us.Id) : 0;
                OrderCount = OrderCountMap.containsKey(us.Id) ? OrderCountMap.get(us.Id) : 0;
                LeaveCount = LeaveCountMap.containsKey(us.Id) ? LeaveCountMap.get(us.Id) : 0;
                MasterDataList.add(new MasterDataWrapper(us.Id, us.Name,us.RSM_ZSM_Name__c, attendanceCount, LeadsCreatedCount, visitCount, OrderCount,LeaveCount));
            }
            CombinedData = new CombinedDataWrapper(MasterDataList,null,null,null,null,null,null,null,null,null,null,null);
        }
        
        //-----------------------------------------------Report Type = Lead ----------------------------------------------------------------
        else if(ReportType == 'Lead'){
            List<LeadDataWrapper> LeadDataList = new List<LeadDataWrapper>();
            
            Map<String, Integer> LeadsNewCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsWorkingCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsFollowUpCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsUnqualifiedCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsQualifiedCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsClosedLostCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsClosedWonCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsConvertedCountMap = new Map<String, Integer>();
            Map<String, Integer> LeadsCreatedCountMap = new Map<String, Integer>();
            
            
            // Getting Lead Status Picklist Values---------------
            list<string> LeadStatuspicklistvals = new list<string>();
            Schema.DescribeFieldResult fieldDescribe = Schema.getGlobalDescribe().get('Lead__c').getDescribe().fields.getMap().get('Lead_Status__c').getDescribe();
            if (fieldDescribe.getType() == Schema.DisplayType.PICKLIST) {
                List<Schema.PicklistEntry> picklistValues = fieldDescribe.getPicklistValues();
                for (Schema.PicklistEntry picklistEntry : picklistValues) {
                    if (picklistEntry.isActive()) {
                        LeadStatuspicklistvals.add(picklistEntry.getValue());
                    }
                }
            }
            
            //To get Total Lead Count-------------------------
            Query = startquery + 'Lead__c' + endquery;
            List<AggregateResult> LeadRecords = Database.query(Query);
            for (AggregateResult res : LeadRecords) {
                String userID = (String)res.get('UsID');
                Integer recordCount = (Integer) res.get('countRecords');
                if (LeadsCreatedCountMap.containsKey(userID)) {
                    LeadsCreatedCountMap.put(userID, LeadsCreatedCountMap.get(userID) + recordCount);
                } else {
                    LeadsCreatedCountMap.put(userID, recordCount);
                }
            }
            
            //To get Lead Status Wise Count-------------------------
            Map<String, Map<String, Integer>> picklistValueMap = new Map<String, Map<String, Integer>>();
            for (String pickval : LeadStatuspicklistvals) {
                String LeadQuery = 'SELECT OwnerId UsID, COUNT(Id) countRecords FROM Lead__c WHERE CreatedDate >= :startDate AND CreatedDate <= :endDate1 AND Lead_Status__c = \'' + pickval + '\'';
                LeadQuery += (UsrId != '' && UsrId != null) ? ' AND OwnerId = \'' + UsrId + '\'' : '';
                LeadQuery += ' GROUP BY OwnerId';
                
                List<AggregateResult> OpenLeadRecords = Database.query(LeadQuery);
                Map<String, Integer> userRecordMap = new Map<String, Integer>();
                for (AggregateResult res : OpenLeadRecords) {
                    String userID = (String)res.get('UsID');
                    Integer recordCount = (Integer) res.get('countRecords');                    
                    if (userRecordMap.containsKey(userID)) {
                        userRecordMap.put(userID, userRecordMap.get(userID) + recordCount);
                    } else {
                        userRecordMap.put(userID, recordCount);
                    }
                }
                
                picklistValueMap.put(pickval, userRecordMap);
            }
            for(string pickvals: picklistValueMap.keyset()){
                if(pickvals.equals('New')){
                    LeadsNewCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Working')){
                    LeadsWorkingCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Follow Up')){
                    LeadsFollowUpCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Unqualified')){
                    LeadsUnqualifiedCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Qualified')){
                    LeadsQualifiedCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Closed Lost')){
                    LeadsClosedLostCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Closed Won')){
                    LeadsClosedWonCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Converted')){
                    LeadsConvertedCountMap = picklistValueMap.get(pickvals);
                }
               
            }
            
           
            
            //Output---------
            string OutputQuery = 'select Id, Name from user where isactive = true';
            OutputQuery += (UsrId != '' && UsrId != null) ? ' AND Id = \'' + UsrId + '\'' : ' AND Id IN:UserIds';
            OutputQuery+=' order by Name';

            for (user us : Database.query(OutputQuery)) {
                Integer LeadsNewCount;
                Integer LeadsWorkingCount;
                Integer LeadsFollowUpCount;
                Integer LeadsUnqualifiedCount;
                Integer LeadsQualifiedCount;
                Integer LeadsClosedLostCount;
                Integer LeadsClosedWonCount;
                Integer LeadsConvertedCount;
                Integer LeadsCreatedCount;
                
                LeadsNewCount = LeadsNewCountMap.containsKey(us.Id) ? LeadsNewCountMap.get(us.Id) : 0;
                LeadsWorkingCount = LeadsWorkingCountMap.containsKey(us.Id) ? LeadsWorkingCountMap.get(us.Id) : 0;
                LeadsFollowUpCount = LeadsFollowUpCountMap.containsKey(us.Id) ? LeadsFollowUpCountMap.get(us.Id) : 0;
                LeadsUnqualifiedCount = LeadsUnqualifiedCountMap.containsKey(us.Id) ? LeadsUnqualifiedCountMap.get(us.Id) : 0;
                LeadsQualifiedCount = LeadsQualifiedCountMap.containsKey(us.Id) ? LeadsQualifiedCountMap.get(us.Id) : 0;
                LeadsClosedLostCount = LeadsClosedLostCountMap.containsKey(us.Id) ? LeadsClosedLostCountMap.get(us.Id) : 0;
                LeadsClosedWonCount = LeadsClosedWonCountMap.containsKey(us.Id) ? LeadsClosedWonCountMap.get(us.Id) : 0;
                LeadsConvertedCount = LeadsConvertedCountMap.containsKey(us.Id) ? LeadsConvertedCountMap.get(us.Id) : 0;
                LeadsCreatedCount = LeadsCreatedCountMap.containsKey(us.Id) ? LeadsCreatedCountMap.get(us.Id) : 0;
                
                LeadDataList.add(new LeadDataWrapper(us.Id, us.Name, LeadsCreatedCount,LeadsNewCount, LeadsWorkingCount, LeadsFollowUpCount,LeadsUnqualifiedCount,LeadsQualifiedCount,LeadsClosedLostCount,LeadsClosedWonCount,LeadsConvertedCount));
            }
            CombinedData = new CombinedDataWrapper(null,LeadDataList,null,null,null,null,null,null,null,null,null,null);
        }
        
        //-----------------------------------------------Report Type = Visit ---------------------------------------------------------------
        else if(ReportType == 'Visit'){
            List<VisitDataWrapper> VisitDataList = new List<VisitDataWrapper>();
            
            Map<String, Integer> TotalVisitCountMap = new Map<String, Integer>();
            Map<String, Integer> PlannedVisitCountMap = new Map<String, Integer>();
            Map<String, Integer> InProgressVisitCountMap = new Map<String, Integer>();
            Map<String, Integer> CompletedVisitCountMap = new Map<String, Integer>();
            Map<String, Integer> MissedVisitCountMap = new Map<String, Integer>();
            
            // Getting Lead Status Picklist Values---------------
            list<string> VisitStatuspicklistvals = new list<string>();
            Schema.DescribeFieldResult fieldDescribe1 = Schema.getGlobalDescribe().get('Visit__c').getDescribe().fields.getMap().get('Status__c').getDescribe();
            if (fieldDescribe1.getType() == Schema.DisplayType.PICKLIST) {
                List<Schema.PicklistEntry> picklistValues1 = fieldDescribe1.getPicklistValues();
                for (Schema.PicklistEntry picklistEntry : picklistValues1) {
                    if (picklistEntry.isActive()) {
                        VisitStatuspicklistvals.add(picklistEntry.getValue());
                    }
                }
            }
            
            //To get Total Visit Count-------------------------
            Query = startquery + 'Visit__c' + endquery;
            List<AggregateResult> OppRecords = Database.query(Query);
            for (AggregateResult res : OppRecords){
                String userID = (String)res.get('UsID');
                Integer recordCount = (Integer) res.get('countRecords');
                if (TotalVisitCountMap.containsKey(userID)) {
                    TotalVisitCountMap.put(userID, TotalVisitCountMap.get(userID) + recordCount);
                } else {
                    TotalVisitCountMap.put(userID, recordCount);
                }
            }
            
            //To get Visit Status Wise Count-------------------------
            Map<String, Map<String, Integer>> picklistValueMap = new Map<String, Map<String, Integer>>();
            for (String pickval : VisitStatuspicklistvals) {
                String VisitQuery = 'SELECT OwnerId UsID, COUNT(Id) countRecords FROM Visit__c WHERE QueryDate__c >= :startDate AND QueryDate__c <= :endDate1 AND Status__c = \'' + pickval + '\'';
                VisitQuery += (UsrId != '' && UsrId != null) ? ' AND OwnerId = \'' + UsrId + '\'' : '';
                VisitQuery += ' GROUP BY OwnerId';
                
                List<AggregateResult> VisitRecords = Database.query(VisitQuery);
                Map<String, Integer> userRecordMap = new Map<String, Integer>();
                for (AggregateResult res : VisitRecords) {
                    String userID = (String)res.get('UsID');
                    Integer recordCount = (Integer) res.get('countRecords');
                    
                    if (userRecordMap.containsKey(userID)) {
                        userRecordMap.put(userID, userRecordMap.get(userID) + recordCount);
                    } else {
                        userRecordMap.put(userID, recordCount);
                    }
                }
                
                picklistValueMap.put(pickval, userRecordMap);
            }
            for(string pickvals: picklistValueMap.keyset()){
                if(pickvals.equals('Planned')){
                    PlannedVisitCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('In Progress')){
                    InProgressVisitCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Completed')){
                    CompletedVisitCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Missed')){
                    MissedVisitCountMap = picklistValueMap.get(pickvals);
                }
                
            }
            
            
            
            //Output-----------
            string OutputQuery = 'select Id, Name from user where isactive = true';
            OutputQuery += (UsrId != '' && UsrId != null) ? ' AND Id = \'' + UsrId + '\'' : ' AND Id IN:UserIds';
            OutputQuery+=' order by Name';
            
            for (user us : Database.query(OutputQuery)) {
                Integer TotalVisitCount;
                Integer PlannedVisitCount;
                Integer InProgressVisitCount;
                Integer CompletedVisitCount;
                Integer MissedVisitCount;
                
                TotalVisitCount = TotalVisitCountMap.containsKey(us.Id) ? TotalVisitCountMap.get(us.Id) : 0;
                PlannedVisitCount = PlannedVisitCountMap.containsKey(us.Id) ? PlannedVisitCountMap.get(us.Id) : 0;
                InProgressVisitCount = InProgressVisitCountMap.containsKey(us.Id) ? InProgressVisitCountMap.get(us.Id) : 0;
                CompletedVisitCount = CompletedVisitCountMap.containsKey(us.Id) ? CompletedVisitCountMap.get(us.Id) : 0;
                MissedVisitCount = MissedVisitCountMap.containsKey(us.Id) ? MissedVisitCountMap.get(us.Id) : 0;
                
                VisitDataList.add(new VisitDataWrapper(us.Id, us.Name, TotalVisitCount, PlannedVisitCount, InProgressVisitCount, CompletedVisitCount, MissedVisitCount));
            }
            CombinedData = new CombinedDataWrapper(null,null,VisitDataList,null,null,null,null,null,null,null,null,null);
        }
        
        //-----------------------------------------------Report Type = Order ----------------------------------------------------------------
        else if(ReportType == 'Order'){
            List<OrderDataWrapper> OrderDataList = new List<OrderDataWrapper>();
            
            Map<String, Integer> OrderCreatedCountMap = new Map<String, Integer>();
            Map<String, Integer> OrderSentToERPCountMap = new Map<String, Integer>();
            Map<String, Integer> TotalOrderCountMap = new Map<String, Integer>();
            
            // Getting Lead Status Picklist Values---------------
            list<string> OrderStatuspicklistvals = new list<string>();
            Schema.DescribeFieldResult fieldDescribe1 = Schema.getGlobalDescribe().get('Order__c').getDescribe().fields.getMap().get('Order_Status__c').getDescribe();
            if (fieldDescribe1.getType() == Schema.DisplayType.PICKLIST) {
                List<Schema.PicklistEntry> picklistValues1 = fieldDescribe1.getPicklistValues();
                for (Schema.PicklistEntry picklistEntry : picklistValues1) {
                    if (picklistEntry.isActive()) {
                        OrderStatuspicklistvals.add(picklistEntry.getValue());
                    }
                }
            }
            
            //To get Total Order Count-------------------------
            Query = startquery + 'Order__c' + endquery;
            List<AggregateResult> OppRecords = Database.query(Query);
            for (AggregateResult res : OppRecords){
                String userID = (String)res.get('UsID');
                Integer recordCount = (Integer) res.get('countRecords');
                if (TotalOrderCountMap.containsKey(userID)) {
                    TotalOrderCountMap.put(userID, TotalOrderCountMap.get(userID) + recordCount);
                } else {
                    TotalOrderCountMap.put(userID, recordCount);
                }
            }
            
            //To get Order Status Wise Count-------------------------
            Map<String, Map<String, Integer>> picklistValueMap = new Map<String, Map<String, Integer>>();
            for (String pickval : OrderStatuspicklistvals) {
                String OrderQuery = 'SELECT OwnerId UsID, COUNT(Id) countRecords FROM Order__c WHERE CreatedDate >= :startDate AND CreatedDate <= :endDate1 AND Order_Status__c = \'' + pickval + '\'';
                OrderQuery += (UsrId != '' && UsrId != null) ? ' AND OwnerId = \'' + UsrId + '\'' : '';
                OrderQuery += ' GROUP BY OwnerId';
                
                List<AggregateResult> OrderRecords = Database.query(OrderQuery);
                Map<String, Integer> userRecordMap = new Map<String, Integer>();
                for (AggregateResult res : OrderRecords) {
                    String userID = (String)res.get('UsID');
                    Integer recordCount = (Integer) res.get('countRecords');
                    if (userRecordMap.containsKey(userID)) {
                        userRecordMap.put(userID, userRecordMap.get(userID) + recordCount);
                    } else {
                        userRecordMap.put(userID, recordCount);
                    }
                }
                
                picklistValueMap.put(pickval, userRecordMap);
            }
            for(string pickvals: picklistValueMap.keyset()){
                if(pickvals.equals('Order Created')){
                    OrderCreatedCountMap = picklistValueMap.get(pickvals);
                }
                else if(pickvals.equals('Order Sent to ERP')){
                    OrderSentToERPCountMap = picklistValueMap.get(pickvals);
                }
               
            }
            
            
            
            //Output-----------
            string OutputQuery = 'select Id, Name from user where isactive = true';
            OutputQuery += (UsrId != '' && UsrId != null) ? ' AND Id = \'' + UsrId + '\'' : ' AND Id IN:UserIds';
            OutputQuery +=' order by Name';
            
            for (user us : Database.query(OutputQuery)) {
                Integer OrderCreatedCount;
                Integer OrderSentToERPCount;
                Integer TotalOrderCount;
                
                OrderCreatedCount = OrderCreatedCountMap.containsKey(us.Id) ? OrderCreatedCountMap.get(us.Id) : 0;
                OrderSentToERPCount = OrderSentToERPCountMap.containsKey(us.Id) ? OrderSentToERPCountMap.get(us.Id) : 0;
                TotalOrderCount = TotalOrderCountMap.containsKey(us.Id) ? TotalOrderCountMap.get(us.Id) : 0;
                
                OrderDataList.add(new OrderDataWrapper(us.Id, us.Name, OrderCreatedCount, OrderSentToERPCount, TotalOrderCount));
            }
            CombinedData = new CombinedDataWrapper(null,null,null,OrderDataList,null,null,null,null,null,null,null,null);
        }
        
        //-----------------------------------------------Report Type = Attendence ------------------------------------------------------------       
        else if(ReportType == 'Attendence'){
            //For Adding Leaves and Dailylogs Separately
            list<log> logs=new list<log>();   
            
            //For Combing leaves and Dailylogs 
            list<log> logscombined=new list<log>();   
            
            list<Daily_Log__c> da=[select id, Name,	Day_ended_time__c,Day_started_time__c,createddate from Daily_Log__c where Ownerid=:UsrId and (QueryDate__c>=:startDate and  QueryDate__c<=:endDate)];
            list<Leave__c> le= [select id, Name,From_Date__c,To_Date__c,createddate,Approval_Status__c from Leave__c where Ownerid=:UsrId and 
                                Approval_Status__c ='Leave Approved' and
                                ( (From_Date__c <= :endDate AND To_Date__c >= :startDate) OR
                                 (From_Date__c >= :startDate AND From_Date__c <= :endDate) OR
                                 (To_Date__c >= :startDate AND To_Date__c <= :endDate))];
            
            //dailylogs
            for(Daily_Log__c d:da){
                log l=new log();
                l.Datecreated=(d.createddate).date(); 	
                l.LogId=d.name;
               
                
                // Handling DayStartedTime
                if (d.Day_started_time__c != null) {
                    Datetime DayStartedTime1 = Datetime.valueOf(d.Day_started_time__c);
                    l.DayStartedTime = DayStartedTime1.format('yyyy-MM-dd h:mm:ss a'); 
                } else {
                    l.DayStartedTime = ''; // or any default value you want to set
                }
                
                // Handling DayEndedTime
                if (d.Day_ended_time__c != null) {
                    Datetime endedDateTime = Datetime.valueOf(d.Day_ended_time__c);
                    l.DayEndedTime = endedDateTime.format('yyyy-MM-dd h:mm:ss a'); 
                } else {
                    l.DayEndedTime = ''; // or any default value you want to set
                }

                logs.add(l);
            }
            //For Leaves
            for(Leave__c lt:le){
                log l=new log();
                l.Datecreated=lt.From_Date__c; 	
                l.LogId=lt.name;
                l.LeaveStartDate=lt.From_Date__c;
                l.LeaveEndDate=lt.To_Date__c;
                logs.add(l);
            }
            //Combing both 
            for(log ltd:logs){ 
                
                log l=new log();
                l.Datecreated=ltd.Datecreated; 	
                l.LogId=ltd.LogId;
                l.DayStartedTime=ltd.DayStartedTime;
                l.DayEndedTime=ltd.DayEndedTime;
                l.LeaveStartDate=ltd.LeaveStartDate;
                l.LeaveEndDate=ltd.LeaveEndDate;
                logscombined.add(l);
                
            }       
         

         
            
            CombinedData = new CombinedDataWrapper(null,null,null,null,logscombined,null,null,null,null,null,null,null);
        }
        
        //-----------------------------------------------Report Type = Degrowing Distributors ------------------ ----------------------------
        else if(ReportType == 'Degrowing Distributors')
        {
            List<DistributorSalesData> combinedResults = new List<DistributorSalesData>();
            
            try {
                // Aggregate Query for Block 1 Sales
                List<AggregateResult> block1Sales = [
                    SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                    FROM Invoice__c
                    WHERE Invoice_Date__c >= :startDate AND Invoice_Date__c <= :endDate
                    GROUP BY Store__r.Name
                ];
                
                // Aggregate Query for Block 2 Sales
                List<AggregateResult> block2Sales = [
                    SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                    FROM Invoice__c
                    WHERE Invoice_Date__c >= :startDate2 AND Invoice_Date__c <= :endDate2
                    GROUP BY Store__r.Name
                ];
                
                // Map to store block 1 sales by distributor
                Map<String, Decimal> distributorToBlock1Sales = new Map<String, Decimal>();
                for (AggregateResult ar : block1Sales) {
                    distributorToBlock1Sales.put((String) ar.get('distributor'), (Decimal) ar.get('totalSales'));
                }
                
                // Map to store block 2 sales by distributor
                Map<String, Decimal> distributorToBlock2Sales = new Map<String, Decimal>();
                for (AggregateResult ar : block2Sales) {
                    distributorToBlock2Sales.put((String) ar.get('distributor'), (Decimal) ar.get('totalSales'));
                }
                
                // Combine results ensuring all block 1 and block 2 sales are included
                Set<String> allDistributors = new Set<String>();
                allDistributors.addAll(distributorToBlock1Sales.keySet());
                allDistributors.addAll(distributorToBlock2Sales.keySet());
                
                for (String distributor : allDistributors) {
                    Decimal block1Sale = distributorToBlock1Sales.containsKey(distributor) ? distributorToBlock1Sales.get(distributor) : 0;
                    Decimal block2Sale = distributorToBlock2Sales.containsKey(distributor) ? distributorToBlock2Sales.get(distributor) : 0;
                    Decimal difference =  block2Sale-block1Sale;
                    
                    // Create a new DistributorSalesData for combined data
                    combinedResults.add(new DistributorSalesData(distributor, block1Sale, block2Sale, difference));
                }
                
                String year1 = String.valueOf(startDate.year());
                Integer month1 = startDate.month();
                String monthName1 = getMonthName(month1);
                
                String year21 = String.valueOf(endDate.year());
                Integer month21 = endDate.month();
                String monthName21 = getMonthName(month21);
                
                String Block1Name = startDate.day()+'/'+monthName1 + '/' + year1 +' To '+ endDate.day()+'/'+monthName21+'/'+year21;
                
                String year2 = String.valueOf(startDate2.year());
                Integer month2 = startDate2.month();
                String monthName2 = getMonthName(month2);
                
                String year22 = String.valueOf(endDate2.year());
                Integer month22= endDate2.month();
                String monthName22= getMonthName(month22);
                
                String Block2Name = startDate2.day()+'/'+monthName2 + '/' + year2 +' To '+ endDate2.day()+'/'+monthName22+'/'+year22;
                
                CombinedData = new CombinedDataWrapper(null,null,null,null,null,combinedResults,Block1Name,Block2Name,null,null,null,null);
            } catch (Exception e) {
                System.debug('Exception occurred: ' + e.getMessage());
                throw e;
            }
        }
        
		//-----------------------------------------------Report Type = Top Perfoemers -------------------------------------------------------
        else if(ReportType == 'Top Performers')
        {
            List<TopDistributorSalesData> combinedResults = new List<TopDistributorSalesData>();
            
            try {
                // Aggregate Query for Block 1 Sales
                List<AggregateResult> block1Sales = [
                    SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                    FROM Invoice__c
                    WHERE Invoice_Date__c >= :startDate AND Invoice_Date__c <= :endDate
                    GROUP BY Store__r.Name
                ];
                
                // Aggregate Query for Block 2 Sales
                List<AggregateResult> block2Sales = [
                    SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                    FROM Invoice__c
                    WHERE Invoice_Date__c >= :startDate2 AND Invoice_Date__c <= :endDate2
                    GROUP BY Store__r.Name
                ];
                
                // Map to store block 1 sales by distributor
                Map<String, Decimal> distributorToBlock1Sales = new Map<String, Decimal>();
                for (AggregateResult ar : block1Sales) {
                    distributorToBlock1Sales.put((String) ar.get('distributor'), (Decimal) ar.get('totalSales'));
                }
                
                // Map to store block 2 sales by distributor
                Map<String, Decimal> distributorToBlock2Sales = new Map<String, Decimal>();
                for (AggregateResult ar : block2Sales) {
                    distributorToBlock2Sales.put((String) ar.get('distributor'), (Decimal) ar.get('totalSales'));
                }
                
                // Combine results ensuring all block 1 and block 2 sales are included
                Set<String> allDistributors = new Set<String>();
                allDistributors.addAll(distributorToBlock1Sales.keySet());
                allDistributors.addAll(distributorToBlock2Sales.keySet());
                
                for (String distributor : allDistributors) {
                    Decimal block1Sale = distributorToBlock1Sales.containsKey(distributor) ? distributorToBlock1Sales.get(distributor) : 0;
                    Decimal block2Sale = distributorToBlock2Sales.containsKey(distributor) ? distributorToBlock2Sales.get(distributor) : 0;
                    Decimal TotalAmount = block1Sale + block2Sale;
                    
                    // Create a new TopDistributorSalesData for combined data
                    combinedResults.add(new TopDistributorSalesData(distributor, block1Sale, block2Sale, TotalAmount));
                }
                
                String year1 = String.valueOf(startDate.year());
                Integer month1 = startDate.month();
                String monthName1 = getMonthName(month1);
                
                String year21 = String.valueOf(endDate.year());
                Integer month21 = endDate.month();
                String monthName21 = getMonthName(month21);
                
                String Block1Name = startDate.day() + '/' + monthName1 + '/' + year1 + ' To ' + endDate.day() + '/' + monthName21 + '/' + year21;
                
                String year2 = String.valueOf(startDate2.year());
                Integer month2 = startDate2.month();
                String monthName2 = getMonthName(month2);
                
                String year22 = String.valueOf(endDate2.year());
                Integer month22 = endDate2.month();
                String monthName22 = getMonthName(month22);
                
                String Block2Name = startDate2.day() + '/' + monthName2 + '/' + year2 + ' To ' + endDate2.day() + '/' + monthName22 + '/' + year22;
                
                CombinedData = new CombinedDataWrapper(null, null, null, null, null, null, Block1Name, Block2Name, combinedResults,null,null,null);
            } catch (Exception e) {
                System.debug('Exception occurred: ' + e.getMessage());
                throw e;
            }
        }
        
        //-----------------------------------------------Report Type = TargetVsActual -------------------------------------------------------
        
        else if(ReportType == 'Target Vs Actual')
        {
            List<TopDistributorSalesData> combinedResults = new List<TopDistributorSalesData>();
            
            try {
                
                string targetLogic =[select id from Target_Logic__c where Name=: label.TargetLogicName].id;
                
                
                
                set<Id> AllManagerSubordinates = new  set<Id>();  
                Map<String, List<User>> managerASMASO = new Map<String, List<User>>();
                //Getting All ASO Users
                List<User> ASM_ASO = [SELECT Id, Name, RSM_ZSM__c,Profile.Name  FROM User  WHERE IsActive = true AND Profile.Name IN ('Area Sales Officer', 'Area Sales Manager')
                                      ORDER BY Name DESC
                                     ];
                //Here We are getting map like RSM-- All Subordinates of RSM
                for (User u : ASM_ASO) {
                    AllManagerSubordinates.add(u.id);
                    if (managerASMASO.containsKey(u.RSM_ZSM__c)) {
                        managerASMASO.get(u.RSM_ZSM__c).add(u);
                    } else {
                        managerASMASO.put(u.RSM_ZSM__c, new List<User>{u});
                    }
                }
                
                string profileNameVal = [select Profile.Name from User where id =: currentuserId].Profile.Name;
                list<user> RSM_ZSM_UserList= new  list<user>();
                if(profileNameVal == 'Zonal Sales Manager' || profileNameVal == 'Regional Sales Manager')
                {
                    RSM_ZSM_UserList =  [select Id,Name,Profile.Name from User where isActive = true AND 
                                         Profile.Name IN ('Regional Sales Manager', 'Zonal Sales Manager') and id= :currentuserId
                                         ORDER BY Name DESC];
                }
                else
                {
                     RSM_ZSM_UserList =  [select Id,Name,Profile.Name from User where isActive = true AND 
                                         Profile.Name IN ('Regional Sales Manager', 'Zonal Sales Manager') 
                                         ORDER BY Name DESC];
                }
                
                
                
                list<User> userlist2 = new list<User>();
                for(User us : RSM_ZSM_UserList)
                {
                    userlist2.add(us);   
                    AllManagerSubordinates.add(us.id);
                    if(managerASMASO.containskey(us.id))
                    {
                        userlist2.addAll(managerASMASO.get(us.id));
                    }
                    
                }
                
                
                
                Set<Id> ownerIds = new Set<Id>();
                system.debug('UsrId'+UsrId);
                if(UsrId != '' && UsrId != null)
                {
                    //ownerIds.add(UsrId);
                    ownerIds = RoleHeirarchyUtility.getRoleSubordinateUsers(UsrId);
                }
                else
                {
                    ownerIds.addAll(AllManagerSubordinates);
                }
                
                
                // Perform the query without grouping
                List<Target_Item__c> targetItems = [
                    SELECT RSM_ZSM__c, Target_Value__c, Actual_Value__c,OwnerId
                    FROM Target_Item__c
                    WHERE Target_Logic__c = :targetLogic AND Target__r.Period__c = :Period AND RSM_ZSM__c IN :ownerIds and Account__c = null
                    order by Profile_sort_Number__c desc
                ];
                system.debug('TargetItems==>'+targetItems);
                system.debug('TargetItems==>'+targetItems.size());
                
                
                //For RSM TargetValues
                Map<Id, Decimal> targetValueMap = new Map<Id, Decimal>();
                Map<Id, Decimal> actualValueMap = new Map<Id, Decimal>();
                // Loop through the results and perform the aggregation in Apex
                for (Target_Item__c item : targetItems) {
                    Id rsmZsmId = item.RSM_ZSM__c;
                   
                    Decimal targetValue = item.Target_Value__c != null ? item.Target_Value__c : 0;
                    Decimal actualValue = item.Actual_Value__c != null ? item.Actual_Value__c : 0;
                    
                    if (!targetValueMap.containsKey(rsmZsmId)) {
                        targetValueMap.put(rsmZsmId, targetValue);
                        actualValueMap.put(rsmZsmId, actualValue);
                    } else {
                        targetValueMap.put(rsmZsmId, targetValueMap.get(rsmZsmId) + targetValue);
                        actualValueMap.put(rsmZsmId, actualValueMap.get(rsmZsmId) + actualValue);
                    }
                } 
                
                
                
               //ASO ASM Target Values 
                Map<Id, Decimal> targetValueMapSub = new Map<Id, Decimal>();
                Map<Id, Decimal> actualValueMapSub = new Map<Id, Decimal>();
               
                List<AggregateResult> targetItemAggregates = [
                    SELECT OwnerId, SUM(Target_Value__c) totalTargetValue, SUM(Actual_Value__c) totalActualValue
                    FROM Target_Item__c
                    WHERE Target_Logic__c = :targetLogic AND Target__r.Period__c = :Period AND OwnerId IN :ownerIds AND Account__c = null
                    GROUP BY OwnerId
                  
                ];
            
                
                // Populate the maps with the results from the aggregate query
                for (AggregateResult ar : targetItemAggregates) {
                    Id ownerId = (Id) ar.get('OwnerId');
                    Decimal totalTargetValue = (Decimal) ar.get('totalTargetValue');
                    Decimal totalActualValue = (Decimal) ar.get('totalActualValue');
                    
                    if (ownerId != null) {
                        // Ensure 'totalTargetValue' and 'totalActualValue' are not null before putting them in the maps
                        targetValueMapSub.put(ownerId, totalTargetValue != null ? totalTargetValue :0);
                        actualValueMapSub.put(ownerId, totalActualValue != null ? totalActualValue : 0);
                    } else {
                        // Handle null ownerId if necessary (optional)
                        System.debug('Null OwnerId found in aggregate result: ' + ar);
                    }
                }
                
                
                decimal TotalTarget = 0;
                decimal TotalActual = 0;
                
                
                List<TargetVsActualData> TargetVsActualData = new List<TargetVsActualData>();
                for (user us : userlist2 ) {
                    string userName = us.Name;
                        
                    
                    system.debug('usName'+us.Name);
                    decimal Target;
                    decimal Actual;
                    decimal AchievedPercentage;
                    string profileName = '';
                    decimal Target1;
                    decimal Actual1;
                    decimal AchievedPercentage1;
                    
                    
                    
                    if(UsrId != '' && UsrId != null)
                    {
                        Target = targetValueMapSub.containsKey(us.Id) ? targetValueMapSub.get(us.Id) : 0;
                        Actual = actualValueMapSub.containsKey(us.Id) ? actualValueMapSub.get(us.Id) : 0;
                        TotalTarget+=Target;
                        TotalActual+=Actual;
                    }
                    else
                    {
                        if(us.Profile.Name == 'Regional Sales Manager' || us.Profile.Name == 'Zonal Sales Manager')
                        {
                            
                            List<String> words =  us.Profile.Name.split(' ');
                            String profileNamesShortForm = String.join(new List<String>{
                                words[0].substring(0, 1),
                                    words.size() > 1 ? words[1].substring(0, 1) : '',
                                        words.size() > 2 ? words[2].substring(0, 1) : '',
                                            words.size() > 3 ? words[3].substring(0, 1) : ''
                                                }, '');
                            
                            userName = us.Name +' ('+profileNamesShortForm+') & Team';
                            
                            
                            Target = targetValueMap.containsKey(us.Id) ? targetValueMap.get(us.Id) : 0;
                            Actual = actualValueMap.containsKey(us.Id) ? actualValueMap.get(us.Id) : 0;
                            TotalTarget+=Target;
                            TotalActual+=Actual;
                            profileName = us.Profile.Name;
                        }
                        else
                        {
                            Target = targetValueMapSub.containsKey(us.Id) ? targetValueMapSub.get(us.Id) : 0;
                            Actual = actualValueMapSub.containsKey(us.Id) ? actualValueMapSub.get(us.Id) : 0;
                        }
                    }
                    
                    AchievedPercentage = Actual == 0 ?  0 : (Actual/Target)*100;
                    
                    if(Target > 0 )
                    {
                        
                        TargetVsActualData.add(new TargetVsActualData(userName, Target,Actual, AchievedPercentage,profileName));
                        if((us.Profile.Name == 'Regional Sales Manager' || us.Profile.Name == 'Zonal Sales Manager') && (UsrId==null || UsrId==''))
                        {
                            Target1 = targetValueMapSub.containsKey(us.Id) ? targetValueMapSub.get(us.Id) : 0;
                            Actual1 = actualValueMapSub.containsKey(us.Id) ? actualValueMapSub.get(us.Id) : 0;
                            AchievedPercentage1 = Actual1 == 0 ?  0 : (Actual1/Target1)*100;
                            
                            if(Target1> 0 )
                            {
                                 TargetVsActualData.add(new TargetVsActualData(us.Name, Target1,Actual1, AchievedPercentage1,'Sub'));
                            }
                        }
                    }
                    
                }
                decimal TotalAchievedPercentage = TotalActual == 0 ?  0 : (TotalActual/TotalTarget)*100;
                TargetVsActualData.add(new TargetVsActualData('Total', TotalTarget,TotalActual, TotalAchievedPercentage,'Total'));
                CombinedData = new CombinedDataWrapper(null, null, null, null, null, null, null, null, null,TargetVsActualData,TotalTarget,TotalActual);
                
                
                
            } catch (Exception e) {
                System.debug('Exception occurred: ' + e.getMessage());
                throw e;
            }
        }
        

        return CombinedData;
    }
    public static String getMonthName(Integer monthNumber) {
        String monthName = '';
        switch on monthNumber {
            when 1{
                monthName = 'JAN';
            }
            when 2{
                monthName = 'FEB';
            }
            when 3{
                monthName = 'MARCH';
            }
            when 4{
                monthName = 'APRIL';
            }
            when 5{
                monthName = 'MAY';
            }
            when 6{
                monthName = 'JUNE';
            }
            when 7{
                monthName = 'JULY';
            }
            when 8{
                monthName = 'AUG';
            }
            when 9{
                monthName = 'SEPT';
            }
            when 10{
                monthName = 'OCT';
            }
            when 11{
                monthName = 'NOV';
            }
            when 12{
                monthName = 'DEC';
            }
        }
        return monthName;
    }
    // Helper method to calculate overlap days excluding Sundays
    public static Integer calculateOverlapDaysExcludingSundays(Date startDate, Date endDate) {
        Integer overlapDays = 0;
        while (startDate <= endDate) {
            // Convert Date to DateTime and get the day of the week
            Datetime dt = Datetime.newInstance(startDate.year(), startDate.month(), startDate.day());
            String dayOfWeek = dt.format('EEEE'); // This returns 'Monday', 'Tuesday', etc.
            
            // Check if the day of the week is not Sunday
            if (dayOfWeek != 'Sunday') {
                overlapDays++;
            }
            startDate = startDate.addDays(1);
        }
        return overlapDays;
    }
    
    public class userWrap{
        @AuraEnabled
        public string userName{set;get;}
        @AuraEnabled
        public string Ids{set;get;}
        @AuraEnabled
        public string ProfileName{set;get;}
        
    }
    public class databox{
        @AuraEnabled public  List<period__c>  Periods;
        @AuraEnabled public  string ProfileName;
    }
    
    @AuraEnabled
    public static List<userWrap> getUserList(){
        List<userWrap> users = new List<userWrap>();
        Id currentuserId = userinfo.getUserId();
        
        Set<ID> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);    //get all subordinates
        
        for (User UserDe: [select Id,Name,Profile.Name from User WHERE isactive = true and id in:UserIds order by 	Heirarchial_Number__c]){
            //for (User UserDe: [select Id,Name from User WHERE isactive = true order by Name]){    
            userWrap us =new userWrap();
            us.Ids = UserDe.Id;
            us.userName = UserDe.Name;
            us.ProfileName= UserDe.Profile.Name;
            users.add(us);
        }
        system.debug('userlist '+users);
        return users;
    }
    @AuraEnabled
    public static databox GetAllData(){
        databox dx = new databox();
        Id currentuserId = userinfo.getUserId();
        user us = [select id, Profile.Name from User where id=:userinfo.getUserId() limit 1];
        dx.ProfileName = us.Profile.Name;

        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        //Date startYear = Date.newInstance(currentYear, 4, 1);
        Date startYear = Date.newInstance(currentDatetime.year(), cuMonth-1, 1);      
        Date endYear = Date.newInstance(currentYear+1, 3, 31);
        dx.Periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear order by Start_Date__c ];
       
        return dx;
    }
    
    
}