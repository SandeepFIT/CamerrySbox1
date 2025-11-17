public class MassApprovalRejectionController {
    /**
	* Apex class for handling Bulk Approval/Rejection of Records.
	* @Updated By: Durga Prasad K (FTP)
	* @date 08/05/2024
	*/ 
    //Wrapper class to store the column values of data table
    public class SubmittedRecordsWrapper{
        //Related to All
        @AuraEnabled public Id workItemId;
        @AuraEnabled public String recordId;
        @AuraEnabled public String comments;
        @AuraEnabled public String relatedTo;
        @AuraEnabled public String recordName;
        @AuraEnabled public String submittedBy;
        @AuraEnabled public String submittedById;
        @AuraEnabled public Date submittedDate;
        @AuraEnabled public String recType;
        @AuraEnabled public String customerName;
        //Lead
        @AuraEnabled public String State;
        @AuraEnabled public String District;
        @AuraEnabled public String Email;
        @AuraEnabled public String Route;
        @AuraEnabled public String LeadComments;
        @AuraEnabled public String LeadPreferance;
        @AuraEnabled public String Mobile;
        @AuraEnabled public String LeadType;
        @AuraEnabled public String LeadCategory;
        //Expense
        @AuraEnabled public Date expenseDate;
        @AuraEnabled public Date expenseFromDate;
        @AuraEnabled public Date expenseToDate;
        @AuraEnabled public string expenseType;
        @AuraEnabled public String expenseComments;
        @AuraEnabled public Decimal TotalExpense;
        @AuraEnabled public Decimal TaAmount;
        @AuraEnabled public Decimal DaAmount;
        @AuraEnabled public Decimal otherAmount;
        //Beat
        @AuraEnabled public String Year;
        @AuraEnabled public String Month;
        @AuraEnabled public Date BeatStartDate;
        @AuraEnabled public Date BeatEndDate;
         //Leave
        @AuraEnabled public Date leaveFromDate;
        @AuraEnabled public Date leaveToDate;
        @AuraEnabled public String leaveType;
        @AuraEnabled public Decimal leaveDays;
        //Scheme
        @AuraEnabled public Decimal TotalQuantityMonthly;
        @AuraEnabled public Decimal TotalQuantityQuarterly;
        @AuraEnabled public Decimal TotalQuantity;
        @AuraEnabled public Decimal TotalQuantityInvoice;
        @AuraEnabled public Decimal IncentiveAmount;
        //@AuraEnabled public String Year;
        //@AuraEnabled public String Period;
        @AuraEnabled public String PeriodName;
    } 
    public static String getObjectName(String recordId){
        //To get the label of the object name using Schema methods
        String keyPrefix = recordId.subString(0,3);
        String objectName = '';
        Map<String,Schema.SObjectType> sobjectTypeMap = Schema.getGlobalDescribe();
        for(String obj : sobjectTypeMap.keySet()){
            Schema.DescribeSObjectResult sobjectResult = sobjectTypeMap.get(obj).getDescribe();
            if(sobjectResult != null && sobjectResult.getKeyPrefix() != null && sobjectResult.getKeyPrefix().equals(keyPrefix)){
                objectName = sobjectResult.getLabel();
                break;
            }
        }
        system.debug(objectName);
        return objectName;
    }
    
    //Method to fetch all the records which are submitted for approval All Records when Related to not selected
    @AuraEnabled
    public static List<SubmittedRecordsWrapper> getSubmittedRecords(){
        List<SubmittedRecordsWrapper> lstSubmissionWrapper = new List<SubmittedRecordsWrapper>();
        // Process instance stores the info of records submitted for approval,
        // Process instance work item are the records an approver sees while approving/rejecting, 
        // Process instance step stores approved/rejected record including approval/rejection comments
        for(ProcessInstance ps : [SELECT Id,TargetObjectId,TargetObject.Name,CreatedDate,
                                  (SELECT ID FROM WorkItems WHERE OriginalActorId = : UserInfo.getUserId()),
                                  (SELECT OriginalActor.Name,comments FROM Steps WHERE StepStatus = 'Started') FROM ProcessInstance])
        {
            if(!ps.WorkItems.isEmpty()){
                SubmittedRecordsWrapper objSubmittedRecordsWrapper = new SubmittedRecordsWrapper();
                objSubmittedRecordsWrapper.workItemId = ps.WorkItems[0].Id;
                objSubmittedRecordsWrapper.comments =  ps.Steps[0].comments;
                objSubmittedRecordsWrapper.recordId = ps.TargetObjectId;
                objSubmittedRecordsWrapper.recordName = ps.TargetObject.Name;
                objSubmittedRecordsWrapper.relatedTo = getObjectName(ps.TargetObjectId);//get the object name using the record id
                objSubmittedRecordsWrapper.submittedDate = Date.newInstance(ps.CreatedDate.year(),ps.CreatedDate.month(),ps.CreatedDate.day());
                if(!ps.steps.isEmpty()){
                    objSubmittedRecordsWrapper.submittedBy = ps.steps[0].OriginalActor.Name;
                    lstSubmissionWrapper.add(objSubmittedRecordsWrapper);
                }
            }
        }
        return lstSubmissionWrapper;
    }    
    //When related to selected
    @AuraEnabled
    public static List<SubmittedRecordsWrapper> getDetailss	(string relate, string usr,date sDate, date fromDate, date toDate,date startDate,date endDate,date lDate,date leDate){
        if(sDate!=null){
           sDate =  Date.newInstance(sDate.year(),sDate.month(),sDate.day());
        }
        
        List<SubmittedRecordsWrapper> lstSubmissionWrapper = new List<SubmittedRecordsWrapper>();
        List<SubmittedRecordsWrapper> lstSubmissionWrapperfilt = new List<SubmittedRecordsWrapper>();
        //List<ProcessInstance> prcList = new List<ProcessInstance>();
        set<Id> recIds = new set<Id>();
        // Build the base query
        string user = UserInfo.getUserId();
        String query = '';
        String query1 = 'SELECT Id, TargetObjectId, TargetObject.Name, CreatedDate, TargetObject.Type';
        String query2 = ', (SELECT ID FROM WorkItems WHERE OriginalActorId = : user)';
        String query3 = ', (SELECT OriginalActor.Id, OriginalActor.Name, comments FROM Steps WHERE StepStatus = \'Started\'';
        String query4 = '';
        // Add conditions based on parameters
        
        if (usr != null && usr != '') {
            query3 += ' AND OriginalActor.Id = : usr';
        }
        query3 += ' )';
        query = query1 + query2 + query3 +' FROM ProcessInstance';
        if (relate != null && relate != '') {
            query4 += ' where TargetObject.Type = : relate ';
        }
        if(sDate!=null){
            if(relate != null && relate != ''){
                query4 += ' AND DAY_ONLY(CreatedDate)=:sDate';
            }else{
                query4 += ' where DAY_ONLY(CreatedDate)=:sDate';
            }
            
        } 
        if(fromDate != null){
            if(relate != null && relate != '' || sDate!=null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Expense__c WHERE Expense_From_Date__c >=: fromDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Expense__c WHERE Expense_From_Date__c >=: fromDate)';
            }
            
        } 
        if(toDate!=null){
            if(relate != null && relate != '' || sDate!=null || fromDate != null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Expense__c WHERE Expense_To_Date__c <=:toDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Expense__c WHERE Expense_To_Date__c <=:toDate)';
            }
            
        } 
        if(startDate != null)
        {
            if(relate != null && relate != '' || sDate!=null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Beat__c WHERE 	Start_Date__c >=: startDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Beat__c WHERE 	Start_Date__c >=: startDate)';
            }
        }
        if(endDate != null)
        {
            if(relate != null && relate != '' || sDate!=null || fromDate != null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Beat__c WHERE 	End_Date__c <=:endDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Beat__c WHERE 	End_Date__c <=:endDate)';
            }
        }
        
        if(lDate != null)
        {
            if(relate != null && relate != '' || sDate!=null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Leave__c WHERE 	From_Date__c	 >=: lDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Leave__c WHERE 	From_Date__c	 >=: lDate)';
            }
        }
        if(leDate != null)
        {
            if(relate != null && relate != '' || sDate!=null || fromDate != null){
                query4 += ' AND TargetObjectId IN (SELECT Id FROM Leave__c WHERE 	To_Date__c <=:leDate)';
            }else{
                query4 += ' where TargetObjectId IN (SELECT Id FROM Leave__c WHERE 	To_Date__c <=:leDate)';
            }
        }
        
        
        query += query4;
        
        
        system.debug(query);
        List<ProcessInstance> prcList = Database.query(query);
        system.debug(prcList.size());
   
        for(ProcessInstance ps : prcList){
            system.debug('ps>>>'+ps.TargetObject.Name);
            if(!ps.WorkItems.isEmpty() && !ps.Steps.isEmpty()){
                SubmittedRecordsWrapper objSubmittedRecordsWrapper = new SubmittedRecordsWrapper();
                objSubmittedRecordsWrapper.workItemId = ps.WorkItems[0].Id;
                objSubmittedRecordsWrapper.comments =  ps.Steps[0].comments;
                objSubmittedRecordsWrapper.recordId = ps.TargetObjectId;
                recIds.add(ps.TargetObjectId);
                objSubmittedRecordsWrapper.recordName = ps.TargetObject.Name;
                objSubmittedRecordsWrapper.relatedTo = getObjectName(ps.TargetObjectId);//get the object name using the record id
                objSubmittedRecordsWrapper.recType = ps.TargetObject.Type;
                objSubmittedRecordsWrapper.submittedDate = Date.newInstance(ps.CreatedDate.year(),ps.CreatedDate.month(),ps.CreatedDate.day());
                if(!ps.steps.isEmpty()){
                    objSubmittedRecordsWrapper.submittedBy = ps.steps[0].OriginalActor.Name;
                    objSubmittedRecordsWrapper.submittedById = ps.steps[0].OriginalActor.Id;
                    lstSubmissionWrapper.add(objSubmittedRecordsWrapper);
                }
            }
        }
        
        if(lstSubmissionWrapper.size()>0 && recIds.size()>0 && relate!=null && relate!=''){
            if(relate=='Lead__c'){
                Map<Id,Lead__c> recMap = new  Map<Id,Lead__c>(); 
                for(Lead__c rec :[SELECT Id,Name,Contact_Number__c,Email__c,State__c,District__c,Lead_Category__c,Lead_Type__c,Route__r.name,Lead_Preference__c FROM Lead__c WHERE Id IN :recIds]){
                    recMap.put(rec.Id,rec);
                }
                for(SubmittedRecordsWrapper sub :lstSubmissionWrapper){
                    SubmittedRecordsWrapper newsub = new SubmittedRecordsWrapper();
                    newsub = sub;
                    newsub.LeadType = recMap.get(sub.recordId).Lead_Type__c;
                    newsub.LeadCategory = recMap.get(sub.recordId).Lead_Category__c;
                    newsub.Route = recMap.get(sub.recordId).Route__r.name;
                    newsub.Mobile = recMap.get(sub.recordId).Contact_Number__c;
                    newsub.Email = recMap.get(sub.recordId).Email__c;
                    newsub.State = recMap.get(sub.recordId).State__c;
                    newsub.District = recMap.get(sub.recordId).District__c;
                    newsub.LeadPreferance = recMap.get(sub.recordId).Lead_Preference__c;
                    lstSubmissionWrapperfilt.add(newsub);
                }
                
            }
            else if(relate=='Expense__c'){
                Map<Id,Expense__c> recMap = new  Map<Id,Expense__c>(); 
                for(Expense__c rec : [SELECT Id,Name,Expense_date__c,Expense_From_Date__c,Expense_To_Date__c,Total_Expense_Amount__c,others_Amount__c,TA_Amount__c,DA_Amount__c,Expense_Type__c,Comments__c FROM Expense__c WHERE Id IN :recIds]){
                    recMap.put(rec.Id,rec);
                }
                for(SubmittedRecordsWrapper sub :lstSubmissionWrapper){
                    SubmittedRecordsWrapper newsub = new SubmittedRecordsWrapper();
                    newsub = sub;
                    newsub.expenseDate = recMap.get(sub.recordId).Expense_date__c;
                    newsub.expenseFromDate = recMap.get(sub.recordId).Expense_From_Date__c;
                    newsub.expenseToDate = recMap.get(sub.recordId).Expense_To_Date__c;
                    newsub.expenseType = recMap.get(sub.recordId).Expense_Type__c;
                    newsub.TotalExpense = recMap.get(sub.recordId).Total_Expense_Amount__c;
                    newsub.DaAmount = recMap.get(sub.recordId).DA_Amount__c;
                    newsub.TaAmount = recMap.get(sub.recordId).TA_Amount__c;
                    newsub.otherAmount = recMap.get(sub.recordId).others_Amount__c;
                    newsub.expenseComments = recMap.get(sub.recordId).Comments__c;
                    lstSubmissionWrapperfilt.add(newsub);
                    system.debug(newsub.TaAmount);
                }   
            }
            else if(relate=='Beat__c'){
                Map<Id,Beat__c> recMap = new  Map<Id,Beat__c>(); 
                for(Beat__c rec : [SELECT Id,Name,Year__c,Month_Name__c,End_Date__c,Start_Date__c FROM Beat__c WHERE Id IN : recIds]){
                 
                    recMap.put(rec.Id,rec);
                }
                for(SubmittedRecordsWrapper sub :lstSubmissionWrapper){
                    SubmittedRecordsWrapper newsub = new SubmittedRecordsWrapper();
                    newsub = sub;
                    newsub.Year = recMap.get(sub.recordId).Year__c;
                    newsub.Month = recMap.get(sub.recordId).Month_Name__c;
                    newsub.BeatStartDate = recMap.get(sub.recordId).Start_Date__c;
                    newsub.BeatEndDate = recMap.get(sub.recordId).End_Date__c;
                    lstSubmissionWrapperfilt.add(newsub);
                }   
            }
             else if(relate=='Leave__c'){
                Map<Id,Leave__c> recMap = new  Map<Id,Leave__c>(); 
                for(Leave__c rec : [SELECT Id,Name,From_Date__c,To_Date__c,Leave_Type__c,No_of_Day__c FROM Leave__c WHERE Id IN : recIds]){
                 
                    recMap.put(rec.Id,rec);
                }
                for(SubmittedRecordsWrapper sub :lstSubmissionWrapper){
                    SubmittedRecordsWrapper newsub = new SubmittedRecordsWrapper();
                    newsub = sub;
                    newsub.leaveFromDate = recMap.get(sub.recordId).From_Date__c;
                    newsub.leaveToDate = recMap.get(sub.recordId).To_Date__c;
                    newsub.leaveType = recMap.get(sub.recordId).Leave_Type__c;
                    newsub.leaveDays = recMap.get(sub.recordId).No_of_Day__c;
                    lstSubmissionWrapperfilt.add(newsub);
                }   
            }
            /*else if(relate=='Scheme_Credit__c'){
                Map<Id,Scheme_Credit__c> recMap = new  Map<Id,Scheme_Credit__c>(); 
                for(Scheme_Credit__c rec : [SELECT Id,Name,Year__c,Period_Name__c,Total_Quantity_Invoice__c,Total_Quantity__c,Incentive_Amount__c,Total_Quantity_Quarterly__c,Total_Quantity_Monthly__c,Customer__r.name FROM Scheme_Credit__c WHERE Id IN : recIds]){
                   //Period__c,
                    recMap.put(rec.Id,rec);
                }
                for(SubmittedRecordsWrapper sub :lstSubmissionWrapper){
                    SubmittedRecordsWrapper newsub = new SubmittedRecordsWrapper();
                    newsub = sub;
                    newsub.customerName = recMap.get(sub.recordId).Customer__r.name;
                  
                    newsub.TotalQuantity = recMap.get(sub.recordId).Total_Quantity__c;
                    newsub.TotalQuantityInvoice = recMap.get(sub.recordId).Total_Quantity_Invoice__c;
                    newsub.IncentiveAmount = recMap.get(sub.recordId).Incentive_Amount__c;
                    newsub.PeriodName= recMap.get(sub.recordId).Period_Name__c;
                    newsub.Year = recMap.get(sub.recordId).Year__c;
                 //   newsub.Period = recMap.get(sub.recordId).Period__c;
                    lstSubmissionWrapperfilt.add(newsub);
                }   
            }*/
        }
        else{
            lstSubmissionWrapperfilt =lstSubmissionWrapper;
        }
        
        return lstSubmissionWrapperfilt;
    }
    
    @AuraEnabled
    public static List<user> getUserList(){
        
        
        Id currentuserId = userinfo.getUserId();
        
        Set<ID> UserIds = RoleHeirarchyUtility.getRoleSubordinateUsers(currentuserId);    //get all subordinates
        
       
        system.debug('userlist '+UserIds);
        return [select Id,Name from User WHERE isactive = true and id in:UserIds order by Name];
     /*
        list<string> ProfileNames = new list<string>{'Area Sales Officer','Area Sales Manager','Regional Sales Manager','Zonal Sales Manager','Marketing Manager'};
            list<Profile> Profiles = [select id,name from Profile where name in: ProfileNames];
        set<id> ProfileIds = new set<id>();
        for(Profile pf: Profiles){
            ProfileIds.add(pf.Id);
        }
        return [select Id,Name from User where profileid in: ProfileIds order by Name ];*/
    } // Method to get UserList
    
    @AuraEnabled
    public static String processRecords(List<String> lstWorkItemIds,String processType,string reason){
        system.debug('lstWorkItemIds>>>'+lstWorkItemIds);
        
        String message = '';
        Integer recordsProcessed = 0;
        String comments = processType == 'Approve' ? 'Approved' : 'Rejected';
        List<Approval.ProcessWorkitemRequest> lstWorkItemRequest = new List<Approval.ProcessWorkitemRequest>();//ProcessWorkitemRequest class has methods to programmatically process submitted records
        for(String workItemId : lstWorkItemIds){
            Approval.ProcessWorkitemRequest objWorkItemRequest = new Approval.ProcessWorkitemRequest();
            if(processType=='Approve'){
                objWorkItemRequest.setComments(comments);
            }else{
                objWorkItemRequest.setComments(reason);
            }
            objWorkItemRequest.setAction(processType);
            objWorkItemRequest.setWorkitemId(workItemId);
            lstWorkItemRequest.add(objWorkItemRequest);
        }
        Approval.ProcessResult[] lstProcessResult = Approval.process(lstWorkItemRequest,FALSE);//process method is used for approving/rejecting records depending on setAction attribute
        for(Approval.ProcessResult processResult : lstProcessResult){
            if(processResult.isSuccess()){
                recordsProcessed++;
            }
            else{
                for(Database.Error error : processResult.getErrors()){
                    message += error.getMessage();
                }
            }
        }
        if(recordsProcessed == lstWorkItemIds.size()){
            message = 'All records are '+comments+' successfully';
        }
        
        return message;
    } //Method to Approve or Reject the selected records
	
   
}