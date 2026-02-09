public class LeadTriggerHandler {
    public static void cloneLeads(List<Lead> leads){
        List<Lead> leadsToInsert = new List<Lead>();
        if(TriggerRecursionHandler.hasRun){
            return;
        }
        TriggerRecursionHandler.hasRun = true;
        
        for(Lead rec : leads){
            Lead cloneLead = rec.clone(false, true, false, false); // don't clone Id, keep read-only fields optional
            cloneLead.Company = rec.Company + ' - Copy'; // example to make it unique
            cloneLead.Email = null; // avoid duplicate email error
            leadsToInsert.add(cloneLead);
        }
        if(!leadsToInsert.isEmpty()){
            insert leadsToInsert;
        }
    }
    
    public static void sendCreationEmail(List<Lead> leads){
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Messaging.SendEmailResult[] results = new Messaging.SendEmailResult[]{};
        EmailTemplate emTemp = [SELECT Id FROM EmailTemplate WHERE Name = 'Pdf Attached Email for Lead' LIMIT 1];
        for(Lead rec : leads){
            if(rec.Email != Null){
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();         
                mail.setTargetObjectId(rec.Id);       // Lead Id
                mail.setTemplateId(emTemp.Id);        // Email Template Id
                mail.setToAddresses(new String[] { rec.Email });
               // mail.setWhatId(rec.Id);               // Context record
                mail.setSaveAsActivity(true);               
                emails.add(mail);
            }
        }
        if(!emails.isEmpty()){
            results = Messaging.sendEmail(emails);
        }
    }
}