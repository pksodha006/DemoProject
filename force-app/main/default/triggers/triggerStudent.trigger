trigger triggerStudent on PK_Student__c (after insert, after delete) {
    if(Trigger.isAfter && Trigger.isInsert){
        StudentPlatformEventPublish.handleAfterInsert(Trigger.newMap);
    }    
}