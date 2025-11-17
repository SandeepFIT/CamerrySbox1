/*
Created by - Abhinav Singh
Update by - Durga Prasad
Created Date - 20/11/2024
Last Modified - 25/11/2025
Comments - To maintin the user page
*/
public with sharing class userGuide {
    
    // Data structure to hold information to be returned to the LWC
    public class userGuideWrapper {
        @AuraEnabled
        public boolean isAdmin {get; set;}
        @AuraEnabled
        public boolean isHigherProfile {get; set;}
        @AuraEnabled
        public List<User> isActiveUsers {get; set;}
        @AuraEnabled
        public List<User> isDeactiveUsers {get; set;}
        @AuraEnabled
        public Integer totalLicenses {get; set;}
        @AuraEnabled
        public Integer usedLicenses {get; set;}
        @AuraEnabled
        public Integer pendingLicenses {get; set;}
    }
    
    // Method to check if the current user is an admin and return license and user data
    @AuraEnabled
    public static userGuideWrapper isAdminUser() {
        userGuideWrapper dt = new userGuideWrapper();
        dt.isAdmin = false;
        dt.isHigherProfile = false;
        
        // Fetch current user profile
        String profileId = UserInfo.getProfileId();
        Profile userProfile = [SELECT Name FROM Profile WHERE Id = :profileId LIMIT 1];
        
        // Check if the current user is a System Administrator
        if (userProfile.Name == 'System Administrator') {
            dt.isAdmin = true;
        } else if (userProfile.Name == 'Admin') {
            dt.isHigherProfile = true;
        }        
        
        // Fetch license data and user details if the user is admin or has a higher profile
        if (dt.isAdmin || dt.isHigherProfile) {
            dt = fetchLicenseAndUserData(dt, 'Salesforce Platform' );
        }
        return dt;
    }
    
    private static UserGuideWrapper fetchLicenseAndUserData(UserGuideWrapper dt, String licenseType) {
        // Fetch license data
        UserLicense license = [
            SELECT TotalLicenses, UsedLicenses 
            FROM UserLicense 
            WHERE Name = :licenseType 
            LIMIT 1
        ];
        dt.totalLicenses = license.TotalLicenses;
        dt.usedLicenses = license.UsedLicenses;
        dt.pendingLicenses = dt.totalLicenses - dt.usedLicenses;
        system.debug('dt.totalLicenses: '+dt.totalLicenses+', dt.usedLicenses: '+dt.usedLicenses+', dt.pendingLicenses: '+dt.pendingLicenses);
        // Fetch active and inactive users
        dt.isActiveUsers = getUsersByStatus(true, licenseType);
        dt.isDeactiveUsers = getUsersByStatus(false, licenseType);
        
        return dt;
    }
    
    // Method to get users based on active/inactive status
    public static List<User> getUsersByStatus(Boolean isActiveDeactive,string licenseType) {
        // Querying users based on active status and license type
        return [
            SELECT Id, Name, Profile.Name, RSM_ZSM__r.Name, Employee_Code__c,RSM_ZSM__c,RSM_ZSM_Name__c,MobilePhone, 
            Email, ProfileName__c, State__c FROM User
            WHERE IsActive = :isActiveDeactive AND Profile.UserLicense.Name = :licenseType ORDER BY Name ASC
        ];
    }
    @AuraEnabled
    public static userGuideWrapper isActivateDeactivate(List<User> userIds) {
        userGuideWrapper dt = new userGuideWrapper();
        System.debug('userIds '+userIds);
        
        try {
            update userIds;
            // Execute only if update is successful
            dt = fetchLicenseAndUserData(dt, 'Salesforce Platform');
        } catch (DmlException e) {
            System.debug('Update failed: ' + e.getMessage());
            // Optionally handle the error, log it, or rethrow
        }
        
        return dt;
    }
    
    @AuraEnabled
    public static void resetPasswords(List<user> userIds){
        
        for(user usrId: userIds){
            try{
                System.resetPassword(usrId.ID, true);
            }
            catch (Exception e) {
                System.debug('Error resetting password: ' + e.getMessage());
                System.debug('Error resetting password: ' + e);
            }
        }
    }

}