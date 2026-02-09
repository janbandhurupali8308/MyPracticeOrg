public class ContactTriggerHandler {
    public static void preventDuplicate(List<Contact> newCons){
        Map<String,Contact> emails = new Map<String,Contact>();
        Map<String,Contact> phones = new Map<String,Contact>();
        Set<String> emailIds = new Set<String>();
        Set<String> phoneNos = new Set<String>();
        for(contact con : newCons){
            if(con.email!=Null){
                emails.put(con.email,con);
            }
            if(con.Phone!=Null){
                phones.put(con.Phone,con);
            }
        }
        
        for(Contact conRec : [Select id,Phone,Email from Contact where 
                              Email IN :emails.keyset() OR Phone IN :phones.keyset()]){
                                  if(conRec.Email != Null) emailIds.add(conRec.Email);
                                  if(conRec.Phone != Null) phoneNos.add(conRec.Phone);
                              }
        
        for(Contact con : newCons){
            if(con.email!=Null && con.Phone!=Null && emailIds.contains(con.email) && phoneNos.contains(con.Phone)){
                con.addError('The contact with this email '+con.email+' & Phone number '+con.phone+ ' already exists!');
            }else{
                if(con.email!=Null && emailIds.contains(con.email)){
                    con.email.addError('The contact with this email '+con.email+ ' already exists!');
                }
                if(con.Phone!=Null && phoneNos.contains(con.Phone)){
                    con.phone.addError('The contact with this phone '+con.phone+ ' already exists!');
                }
            }           
    }
}
}