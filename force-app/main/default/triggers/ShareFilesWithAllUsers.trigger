trigger ShareFilesWithAllUsers on ContentDocument (after insert) {
   /* List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
    for(ContentDocument doc : Trigger.new) {
        // Create a ContentDocumentLink for each user
        ContentDocumentLink link = new ContentDocumentLink();
        link.ContentDocumentId = doc.Id;
        link.LinkedEntityId = null; // Change this to the record Id you want to share with
        link.ShareType = 'V'; // V stands for Viewer Access, use other values as needed
        link.Visibility = 'AllUsers';
        linksToInsert.add(link);
    }
    insert linksToInsert;*/
}