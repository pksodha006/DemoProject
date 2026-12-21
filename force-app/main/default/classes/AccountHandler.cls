public with sharing class AccountHandler {
    public static void handleBeforeAccountDelete(Map<Id, Account> oldAccountMap) {
        set<String> setActIds = new Set<String>();
        
        for(case objCase : [SELECT Id, AccountId FROM Case WHERE AccountId IN :oldAccountMap.keySet() AND Status = 'Closed']) {
            setActIds.add(objCase.AccountId);
        }

        List<Opportunity> oppsToDelete = new List<Opportunity>();
        for(String actId : setActIds) {
           if(oldAccountMap.containsKey(actId)) {
               Account acc = oldAccountMap.get(actId);
               acc.addError('Cannot delete Account with Closed Cases. Please resolved the cases before deleting the account...!!!!');
           }
        }             
       
    }
}