public class OpportunityLineItemTriggerHandler {
    public static void addLineItemSerialNo(List<OpportunityLineItem> newRecs) {
        
        Set<Id> oppIds = new Set<Id>();
        for (OpportunityLineItem oli : newRecs) {
            if (oli.OpportunityId != null) {
                oppIds.add(oli.OpportunityId);
            }
        }
        
        if (oppIds.isEmpty()) return;
        
        Map<Id, Integer> oppIdVsMaxSerial = new Map<Id, Integer>();
        
        for (AggregateResult ar : [
            SELECT OpportunityId oppId,
            MAX(Serial_No__c) maxSerial
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :oppIds
            GROUP BY OpportunityId ALL ROWS
        ]) {
            Object val = ar.get('maxSerial');
            if (val != null) {
                oppIdVsMaxSerial.put(
                    (Id) ar.get('oppId'),
                    Integer.valueOf((String) val)
                );
            }
        }
        
        // Track increments within same transaction
        Map<Id, Integer> runningCounter = new Map<Id, Integer>();
        
        for (OpportunityLineItem oli : newRecs) {
            if (oli.OpportunityId == null) continue;
            
            Integer base =
                oppIdVsMaxSerial.containsKey(oli.OpportunityId)
                ? oppIdVsMaxSerial.get(oli.OpportunityId)
                : 0;
            
            Integer next =
                runningCounter.containsKey(oli.OpportunityId)
                ? runningCounter.get(oli.OpportunityId) + 1
                : base + 1;
            
            oli.Serial_No__c = String.valueOf(next);
            runningCounter.put(oli.OpportunityId, next);
        }
    }
    
    public static void checkProductType(List<OpportunityLineItem> newRec){
        Set<Id> oppIds = new Set<Id>();
        Set<Id> productIds = new Set<Id>();
        for(OpportunityLineItem oli : newRec){
            if(oli.OpportunityId != Null ) oppIds.add(oli.OpportunityId);
            if(oli.Product2Id != Null ) productIds.add(oli.Product2Id);
        }
        
        Map<Id,Opportunity> oppMap = new Map<Id,Opportunity>([Select id,Product_Family__c from Opportunity where Id IN :OppIds]);
        Map<Id,Product2> prodMap = new Map<Id,Product2>([Select id,Family from Product2 where Id IN :productIds]);
        
        for(OpportunityLineItem oli : newRec){
            if(oli.OpportunityId != Null && oli.Product2Id != Null){
                if(oppMap.containsKey(oli.OpportunityId) && prodMap.containsKey(oli.Product2Id) && oppMap.get(oli.OpportunityId).Product_Family__c != prodMap.get(oli.Product2Id).Family){
                    oli.addError('The Product family does not match.');
                }
            }               
        }
    }
    
    public static void sendEmail(List<OpportunityLineItem> newRecs){
        Set<Id> oppIds = new Set<Id>();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(OpportunityLineItem oli : newRecs){
            if(oli.OpportunityId != Null){
                oppIds.add(oli.OpportunityId);
            }
        }
        
        Map<Id,Opportunity> oppIdToOpp = new Map<Id,Opportunity>([Select id,Account.Client_Contact__r.Email,Account.Client_Contact__r.LastName from Opportunity where ID IN :OppIds]);
        for(OpportunityLineItem oli : newRecs){
            if(oli.OpportunityId != Null && oppIdToOpp.containsKey(oli.OpportunityId) && oppIdToOpp.get(oli.OpportunityId).Account.Client_Contact__r.Email !=Null){
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTargetObjectId(oppIdToOpp.get(oli.OpportunityId).Account.Client_Contact__c);
                mail.setSenderDisplayName('System Administrator');
                mail.setUseSignature(false);
                mail.setBccSender(false);
                mail.setSaveAsActivity(false);
                mail.setSubject('New Opportunity Product was Created.');
                String body = 'Dear '+oppIdToOpp.get(oli.OpportunityId).Account.Client_Contact__r.LastName+', <br/>';
                body += 'Your Order has been proceed.<br/>';
                body +='Order detail is below.<br/>';
                body +='Product Name : '+oli.Name+'.<br/>';
                body +='Product Code : '+oli.ProductCode+'.<br/>';
                body +='Unit Price : '+oli.UnitPrice+'.<br/>';
                body +='List Price : '+oli.ListPrice+'.<br/>';
                body +='Thanks <br/>'+oli.CreatedBy.Name;
                mail.setHtmlBody(body);
                mail.toAddresses = new String[]{oppIdToOpp.get(oli.OpportunityId).Account.Client_Contact__r.Email};
                    emails.add(mail);            
            }
        }
        
        if(emails.size()>0){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(emails);
            if (results[0].success)
            {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: '+ results[0].errors[0].message);
            }
        }
        
    }
    
    public static void updateAvailableQuantity(List<OpportunityLineItem> newRecs){
        Map<Id,Decimal> prodIdToQuanity = new Map<Id,Decimal>();
        List<Product2> prodToUpdate = new List<Product2>();
        for(OpportunityLineItem oli : newRecs){
            if(oli.Quantity!=Null && oli.Product2Id!=Null){
                prodIdToQuanity.put(
                    oli.Product2Id,
                    (prodIdToQuanity.get(oli.Product2Id) == null ? 0 : prodIdToQuanity.get(oli.Product2Id))
                    + oli.Quantity
                );               
            }
        }
        
        for(Product2 prod : [Select id,Available_Quantity__c,Total_Quantity__c from Product2 where ID IN :prodIdToQuanity.keyset()]){
            Product2 prodRec = new Product2();
            prodRec.id = prod.id;
            prodRec.Available_Quantity__c = prodIdToQuanity.containskey(prod.id) ? prod.Total_Quantity__c - prodIdToQuanity.get(prod.id) : prodRec.Available_Quantity__c; 
            prodToUpdate.add(prodRec);
        }
        if(!prodToUpdate.isEmpty()){
            update prodToUpdate;
        }
    }
}