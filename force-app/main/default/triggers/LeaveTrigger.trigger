trigger LeaveTrigger on Leave__c (before insert,before Update,after insert )
{
    if( Trigger.isInsert ){
        if(Trigger.isBefore) {
            LeaveTriggerHandler.handleBeforeInsert(trigger.New);
        }
        else {
            LeaveTriggerHandler.handleAfterInsert(trigger.New);
        }
    }
    else if ( Trigger.isUpdate ) {
        if(Trigger.isBefore){
            LeaveTriggerHandler.handleBeforeUpdate(trigger.New,trigger.OldMap);
        }
    }
}