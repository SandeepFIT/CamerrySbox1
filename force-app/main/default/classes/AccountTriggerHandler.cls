public class AccountTriggerHandler 
{
    public static void OnBeforeInsert(List<Account> newAccountList)
    {
        system.debug('Account Trigger On Before Insert');
        for(Account acc:newAccountList)
        {
            // Generate a random 2-digit number
            Integer randomNum = Math.abs(Crypto.getRandomInteger());
            Integer twoDigitRandomNum = Math.mod(randomNum, 100); // Ensures the number is between 0 and 99
            
            
            //Auto Number for Dealer Customer
            if(acc.Customer_Type__c=='Dealer'){
                Datetime x =  Datetime.now();
                string userid = UserInfo.getUserId();
                String format = userid.substring(10, 12);  
                String NameRec =  acc.Name.substring(0, 2);  
                acc.Customer_Code__c = 'D' + format + NameRec+x.year() + x.month() + x.day() + x.hour() + x.minute() + x.millisecond()+twoDigitRandomNum;
            }
            //To set the Owner
            if(acc.Sales_Officer__c != null)
            {
                acc.OwnerId= acc.Sales_Officer__c;
            }
        }
    }
    public static void OnAfterInsert(List<Account> newAccountList)
    {
        list<id> leadIds = new  list<id>();
        list<Lead__c> ldlst = new list<Lead__c>();
        for(Account acc:newAccountList)
        {
            //To convert the Leads if they Tagged in the Account
            if(acc.Lead__c != null && acc.Id != null)
            {
                leadIds.add(acc.Lead__c);
                Lead__c ld = new Lead__c();
                ld.id=acc.Lead__c;
                ld.Lead_Status__c = 'Converted';
                ldlst.add(ld);
            }
            
        }
        //To Update Lead as the Converted
        if(ldlst.size()>0){
            update ldlst;
        }
        
        //---------------------------------------To Update Lead and To link freezer with account ---------------------
        
        Map<Id, List<Freezer__c>> leadWithFreezer = new Map<Id, List<Freezer__c>>();
        List<Freezer__c> fzList = new List<Freezer__c>();
        //Getting all the freezer related to leads
        if(leadIds.size() > 0)
        {
            fzList = [SELECT Id, Lead__c FROM Freezer__c WHERE Lead__c IN :leadIds];
        }
        
        //To link the Account in freezer (Updation of Freezer Object)
        if(fzList.size()>0)
        {
            for (Freezer__c fz : fzList)
            {
                // Check if the Lead Id is already present in the map
                if (leadWithFreezer.containsKey(fz.Lead__c)) {
                    leadWithFreezer.get(fz.Lead__c).add(fz);
                } else {
                    // If not, create a new list and put it in the map
                    leadWithFreezer.put(fz.Lead__c, new List<Freezer__c>{fz});
                }
            }
            
            list<Freezer__c> lstfreezertoUpdate = new   list<Freezer__c>();
            for(Account acc:newAccountList)
            {
                list<Freezer__c> frezeer = leadWithFreezer.get(acc.Lead__c);
                for(Freezer__c fz :frezeer)
                {
                    fz.Customer__c=acc.id;
                    lstfreezertoUpdate.add(fz);
                }
            }
            
            if(lstfreezertoUpdate.size()>0)
            {
                update lstfreezertoUpdate;
            }
            
        }
        
        //-----------------------------To Share modern Trade to ASM/ASO from RSM-----------------------------------------
        
        Map<String, List<User>> managerASMASO = new Map<String, List<User>>();
        //Getting All ASO,ASM Users
        List<User> ASM_ASO = [SELECT Id, Name, RSM_ZSM__c,Profile.Name  FROM User  WHERE IsActive = true AND Profile.Name IN ('Area Sales Officer', 'Area Sales Manager')
                              ORDER BY Name DESC
                             ];
        //Here We are getting map like RSM-- All Subordinates of RSM
        for (User u : ASM_ASO) {
            if (managerASMASO.containsKey(u.RSM_ZSM__c)) {
                managerASMASO.get(u.RSM_ZSM__c).add(u);
            } else {
                managerASMASO.put(u.RSM_ZSM__c, new List<User>{u});
            }
        }
        system.debug('managerASMASO--->'+managerASMASO);

        List<AccountShare> accountShareslist = new List<AccountShare>();
        for(Account acc : newAccountList)
        {
            if(managerASMASO.containskey(acc.OwnerId) && acc.Customer_Type__c=='Modern Trade')
            {
                system.debug('AccountId'+acc.Id);
                list<User> uslist = managerASMASO.get(acc.OwnerId);
                for(user us : uslist)
                {
                    AccountShare accShare = new AccountShare();
                    accShare.AccountId = acc.Id;
                    accShare.UserOrGroupId = us.id; 
                    accShare.AccountAccessLevel = 'Edit'; 
                    accShare.OpportunityAccessLevel = 'Edit'; 
                    accountShareslist.add(accShare);
                }
            }
        }
        
        
        if (!accountShareslist.isEmpty()) {
            insert accountShareslist;
        }
        
        //-------------------------To send the Account Assignment Notification----------------------------------------
        CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType
                                                   WHERE DeveloperName='Customer_Assignment_Notification'];
        
        
        for(Account acc:newAccountList)
        {
            Set<String> addressee = new Set<String>{acc.OwnerId};
                
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('New Customer Assigned to you');
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(acc.id);
            notification.setBody('Customer Name : ' + acc.Name +'\nCustomer Type : ' + acc.Customer_Type__c+'\nCustomer Preference : ' + acc.Customer_Preference__c  );	
            notification.send(addressee);
            
        }
        
        
        
    }
    
    
    
    public static void OnBeforeUpdate( List<Account> newAccountList, List<Account> oldAccountList, Map<ID, Account> newAccountMap , Map<ID, Account> oldAccountMap )
    {
        for(Account acc:newAccountList)
        {
            if(acc.Sales_Officer__c != null && oldAccountMap.get(acc.id).Sales_Officer__c !=acc.Sales_Officer__c  )
            {
                acc.OwnerId= acc.Sales_Officer__c;
            }
        }
    }
    
    
    public static void OnAfterUpdate( List<Account> newAccountList,  List<Account> oldAccountList, Map<ID, Account> newAccountMap, Map<ID, Account> oldAccountMap) 
    {
        System.debug('Account Trigger On After Update');
        
        /** ---------------- Modern Trade Sharing Logic ---------------- **/
        Map<Id, Id> accIds = new Map<Id, Id>(); 
        Map<String, List<User>> managerASMASO = new Map<String, List<User>>();
        
        // Retrieve all active ASO and ASM users
        List<User> ASM_ASO = [
            SELECT Id, Name, RSM_ZSM__c, Profile.Name  
            FROM User  
            WHERE IsActive = true AND Profile.Name IN ('Area Sales Officer', 'Area Sales Manager')
            ORDER BY Name DESC
        ];
        
        // Group subordinates (ASO/ASM) by RSM
        for (User u : ASM_ASO) {
            if (!managerASMASO.containsKey(u.RSM_ZSM__c)) {
                managerASMASO.put(u.RSM_ZSM__c, new List<User>());
            }
            managerASMASO.get(u.RSM_ZSM__c).add(u);
        }
        
        System.debug('managerASMASO --> ' + managerASMASO);
        
        List<AccountShare> accountShareslist = new List<AccountShare>();
        for (Account acc : newAccountList) {
            // Check if ownership or Modern Trade Sharing field changed and if it's a Modern Trade customer
            if (((oldAccountMap.get(acc.Id).OwnerId != acc.OwnerId) || 
                 (oldAccountMap.get(acc.Id).Modern_Trade_Sharing__c != acc.Modern_Trade_Sharing__c)) && acc.Customer_Type__c == 'Modern Trade')
            {
                
                if (managerASMASO.containsKey(acc.OwnerId)) {
                    List<User> subordinateUsers = managerASMASO.get(acc.OwnerId);
                    for (User user : subordinateUsers) {
                        AccountShare accShare = new AccountShare();
                        accShare.AccountId = acc.Id;
                        accShare.UserOrGroupId = user.Id; 
                        accShare.AccountAccessLevel = 'Edit'; 
                        accShare.OpportunityAccessLevel = 'Edit'; 
                        accountShareslist.add(accShare);
                    }
                }
            }
            
            // If Distributor ownership is updated, add it to the accIds map for batch processing
            if ((oldAccountMap.get(acc.Id).OwnerId != acc.OwnerId) && acc.Customer_Type__c == 'Distributor') {
                accIds.put(acc.Id, acc.OwnerId);
            }
        }
        
        // Trigger the batch processor for related dealers and leads
        if (!accIds.isEmpty()) {
            try {
                System.enqueueJob(new AccountOwnershipBatchProcessor(accIds));
            } catch (Exception e) {
                // Log the exception details for debugging
                System.debug('Error while enqueuing the batch processor: ' + e.getMessage());
            }
        }
        
        // Insert AccountShare records if any
        if (!accountShareslist.isEmpty()) {
            try {
                insert accountShareslist;
            } catch (DmlException e) {
                System.debug('Error inserting AccountShare records: ' + e.getMessage());
            }
        }
        
        /** ---------------- Account Assignment Notification ---------------- **/
        CustomNotificationType notificationType = [
            SELECT Id, DeveloperName 
            FROM CustomNotificationType
            WHERE DeveloperName = 'Customer_Assignment_Notification'
            LIMIT 1
        ];
        
        for (Account acc : newAccountList) {
            if (oldAccountMap.get(acc.Id).OwnerId != acc.OwnerId) {
                Set<String> addressee = new Set<String>{acc.OwnerId};
                    Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('New Customer Assigned to you');
                notification.setNotificationTypeId(notificationType.Id);
                notification.setTargetId(acc.Id);
                notification.setBody(
                    'Customer Name: ' + acc.Name + '\n' +
                    'Customer Type: ' + acc.Customer_Type__c + '\n' +
                    'Customer Preference: ' + acc.Customer_Preference__c
                );
                notification.send(addressee);
            }
        }
    }
    
    
    
}