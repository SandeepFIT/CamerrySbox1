public class leadApprovalprocessApex 
{
    @AuraEnabled
    public static Boolean isFileUploaded(String LeadId) {
        set<id> recordIds = new set<id>();
        recordIds.add(LeadId);
        list<Freezer__c> frzlist = [select id from Freezer__c where lead__c =:LeadId];
        if(!frzlist.isEmpty())
        {
            for(Freezer__c fz :frzlist)
            {
                recordIds.add(fz.id);
            }
        }
       
        set<id> Documentlink = new set<id>();        
        List<ContentDocumentLink> contentLinks = [
            SELECT Id,LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordIds
        ];
        for(ContentDocumentLink doc :contentLinks)
        {
            Documentlink.add(doc.LinkedEntityId);
        }
        
        
        return recordIds.size() == Documentlink.size();
    }
    @AuraEnabled
    public static void submitForApproval(Id recordId, string comments) 
    {
        try {
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setComments(comments);
            req.setObjectId(recordId);
            Approval.ProcessResult result = Approval.process(req);
            
            if (result.isSuccess()) {
                System.debug('Record submitted successfully for approval.');
            } else {
                System.debug('Failed to submit record for approval. Error: ' + result.getErrors()[0].getMessage());
            }
        }
        catch (Exception e) {
            System.debug('Something Went wrong: ' + e.getMessage());
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
        
    }
}