trigger FreezerMasterTrigger on Freezer_Master__c (before insert, before update, after insert, after update) {
    if (Trigger.isAfter && Trigger.isInsert) {
        Set<Id> newQrCodeIds = new Set<Id>();
        
        for (Freezer_Master__c freezer : Trigger.new) {
            if (freezer.QR_Code_Lookup__c != null) {
                newQrCodeIds.add(freezer.QR_Code_Lookup__c);
            }
        }
        
        if (!newQrCodeIds.isEmpty()) {
            List<QR_Code__c> qrCodesToUpdate = [
                SELECT Id, Assigned__c
                FROM QR_Code__c
                WHERE Id IN :newQrCodeIds
            ];
            
            for (QR_Code__c qr : qrCodesToUpdate) {
                qr.Assigned__c = true;
            }
            
            if (!qrCodesToUpdate.isEmpty()) {
                update qrCodesToUpdate;
            }
        }
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        Set<Id> newQrCodeIds = new Set<Id>();
        Set<Id> oldQrCodeIds = new Set<Id>();
        
        for (Freezer_Master__c freezer : Trigger.new) {
            Freezer_Master__c oldFreezer = Trigger.oldMap.get(freezer.Id);
            
            Id newQr = freezer.QR_Code_Lookup__c;
            Id oldQr = oldFreezer.QR_Code_Lookup__c;
            
            // Check if QR code was changed
            if (newQr != oldQr) {
                if (newQr != null) newQrCodeIds.add(newQr);
                if (oldQr != null) oldQrCodeIds.add(oldQr);
            }
        }
        
        Set<Id> allQrCodeIds = new Set<Id>();
        allQrCodeIds.addAll(newQrCodeIds);
        allQrCodeIds.addAll(oldQrCodeIds);
        
        if (!allQrCodeIds.isEmpty()) {
            List<QR_Code__c> qrToUpdate = new List<QR_Code__c>();
            
            // Set Assigned__c = true for new QR codes
            for (Id newId : newQrCodeIds) {
                QR_Code__c qr = new QR_Code__c();
                qr.Id = newId;
                qr.Assigned__c = true;
                qrToUpdate.add(qr);
            }
            
            // Set Assigned__c = false for old QR codes
            for (Id oldId : oldQrCodeIds) {
                QR_Code__c qr = new QR_Code__c();
                qr.Id = oldId;
                qr.Assigned__c = false;
                qrToUpdate.add(qr);
            }
            
            if (!qrToUpdate.isEmpty()) {
                update qrToUpdate;
            }
        }
    }
    
}