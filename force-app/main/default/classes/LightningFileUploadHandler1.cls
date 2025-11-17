public class LightningFileUploadHandler1 {
    @AuraEnabled  
    public static List<ContentDocument> getFiles(String recordId, string Title,string Title1){ 
        try {
            system.debug('recordId' + recordId);
            ID filter = recordId;
            List<ContentDocumentLink> cdlList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:filter];                         
            Set<Id> documentIds = new Set<Id>(); 
            
            for(ContentDocumentLink cdl: cdlList) {  
                documentIds.add(cdl.ContentDocumentId);  
            }  
            
            if(documentIds.size() > 0) {
                if(Title1 != null) {
                    ContentDocument docList = [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :documentIds ORDER BY CreatedDate DESC LIMIT 1];
                    if(docList != null) {
                        docList.Title = Title1;
                        update docList;
                    }
                }
                return [SELECT Id, Title, FileType FROM ContentDocument WHERE Id IN :documentIds]; 
            }
        } catch(Exception e) {
            // Handle the exception here
            system.debug('An error occurred: ' + e.getMessage());
        }
        return null;
        
        
    } 
    
    @AuraEnabled  
    public static void deleteFile(String contentDocumentId){ 
        delete [SELECT Id from ContentDocument WHERE Id = :contentDocumentId];       
    }  
}