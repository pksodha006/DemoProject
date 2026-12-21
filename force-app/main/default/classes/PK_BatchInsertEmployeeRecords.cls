public with sharing class PK_BatchInsertEmployeeRecords implements Database.Batchable<SObject>, Database.Stateful {
    
    private List<PK_Employee__c> employeeRecords;
    
    public PK_BatchInsertEmployeeRecords() {
        employeeRecords = new List<PK_Employee__c>();
        for(Integer i = 0; i < 50; i++) {
            PK_Employee__c employee = new PK_Employee__c();
            employee.Name = 'Employee Name via Batch ' + (i + 1);
            employeeRecords.add(employee);
        }        
    }

    public Iterable<SObject> start(Database.BatchableContext bc) {
        return employeeRecords;
    }

    public void execute(Database.BatchableContext bc, List<PK_Employee__c> scope) {
        
        if(scope != null && !scope.isEmpty()) {
            Database.SaveResult[] results = Database.insert(scope, false);
        }        
    }

    Public void finish(Database.BatchableContext bc) {
        // Optional: Add any post-processing logic here if needed
    }

}