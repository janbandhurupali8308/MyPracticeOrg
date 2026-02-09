trigger TaskTrigger on Task (before delete) {
    if(trigger.isBefore && trigger.isDelete){
        TaskTriggerHandler.checkDeleteUser(trigger.old);
    }
}