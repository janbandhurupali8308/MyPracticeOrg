trigger ContactTrigger on Contact (before insert,before update) {
    if(trigger.isBefore && Trigger.isInsert){
        ContactTriggerHandler.preventDuplicate(trigger.new);
    }
    
    if(trigger.isBefore && Trigger.isUpdate){
        ContactTriggerHandler.preventDuplicate(trigger.new);
    }
}