trigger ContentVersionTrigger on ContentVersion (before insert, after insert) {
    if(label.ContentVerionTriggerEnabled == 'True')
    {
        if (Trigger.isAfter) {
            // Fetch all active users with relevant fields
            List<User> uslist = [SELECT Id, Name, RSM_ZSM__c, ManagerId FROM User WHERE IsActive = true];
            Map<Id, Id> userToRsmMap = new Map<Id, Id>();
            
            // Map users to their RSM (RSM_ZSM__c field)
            for (User us : uslist) {
                if (us.RSM_ZSM__c != null) {
                    userToRsmMap.put(us.Id, us.RSM_ZSM__c);
                }
            }
            
            // Fetch the Admin user ID
            Id adminUserId = [SELECT Id FROM User WHERE Profile.Name = 'Admin' LIMIT 1].Id;
            
            List<ContentDocumentLink> conDocList = new List<ContentDocumentLink>();
            
            for (ContentVersion cv : Trigger.New) {
                Id uploaderUserId = cv.CreatedById;
                
                // Skip sharing if the uploader is the Admin
                if (uploaderUserId == adminUserId) {
                    System.debug('Skipping sharing because the uploader is the Admin.');
                    continue;
                }
                
                Id contentDocumentId = cv.ContentDocumentId;
                if (contentDocumentId != null) {
                    // Share with Admin
                    ContentDocumentLink adminLink = new ContentDocumentLink();
                    adminLink.ContentDocumentId = contentDocumentId;
                    adminLink.LinkedEntityId = adminUserId;
                    adminLink.ShareType = 'V';
                    adminLink.Visibility = 'AllUsers';
                    conDocList.add(adminLink);
                    
                    // Share with RSM (if mapped)
                    if (userToRsmMap.containsKey(uploaderUserId)) {
                        Id rsmId = userToRsmMap.get(uploaderUserId);
                        ContentDocumentLink rsmLink = new ContentDocumentLink();
                        rsmLink.ContentDocumentId = contentDocumentId;
                        rsmLink.LinkedEntityId = rsmId;
                        rsmLink.ShareType = 'V';
                        rsmLink.Visibility = 'AllUsers';
                        conDocList.add(rsmLink);
                    }
                }
            }
            
            // Insert ContentDocumentLink records if any
            if (!conDocList.isEmpty()) {
                insert conDocList;
                System.debug('File shared successfully with Admin and RSM.');
            }
        }
    }
}