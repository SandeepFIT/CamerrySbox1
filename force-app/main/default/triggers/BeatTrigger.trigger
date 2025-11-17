trigger BeatTrigger on Beat__c (before insert, before update, after insert, before delete) {

    if (Trigger.isInsert || Trigger.isUpdate) {
        if (Trigger.isBefore) {
            Set<String> userIds = new Set<String>();
            for (Beat__c bts : Trigger.new) {
                userIds.add(bts.Select_Executive__c);
            }
           User Adminuser = [SELECT Id FROM User WHERE Profile.Name='Admin'];
            List<User> uslist = [SELECT Id, Name, RSM_ZSM__c, MM__c, ManagerId FROM User WHERE Id IN :userIds];
            Map<String, String> managerMap = new Map<String, String>();
            Map<String, String> marketingManagerMap = new Map<String, String>();
            Map<String, String> rsmMap = new Map<String, String>();

            for (User us : uslist) {
                if (us.ManagerId != null) {
                    managerMap.put(us.Id, us.ManagerId);
                }
                if (us.RSM_ZSM__c != null) {
                    rsmMap.put(us.Id, us.RSM_ZSM__c);
                }
                if (us.MM__c != null) {
                    marketingManagerMap.put(us.Id, us.MM__c);
                }
            }
            string AdminUserId = [select id from User where profile.name=: Label.LeaveApprover limit 1].id;

            for (Beat__c bts : Trigger.new) {
                if ((bts.Owner_Profile_Name__c == 'Regional Sales Manager' || bts.Owner_Profile_Name__c == 'Zonal Sales Manager') &&
                    marketingManagerMap.containsKey(bts.Select_Executive__c) && bts.Owner_Department__c	 !='Whipping Cream') {
                    bts.Approver__c = marketingManagerMap.get(bts.Select_Executive__c);
                } 
                 if ((bts.Owner_Profile_Name__c == 'Regional Sales Manager' || bts.Owner_Profile_Name__c == 'Zonal Sales Manager') &&
                   AdminUserId != null && bts.Owner_Department__c	 =='Whipping Cream') {
                    bts.Approver__c = AdminUserId;
                } 
                else if ((bts.Owner_Profile_Name__c == 'Area Sales Manager' || bts.Owner_Profile_Name__c == 'Area Sales Officer') &&
                           rsmMap.containsKey(bts.Select_Executive__c)) {
                    bts.Approver__c = rsmMap.get(bts.Select_Executive__c);
                } 
                else if (bts.Owner_Profile_Name__c != 'Regional Sales Manager' && bts.Owner_Profile_Name__c != 'Area Sales Manager' &&
                           bts.Owner_Profile_Name__c != 'Zonal Sales Manager' && bts.Owner_Profile_Name__c != 'Area Sales Officer') {
                    bts.Approver__c = managerMap.containsKey(bts.Select_Executive__c) ? managerMap.get(bts.Select_Executive__c) : bts.Select_Executive__c;
                }
            }
        }
    }

    else if (Trigger.isDelete) {
        if (Trigger.isBefore) {
            Set<String> Ids = new Set<String>();
            for (Beat__c bts : Trigger.old) {
                Ids.add(bts.Id);
            }
            List<Visit__c> deleteVisits = [SELECT Id FROM Visit__c WHERE Beat__c IN :Ids];
            List<Day__c> deleteDays = [SELECT Id FROM Day__c WHERE Beat__c IN :Ids];
            List<Beat_Item__c> deleteBeatItems = [SELECT Id FROM Beat_Item__c WHERE Beat_Plan__c IN :Ids];
            
            Database.delete(deleteVisits, false);
            Database.delete(deleteDays, false);
            Database.delete(deleteBeatItems, false);
        }
    }
}