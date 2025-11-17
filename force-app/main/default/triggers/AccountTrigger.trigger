trigger AccountTrigger on Account (after insert,before insert,before Update,after Update) {
     
    if(label.AccountTrigger=='True')
    {
        if( Trigger.isInsert )
        {
            if(Trigger.isBefore) {
                try {
                    AccountTriggerHandler.OnBeforeInsert(trigger.New);
                } catch (Exception e) {
                    // Log the exception details for debugging
                    System.debug('Error before inser' + e.getMessage());
                }
            }
            else {
                try {
                    AccountTriggerHandler.OnAfterInsert(trigger.New);
                } catch (Exception e) {
                    // Log the exception details for debugging
                    System.debug('Error after insert ' + e.getMessage());
                }
                
            }
        }
        else if ( Trigger.isUpdate ) {
            if(Trigger.isBefore){
                try {
                    AccountTriggerHandler.OnBeforeUpdate(trigger.New ,trigger.Old,Trigger.NewMap,Trigger.OldMap);
                } catch (Exception e) {
                    // Log the exception details for debugging
                    System.debug('Error before update ' + e.getMessage());
                }
                
            }
            else{
                try {
                    AccountTriggerHandler.OnAfterUpdate(trigger.New ,trigger.Old,Trigger.NewMap,Trigger.OldMap);
                } catch (Exception e) {
                    // Log the exception details for debugging
                    System.debug('Error after update' + e.getMessage());
                }
                
            }
        }
    }
}