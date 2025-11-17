public class ExpenseNew {
    
    public class dataBox{
        @AuraEnabled
        public Date Todaydate {get; set;}
        @AuraEnabled
        public Date yersterdaydate {get; set;}         
        @AuraEnabled
        public Date twodaydate {get; set;} 
        @AuraEnabled
        public string listId {get; set;} 
        @AuraEnabled
        public integer inprogressCount {get; set;}  
        @AuraEnabled
        public integer plannedCount {get; set;}  
        @AuraEnabled
        public String ProfileName {get;set;}
        @AuraEnabled
        public string ApprovedId{get;set;}
        @AuraEnabled
        public string BackDatedEntry{get;set;}
        @AuraEnabled
        public Price_Master__mdt PriceMaster{get;set;}
        @AuraEnabled
        public DA_Amount_Master__mdt DAMaster{get;set;}
        @AuraEnabled
        public string OwnerDepartment{get;set;}
        
    }
    public class TypedataBox{
        @AuraEnabled
        public List<string> ExpTypes {get; set;}
        @AuraEnabled
        public List<string> ModOfTrans {get; set;}       
        @AuraEnabled
        public List<string> AllwTypes {get; set;} 
        @AuraEnabled
        public List<string> StayType {get; set;} 
        @AuraEnabled
        public Price_Master__mdt PriceMaster{get;set;}
        @AuraEnabled
        public DA_Amount_Master__mdt DAMaster{get;set;}
    }
    public class ReturndataBox{
        @AuraEnabled
        public Expense__c Exps {get; set;}
        @AuraEnabled
        public List<Expenses_line_item__c> ExpLis {get; set;}       
    }
    public class ValdataBox{
        @AuraEnabled
        public Boolean LogExists {get; set;}
        @AuraEnabled
        public decimal TotalKM {get; set;}  
        @AuraEnabled
        public string CanCreate {get; set;}
        @AuraEnabled
        public Daily_Log__c dailyLogRec {get; set;}
        @AuraEnabled
        public list<Daily_Log__c> dailyLogList {get; set;}
        @AuraEnabled
        public Boolean RecordExistedOrnot {get; set;}
        @AuraEnabled
        public list<Expenses_line_item__c> ExlineItems {get; set;}
        @AuraEnabled
        public string OwnerDepartment{get;set;}
    }
    
    //Do it Method
    @AuraEnabled
    public static dataBox getDates(string RecordId){
        dataBox db = new dataBox();
        db.Todaydate = system.today();
        date mydate = system.today();
        db.twodaydate = mydate.addDays(-2);
        db.yersterdaydate = mydate.addDays(-1);
        List<ListView> listviews = [SELECT Id, Name FROM ListView WHERE SobjectType = 'Expense__c' and Name='This Month'];
        db.listId = listviews[0].Id;
        db.BackDatedEntry= label.ExpenseDateLimit;
        
        if(RecordId != null && RecordId !='')
        {
            Expense__c ex=[select id , Expense_From_Date__c,OwnerId,Owner_Department__c from Expense__c where id=:RecordId limit 1];
            
            
            db.OwnerDepartment = ex.Owner_Department__c;
            Id profileId = [SELECT ProfileId FROM User WHERE Id = :ex.OwnerId].ProfileId;
            string  profileName = [SELECT Name FROM Profile WHERE Id = :profileId].Name;
            db.ProfileName = profileName;
            db.PriceMaster = [select id, KM_Charge__c,KM_Charge_Car__c,Label from Price_Master__mdt where Label=:profileName limit 1];
            db.DAMaster = [select id, DA_Amount__c,Label,Whipping_Cream_With_Stay__c,Whipping_Cream_Without_Stay__c 
                           from DA_Amount_Master__mdt where Label=:profileName limit 1 ];
        }
        else
        {
            
            db.OwnerDepartment = [select id, Name,	Department__c from user where id=:UserInfo.getUserId() limit 1 ].Department__c;
            Id profileId = [SELECT ProfileId FROM User WHERE Id = :UserInfo.getUserId()].ProfileId;
            string  profileName = [SELECT Name FROM Profile WHERE Id = :profileId].Name;
            db.ProfileName = profileName;
            db.PriceMaster = [select id, KM_Charge__c,KM_Charge_Car__c,Label from Price_Master__mdt where Label=:profileName limit 1];
            db.DAMaster = [select id, DA_Amount__c,Label,Whipping_Cream_With_Stay__c,Whipping_Cream_Without_Stay__c 
                           from DA_Amount_Master__mdt where Label=:profileName limit 1 ];
            
        }
        return db;
    }
    //Edit expense
    @AuraEnabled
    public static ValdataBox getExpenses(String expId){
        
        ValdataBox vDb=new ValdataBox();
        vDb.ExlineItems = [select Id,Name,Amount__c,Stay_Type__c,Expense__c,Calculated_KM__c,Expense__r.Expense_From_Date__c,Description__c,	Expense_Type__c,Mode_of_transport__c,Total_KM__c,Allowance_Type__c,Expense_Date__c,Area_Name__c,City__c from 	Expenses_line_item__c where Expense__c =: expId];
        Expense__c ex=[select id , Expense_From_Date__c,	Owner_Department__c,OwnerId from Expense__c where id=:expId limit 1];   
        Id currentUserId = UserInfo.getUserId();
        boolean AlreadyExist = false;
        integer monthValue = ex.Expense_From_Date__c.month();
        integer Yearvalue = ex.Expense_From_Date__c.Year();
        vDb.OwnerDepartment=ex.Owner_Department__c;
        vDb.dailyLogList=[select id,name,Today_Day_Travelled_Distance_KM__c,KMs_Travelled__c,LogDate__c,Visit_Type__c,With_Companion__c,User__c,
                          User__r.Name,Vehicle_Used__c from Daily_Log__c where ownerid =:ex.OwnerId and
                          Log_Month__c =: monthValue and Log_Year__c =:Yearvalue ];
        return vDb;
    }
    //Picklistvalues 
    @AuraEnabled
    public static TypedataBox getTypes(){
        TypedataBox tdb = new TypedataBox();
        List<String> ExpenseTypes = new List<String>(); 
        List<String> AllowanceTypes = new List<String>(); 
        List<String> ModeOfTransport = new List<String>(); 
        List<String> StayType = new List<String>(); 
        
        Schema.DescribeFieldResult fieldResult = 	Expenses_line_item__c.Expense_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry f : ple)
        {
            ExpenseTypes.add(f.getLabel());
        }
        tdb.ExpTypes = ExpenseTypes;
        
        Schema.DescribeFieldResult fieldResult1 = 	Expenses_line_item__c.Allowance_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple1 = fieldResult1.getPicklistValues();
        for(Schema.PicklistEntry f : ple1)
        {
            AllowanceTypes.add(f.getLabel());
        }
        tdb.AllwTypes = AllowanceTypes;
        
        Schema.DescribeFieldResult fieldResult2 = 	Expenses_line_item__c.Mode_of_transport__c.getDescribe();
        List<Schema.PicklistEntry> ple2 = fieldResult2.getPicklistValues();
        for(Schema.PicklistEntry f : ple2)
        {
            ModeOfTransport.add(f.getLabel());
        }
        tdb.ModOfTrans = ModeOfTransport;
        
        
        Schema.DescribeFieldResult fieldResult3 = 	Expenses_line_item__c.Stay_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple3 = fieldResult3.getPicklistValues();
        for(Schema.PicklistEntry f : ple3)
        {
            StayType.add(f.getLabel());
        }
        tdb.StayType = StayType;
        
        return tdb;
    }

   

    @AuraEnabled
    public static Price_Master__mdt GetPricePerKM() {
        map<string,decimal> mapval= new map<string,decimal>();
        Id profileId = [SELECT ProfileId FROM User WHERE Id = :UserInfo.getUserId()].ProfileId;
        string  profileName = [SELECT Name FROM Profile WHERE Id = :profileId].Name;
        
        Price_Master__mdt pmlst = [select id, KM_Charge__c,KM_Charge_Car__c,Label from Price_Master__mdt where Label=:profileName limit 1];
       
        return pmlst;
    }

    @AuraEnabled
    public static ReturndataBox insertExpense(Expense__c expense,List<	Expenses_line_item__c> items, List<string> delitems){ 
        list<Expenses_line_item__c> NewExpLI =new list<	Expenses_line_item__c>();
        list<Expenses_line_item__c> OldExpLI =new list<	Expenses_line_item__c>();
        system.debug(expense); 
        system.debug(items);
      
        
        if(delitems.size()>0){
            list<	Expenses_line_item__c> DelExpLineItem = [select Id,Name from 	Expenses_line_item__c where id =: delitems];
            delete DelExpLineItem;
        }
        if(expense !=null ){
            system.debug('userinfo.getUserId() '+expense.Id);
            if(expense.Id == null){
                system.debug('userinfo.getUserId() '+userinfo.getUserId());
                //system.debug(expense.Expense_From_Date__c+ ' Dates ' +expense.Expense_From_Date__c);
                user usr = [SELECT Name from user where Id =:userinfo.getUserId() ];
                String year = String.valueOf(expense.Expense_From_Date__c.year());
                Integer month = expense.Expense_From_Date__c.month();
                String monthName = getMonthName(month);
                expense.Name = usr.Name + '/' + monthName + '/' + year;
                system.debug(expense.Name+ ' expense.Name');
            }
            upsert expense;
            for(Expenses_line_item__c itm: items){ 
                system.debug('itm.Id '+itm.Id);
                if(String.isEmpty(itm.Id)){
                    Expenses_line_item__c exp = new 	Expenses_line_item__c();
                    exp.Expense_Date__c = itm.Expense_Date__c;
                    exp.Expense_Type__c = itm.Expense_Type__c;
                    exp.Allowance_Type__c = itm.Allowance_Type__c;
                    exp.Area_Name__c = itm.Area_Name__c;
                    exp.City__c = itm.City__c;
                    exp.Description__c = itm.Description__c;
                    exp.Mode_of_transport__c = itm.Mode_of_transport__c;
                    exp.Total_KM__c = itm.Total_KM__c;
                    exp.Stay_Type__c=itm.Stay_Type__c;
                    exp.Amount__c = itm.Amount__c;
                    exp.AddtionalKMWith20__c=itm.AddtionalKMWith20__c;
                    exp.Calculated_KM__c = itm.Calculated_KM__c;
                    exp.Expense__c = expense.Id;
                    NewExpLI.add(exp);
                }
                else{
                    OldExpLI.add(itm);
                }
            }
            upsert NewExpLI;
            upsert OldExpLI;
            
            list<Expenses_line_item__c> RetExpLineItem = [select Id,Name,Amount__c,Stay_Type__c,Calculated_KM__c,AddtionalKMWith20__c,Expense__c,Expense__r.Expense_From_Date__c,Description__c,Expense_Type__c,Mode_of_transport__c,Total_KM__c,Allowance_Type__c,Expense_Date__c,Area_Name__c,City__c from 	Expenses_line_item__c where Expense__c =: expense.id Order by Expense_Date__c];
            
            ReturndataBox rdb= new ReturndataBox();
            rdb.Exps =expense;
            rdb.ExpLis= RetExpLineItem;
            return rdb;
        }
        else{
            return null;
        }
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

    @AuraEnabled
    public static ValdataBox checkExist(date start){
        Id currentUserId = UserInfo.getUserId();
        boolean AlreadyExist = false;
        integer monthValue = start.month();
        integer Yearvalue = start.Year();
        
        list<Expense__c> ex=[select id from Expense__c where Expense_Month__c=:monthValue 
                             and Expense_Year__c =:Yearvalue and ownerid=:currentUserId];
        if(ex.size()>0){
            AlreadyExist = true;
        }
        ValdataBox vDb=new ValdataBox();
        vDb.RecordExistedOrnot=AlreadyExist;
        if(!AlreadyExist)
        {
            vDb.dailyLogList=[select Id,name,KMs_Travelled__c,	Today_Day_Travelled_Distance_KM__c,LogDate__c,Visit_Type__c,With_Companion__c,User__c,
                              User__r.Name,Vehicle_Used__c from Daily_Log__c where ownerid =:currentUserId and
                              Log_Month__c =: monthValue and Log_Year__c =:Yearvalue ];
        }
        
        return vDb;
    }

}