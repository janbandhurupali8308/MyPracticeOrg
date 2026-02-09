trigger LeadTrigger on Lead (after insert) {
    if(trigger.isAfter && trigger.isInsert){
        LeadTriggerHandler.cloneLeads(trigger.new);
        LeadTriggerHandler.sendCreationEmail(trigger.new);
    }
}