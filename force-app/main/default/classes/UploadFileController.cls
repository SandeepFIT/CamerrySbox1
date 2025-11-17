public with sharing class UploadFileController {
    @AuraEnabled
    public static void uploadFileToServer(String imageData, String fileName) {
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.VersionData = EncodingUtil.base64Decode(imageData);
        contentVersion.Title = fileName;
        contentVersion.PathOnClient = fileName;
        contentVersion.FirstPublishLocationId = UserInfo.getUserId();
        insert contentVersion;
    }
}