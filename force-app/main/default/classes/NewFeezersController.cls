public class NewFeezersController 
{
    @AuraEnabled
    public static Boolean isFileUploaded(String FreezerId) { 
        boolean isTrue = true;
        List<ContentDocumentLink> contentLinks = [
            SELECT Id,LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :FreezerId
        ];
        if(contentLinks.size() > 0)
        {
            isTrue= false;
        }
        return  isTrue ;
    }
}