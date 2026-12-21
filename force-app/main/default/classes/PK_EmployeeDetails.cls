public with sharing class PK_EmployeeDetails {
    
    @AuraEnabled(cacheable=true)
    public static map<string, string> getDepartments() {
        Map<string, string> departmentMap = new Map<string, string>();
        for (PK_Department__c dept : [SELECT Id, Name FROM PK_Department__c]) {
            departmentMap.put(dept.Id, dept.Name);
        }
        return departmentMap;
    }

}