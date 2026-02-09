trigger AccountTrigger on Account(before insert,after insert,before update,after update){
    
    if(Trigger.isBefore && Trigger.isInsert){
        AccountTriggerHandler.setAddress(Trigger.new);        
    }
    
    if(Trigger.isAfter && Trigger.isInsert){
        AccountTriggerHandler.sendAccountCreationEmail(Trigger.new);   
        AccountTriggerHandler.createContact(Trigger.new);
    }
    
    if(Trigger.isAfter && Trigger.isUpdate){
        AccountTriggerHandler.updateOpportunityStage(Trigger.new);
        //AccountTriggerHandler.updateOpportunityAmount(Trigger.new);
    }
    
    if(Trigger.isBefore && Trigger.isUpdate){
        //AccountTriggerHandler.updateOpportunityStage(Trigger.new);
        AccountTriggerHandler.updateOpportunityAmount(Trigger.new);
    }
}