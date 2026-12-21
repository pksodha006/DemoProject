public with sharing class StudentPlatformEventPublish {
    
    public static void publishStudentEvent() {
        List<Student_Data__e> eventsToPublish = new List<Student_Data__e>();
        eventsToPublish.add(new Student_Data__e(
            Student_Name__c = 'Narsimha Rathod',
            Birth_Date__c = Date.newInstance(1950, 5, 22)
        ));
        eventsToPublish.add(new Student_Data__e(
            Student_Name__c = 'Rameshbhai Bhatti',
            Birth_Date__c = Date.newInstance(1901, 10, 1)
        ));
        CallBackPlatFormEventImpl objCallback = new CallBackPlatFormEventImpl();
               
        Database.SaveResult[] results = EventBus.publish(eventsToPublish, objCallback);       
        for (Database.SaveResult result : results) {
            if (result.isSuccess()) {
                System.debug('Successfully published event: ' + result.getId());
            } else {
                System.debug('Failed to publish event: ' + result.getErrors()[0].getMessage());
            }
        }
    }


    public static void handleAfterInsert(Map<Id, PK_Student__c> newStudentMap) {
        List<PK_Student__c> studentlist = new List<PK_Student__c>();
        for (PK_Student__c student : newStudentMap.values()) {
            //student.Student_Name__c = student.Name;
            studentlist.add(new PK_Student__c(
                First_Name__c = student.First_Name__c,
                Birth_Date__c = student.Birth_Date__c
            ));   
        }
        
    }

}