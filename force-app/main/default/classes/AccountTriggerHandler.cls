public class AccountTriggerHandler {
    public static void setAddress(List<Account> newAccounts){
        System.debug('In Code--->');
        if(!newAccounts.isEmpty()){
            System.debug('In Code-->');
            for(Account accRec : newAccounts){
                System.debug('In Code');
                System.debug('In Code');
                accRec.ShippingStreet = !String.isBlank(accRec.BillingStreet) ? accRec.BillingStreet : null;
                accRec.ShippingCity = accRec.BillingCity!=Null ? accRec.BillingCity: null;
                accRec.ShippingState = accRec.BillingState!=Null ? accRec.BillingState: null;
                accRec.ShippingCountry = accRec.BillingCountry;
                accRec.ShippingPostalCode = accRec.BillingPostalCode!=Null ? accRec.BillingPostalCode: null;
                accRec.ShippingCountryCode = accRec.BillingCountryCode;
                accRec.ShippingStateCode   = accRec.BillingStateCode;
                System.debug('accRec>> '+accRec);
            }
        }
    }
    
    public static void updateOpportunityStage(List<Account> newAccs){
        Set<id> accIds = new Set<id>();
        DateTime day30= System.now().addDays(-30);
        List<Opportunity> oppToUpdate = new List<Opportunity>();
        for(Account Acc : newAccs){
            accIds.add(Acc.id);
        }
        
        if(accIds.isEmpty()) return; 
        
        for(Opportunity opp : [Select id,StageName,CloseDate from Opportunity 
                               where AccountId IN :accIds AND CreatedDate< :day30 AND StageName!= 'Closed Won']){
                                   opp.StageName = 'Closed Lost';
                                   opp.CloseDate=system.today();
                                   oppToUpdate.add(opp);
                               }
        if(!oppToUpdate.isEmpty()){
            update oppToUpdate;
        }
        
    }
    
    public static void sendAccountCreationEmail(List<Account> accRecs){
        String[] userEmails = new String[]{};
            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        for(User userRec : [Select id,Email,Profile.Name from User where Profile.Name='System Administrator']){
            if(userRec.Email!= null){
                userEmails.add(userRec.Email);
            }
        }
        
        if(userEmails.isEmpty()) return;
        
        for(Account acc : accRecs){
            //Assigning a single Mail to send
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            //Assigning the Sender Name for Mail
            mail.setSenderDisplayName('Salesforce');
            //We are make all this below fields as false because those are not needed for now
            mail.setUseSignature(false);
            mail.setBccSender(false);
            mail.setSaveAsActivity(false);
            //Assigning the receiver Mail Address
            mail.toAddresses = userEmails;
            //Assign the Subject of the Mail
            mail.setSubject('New Account was Created.');
            //A variable to write the body of the Mail
            String body = 'Dear System Administrator, <br/>';
            body += 'An account has been created and name is '+acc.Name+'.';
            //Assigning the variable in which we wrote the body to the Mail Body
            mail.setHtmlBody(body);
            //Adding each single mail to be sent to the list of mails
            mails.add(mail);
            if(mails.size()>0){
                //" Messaging.sendEmail(mails) " is used to send the list of mails
                Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
                //we are checking if the mails are sent or not.
                if (results[0].success)
                {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: '+ results[0].errors[0].message);
                }
            }
        }
    }
    
    public static void updateOpportunityAmount(List<Account> accRecs){
        Set<Id> accIds = new Set<id>();
        List<Account> accsToUpdate = new List<Account>();
        for(Account accRec : accRecs){
            accIds.add(accRec.id);
        }
        
        List<AggregateResult> ar = [Select AccountId,Sum(Amount) totalAmount from Opportunity where AccountId IN :accIds
                                   Group by AccountId];
        
        for(AggregateResult arRec : ar){
            Id accId = (Id)arRec.get('AccountId');
            Double TotalAmount = (Double)arRec.get('totalAmount')!= null ? (Decimal)arRec.get('totalAmount') : 0;
            accsToUpdate.add(new Account(Id=accId,Total_Opportunity_Amount__c=TotalAmount)); 
            /*if (TriggerRecursionHandler.processedAccountIds.contains(accId)) {
                continue;
            }
            TriggerRecursionHandler.processedAccountIds.add(accId);
        }
        if(!accsToUpdate.isEmpty()){
            Update accsToUpdate;*/
        }
    }
    
    public static void createContact(List<Account> accRecs){
        List<Contact> conToInsert = new List<Contact>();
        List<Account> accToUpdate = new List<Account>();
        for(Account acc : accRecs){
            conToInsert.add(new Contact(LastName = acc.Name, AccountId = acc.id));
        }
        
        if(!conToInsert.isEmpty()){
            insert conToInsert;
        }
        
        for(Contact con : conToInsert){
            accToUpdate.add(new Account(id=con.AccountId,Client_Contact__c=con.id));
            if (TriggerRecursionHandler.processedAccountIds.contains(con.AccountId)) {
                continue;
            }
            TriggerRecursionHandler.processedAccountIds.add(con.AccountId);
        }
        
        if(!accToUpdate.isEmpty()){
            update accToUpdate;
        }
    }
}