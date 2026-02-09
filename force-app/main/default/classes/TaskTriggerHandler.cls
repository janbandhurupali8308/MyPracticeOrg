public class TaskTriggerHandler {
    public static void checkDeleteUser(List<task> taskRecs){
        Id pid = Userinfo.getProfileId(); 
        Profile pname=[select Name from Profile where id=:pid];
        for(task tskRec : taskRecs){
            if(pname.Name!='System Administrator'){
                tskRec.addError('No Access for Deletion. Reach out to the Admin');
            }
        }
    }
}