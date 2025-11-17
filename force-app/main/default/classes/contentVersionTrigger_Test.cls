@isTest
public class contentVersionTrigger_Test {
    @isTest
    public static void testShareContentDocument() {
        User testUser = [SELECT Id FROM User where 	Employee_Code__c='NTPL 291 S' LIMIT 1]; // Using an existing user for simplicity
        System.runAs(testUser) {
            // Prepare the ContentVersion record (file) to insert
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = 'Test File';
            contentVersion.PathOnClient = 'TestFile.txt';
            contentVersion.VersionData = Blob.valueOf('Test file content');
            contentVersion.IsMajorVersion = true;
            
            // Insert the ContentVersion (this automatically creates a ContentDocument)
            insert contentVersion;
            
            // Retrieve the related ContentDocumentId from the ContentVersion
            ContentVersion insertedVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];
            Id contentDocumentId = insertedVersion.ContentDocumentId;
        }
        // Query the ContentDocumentLink to verify sharing
        /*    ContentDocumentLink link = [SELECT Id, LinkedEntityId, ShareType 
FROM ContentDocumentLink 
WHERE ContentDocumentId = :contentDocumentId 
AND LinkedEntityId = :testUser.Id 
LIMIT 1];
*/
    }
}