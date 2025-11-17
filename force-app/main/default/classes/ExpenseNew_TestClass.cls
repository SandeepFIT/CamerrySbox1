@IsTest(SeeAllData=true)
public class ExpenseNew_TestClass {

    static testMethod void testClass(){
         expense__c exp = new expense__c();
        exp.Expense_From_Date__c = Date.valueOf('2024-01-12');
        insert exp;
        
        expense__c exp1 = new expense__c();
        exp1.Expense_From_Date__c = Date.valueOf('2024-01-12');
        
        expense__c exp2 = new expense__c();
        exp2.Expense_From_Date__c = Date.valueOf('2024-02-12');
        
        expense__c exp3 = new expense__c();
        exp3.Expense_From_Date__c = Date.valueOf('2024-03-12');
        
        expense__c exp4 = new expense__c();
        exp4.Expense_From_Date__c = Date.valueOf('2024-04-12');
        
        expense__c exp5 = new expense__c();
        exp5.Expense_From_Date__c = Date.valueOf('2024-05-12');
        
        expense__c exp6 = new expense__c();
        exp6.Expense_From_Date__c = Date.valueOf('2024-06-12');
        
        expense__c exp7 = new expense__c();
        exp7.Expense_From_Date__c = Date.valueOf('2024-07-12');
        
        expense__c exp8 = new expense__c();
        exp8.Expense_From_Date__c = Date.valueOf('2024-08-12');
        
        expense__c exp9 = new expense__c();
        exp9.Expense_From_Date__c = Date.valueOf('2024-09-12');
        
        expense__c exp10 = new expense__c();
        exp10.Expense_From_Date__c = Date.valueOf('2024-10-12');
        
        expense__c exp11 = new expense__c();
        exp11.Expense_From_Date__c = Date.valueOf('2024-11-12');
        
        expense__c exp12 = new expense__c();
        exp12.Expense_From_Date__c = Date.valueOf('2024-12-12');
        
        
         Profile profile = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@fingertip.com',
            Username = 'testuser@fingertip.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        Expenses_line_item__c expItem = new Expenses_line_item__c();
        expItem.Expense__c = exp.id;
        insert expItem;
        
        list<Expenses_line_item__c> expItemList = new List<Expenses_line_item__c>();
        expItemList.add(expItem);
        
        list<Expenses_line_item__c> expItemList1 = new List<Expenses_line_item__c>();
        Expenses_line_item__c expList = new Expenses_line_item__c();
        expItemList1.add(expList);
        
        Expenses_line_item__c expItem1 = new Expenses_line_item__c();
        expItem1.Expense__c = exp.id;
        insert expItem1;
        
        List<String> expItemId = new List<String>();
        expItemId.add(exp.id);
        
        
        
        //System.runAs(testUser) {
        Test.startTest();  
        
        ExpenseNew.getDates(exp.Id);
       // ExpenseNew.GetSystemCalculateKM(System.today());
        ExpenseNew.getTypes();
        ExpenseNew.GetPricePerKM();
        ExpenseNew.getExpenses(exp.id);
        ExpenseNew.insertExpense(exp,expItemList,expItemId);
        ExpenseNew.insertExpense(exp,expItemList1,expItemId);
        
        ExpenseNew.insertExpense(exp1,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp2,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp3,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp4,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp5,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp6,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp7,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp8,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp9,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp10,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp11,expItemList,expItemId); 
        ExpenseNew.insertExpense(exp12,expItemList,expItemId); 
        
        ExpenseNew.checkExist(system.today());
        ExpenseNew.checkExist(system.today());
        
        Test.stopTest();
       // }
    }
}