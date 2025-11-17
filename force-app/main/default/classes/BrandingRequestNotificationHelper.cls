public without sharing class BrandingRequestNotificationHelper {
    public static void sendNotification(Branding_Request__c request) {
        Set<String> userIds = new Set<String>();

        // 1. Get Creator & Manager Hierarchy
        if (request.CreatedById != null) {
            try {
                User creator = [
                    SELECT Id, ManagerId 
                    FROM User 
                    WHERE Id = :request.CreatedById 
                    LIMIT 1
                ];

                if (creator.ManagerId != null) {
                    userIds.add(creator.ManagerId);

                    User manager = [
                        SELECT Id, ManagerId 
                        FROM User 
                        WHERE Id = :creator.ManagerId 
                        LIMIT 1
                    ];
                    if (manager.ManagerId != null) {
                        userIds.add(manager.ManagerId);
                    }
                }
            } catch (QueryException e) {
                System.debug('Error querying user hierarchy: ' + e.getMessage());
                return;
            }
        }

        // 2. Add all System Administrators
        try {
            for (User admin : [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = TRUE]) {
                userIds.add(admin.Id);
            }
        } catch (QueryException e) {
            System.debug('Error querying system administrators: ' + e.getMessage());
            return;
        }

        // 3. Get Notification Type ID from CustomNotificationType
        String notifTypeId;
        try {
            notifTypeId = [
                SELECT Id 
                FROM CustomNotificationType 
                WHERE DeveloperName = 'Branding_Request_Created' 
                LIMIT 1
            ].Id;
        } catch (QueryException e) {
            System.debug('Error querying CustomNotificationType: ' + e.getMessage());
            return;
        }

        // 4. Send notification to all recipients
        if (!userIds.isEmpty()) {
            try {
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('New Branding Request');
                notification.setBody('A new branding request has been submitted: ' + request.Name);
                notification.setNotificationTypeId(notifTypeId);
                notification.setTargetId(request.Id);
                notification.setSenderId(UserInfo.getUserId());
                notification.send(userIds);
            } catch (Exception e) {
                System.debug('Problem sending notification: ' + e.getMessage());
            }
        }
    }
}