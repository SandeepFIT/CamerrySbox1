public with sharing class FileController {

    @AuraEnabled
    public static String saveFile(String parentId, String fileName, String base64Data) {
        try {
            Blob body = EncodingUtil.base64Decode(base64Data);

            // Create ContentVersion
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            cv.VersionData = body;
            cv.ContentLocation = 'S';
            insert cv;

            // Get ContentDocumentId from inserted ContentVersion
            ContentVersion insertedCV = [
                SELECT Id, ContentDocumentId
                FROM ContentVersion
                WHERE Id = :cv.Id
                LIMIT 1
            ];

            // Link document to record
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = insertedCV.ContentDocumentId;
            cdl.LinkedEntityId = parentId;
            cdl.ShareType = 'V';
            cdl.Visibility = 'AllUsers';
            insert cdl;

            return insertedCV.ContentDocumentId;
        } catch (Exception e) {
            throw new AuraHandledException('Error saving file: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentDocument> getFiles(Id recordId) {
        List<ContentDocument> docs = new List<ContentDocument>();

        for (ContentDocumentLink link : [
            SELECT ContentDocument.Id, ContentDocument.Title, ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId
        ]) {
            docs.add(link.ContentDocument);
        }
        return docs;
    }

    @AuraEnabled
    public static void deleteFile(Id contentDocumentId) {
        delete [SELECT Id FROM ContentDocument WHERE Id = :contentDocumentId];
    }
}