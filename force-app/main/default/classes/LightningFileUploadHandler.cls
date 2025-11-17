public class LightningFileUploadHandler {
	@AuraEnabled  
    public static List<ContentDocument> getFiles(String recordId, string Title,string Title1){ 
       
             ID filter = recordId;
        List<ContentDocumentLink> cdlList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:filter];                         
        Set<Id> documentIds = new Set<Id>(); 
       
        for(ContentDocumentLink cdl:cdlList){  
            documentIds.add(cdl.ContentDocumentId);  
        }  
        if(documentIds.size()>0){
            
        if(Title!=null){
            ContentDocument docList= [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :documentIds order by createddate DESC limit 1];
            if(docList!=null){
                docList.Title=Title;
                update docList;
            }
            
        }
        if(Title1!=null){
            ContentDocument docList= [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :documentIds order by createddate DESC limit 1];
            if(docList!=null){
                docList.Title=Title1;
                update docList;
            }
        }
        return [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :documentIds]; 
        }
        return null;
    } 
    
    @AuraEnabled  
    public static void deleteFile(String contentDocumentId){ 
        delete [SELECT Id from ContentDocument WHERE Id = :contentDocumentId];       
    }  
}