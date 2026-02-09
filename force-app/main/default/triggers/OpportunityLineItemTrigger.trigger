trigger OpportunityLineItemTrigger on OpportunityLineItem (before insert,after insert) {
    if(trigger.isBefore && trigger.isInsert){
        OpportunityLineItemTriggerHandler.addLineItemSerialNo(trigger.new);
        OpportunityLineItemTriggerHandler.checkProductType(trigger.new);
    }
    
    if(trigger.isafter && trigger.isInsert){
        OpportunityLineItemTriggerHandler.sendEmail(trigger.new);
        OpportunityLineItemTriggerHandler.updateAvailableQuantity(trigger.new);
    }
}