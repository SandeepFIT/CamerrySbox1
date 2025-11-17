public class displayVisitPhotos {
 public class imageBox{
          @AuraEnabled
        public string url {get; set;}
        @AuraEnabled
        public string imgid {get; set;} 
         
        @AuraEnabled public String title;
        @AuraEnabled public String fileType;
        @AuraEnabled public String base64ImageData;
    }       
    
     /*@AuraEnabled
    public static list<imageBox> imagesMethod(string visitid){
		List<imageBox> imgList = new List<imageBox>();
     List<ContentDocumentLink> conList = [select Id,ContentDocument.title,ContentDocumentId,ContentDocument.LatestPublishedVersionId,ContentDocument.FileType from ContentDocumentLink
            where LinkedEntityId=:visitid and ContentDocument.FileType in ('JPG', 'JPEG', 'PNG')];
        for(ContentDocumentLink cList : conList){
            imageBox img = new imageBox();
            img.imgid = cList.id;
           //img.url = 'https://fit-fls-dev-ed--c.documentforce.com/sfc/servlet.shepherd/version/renditionDownload?rendition=ORIGINAL_Jpg&versionId='+ cList.ContentDocument.LatestPublishedVersionId+'&operationContext=CHATTER&contentId='+cList.ContentDocumentId;
            //String base64ImageData = EncodingUtil.base64Encode(imageData);
            img.base64ImageData = EncodingUtil.base64Encode(imageData);
            imgList.add(img);
        }
        if(conList.size()!=0){
             return imgList;
        }else{
            return null;
        }
  
  
}*/
   /*@AuraEnabled
    public static List<ImageBox> imagesMethod(String visitId) {
        List<ImageBox> imgList = new List<ImageBox>();
        
        // Querying ContentDocumentLinks related to the visitId
        List<ContentDocumentLink> conDocLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :visitId];
        
        // Extracting ContentDocument Ids from ContentDocumentLinks
        Set<Id> conDocIds = new Set<Id>();
        for (ContentDocumentLink link : conDocLinks) {
            conDocIds.add(link.ContentDocumentId);
        }
        
        // Querying ContentDocuments based on the extracted Ids and file types
        List<ContentDocument> conDocs = [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :conDocIds AND FileType IN ('JPG', 'JPEG', 'PNG')];
        
        // Iterating through the queried ContentDocuments
        for (ContentDocument conDoc : conDocs) {
            ImageBox img = new ImageBox();
            img.title = conDoc.Title;
            img.fileType = conDoc.FileType;
            // Fetching the latest published version of the ContentDocument
            ContentVersion contentVersion = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :conDoc.Id ORDER BY CreatedDate DESC LIMIT 1];
            // Converting the binary data to Base64 encoding
            img.base64ImageData = EncodingUtil.base64Encode(contentVersion.VersionData);
            imgList.add(img);
        }
        
        return imgList;
    }*/
    @AuraEnabled
    public static Map<String, String> imagesMethod(String visitId) {
        Map<String, String> imageBlobMap = new Map<String, String>();
        String sobjectType = 'Visit__c';
      
        String query='';
        query = 'SELECT ContentDocumentId, VersionData, FileType FROM ContentVersion WHERE ContentDocumentId IN :visitId';
        system.debug('#### query = ' + query);
        List<SObject> sObjs = Database.query(query);
        if(sObjs == null){
            return imageBlobMap;
        }
        for(SObject obj: sObjs) {
            imageBlobMap.put(String.valueOf(obj.get('Id')), generateDataUri((Blob)obj.get('Body'), obj.get('ContentType')));   
            system.debug('imageBlobMap '+imageBlobMap);
        }
        
        return imageBlobMap;
    }
    
    private static String generateDataUri(Blob content, Object type) {
        return 'data:' + type + ';base64,' + EncodingUtil.base64Encode(content);
    }
    
     @AuraEnabled
    public static list<imageBox> deleteImage(string imageId,string visitid){
        DELETE [select Id,ContentDocument.title FROM ContentDocumentLink WHERE Id=:imageId];
         Visit__c vs  = [SELECT id,name,ownerId,No_of_photos__c  FROM visit__c WHERE id=:visitid];
         
        List<imageBox> imgList = new List<imageBox>();
     List<ContentDocumentLink> conList = [select Id,ContentDocument.title,ContentDocumentId,ContentDocument.LatestPublishedVersionId,ContentDocument.FileType from ContentDocumentLink
            where LinkedEntityId=:visitid and ContentDocument.FileType in ('JPG', 'JPEG', 'PNG')];
         vs.No_of_photos__c = conList.size();
        update vs;
        system.debug(visitid +'  '+conList);
        for(ContentDocumentLink cList : conList){
            imageBox img = new imageBox();
            img.imgid = cList.id;
           img.url = 'https://fit-fls-dev-ed--c.documentforce.com/sfc/servlet.shepherd/version/renditionDownload?rendition=ORIGINAL_Jpg&versionId='+ cList.ContentDocument.LatestPublishedVersionId+'&operationContext=CHATTER&contentId='+cList.ContentDocumentId;
            imgList.add(img);
        }
         if(conList.size()!=0){
             return imgList;
        }else{
            return null;
        }
    }
}