public with sharing class CallBackPlatFormEventImpl implements EventBus.EventPublishSuccessCallback, EventBus.EventPublishFailureCallback{
    
    public void onSuccess(EventBus.SuccessResult results) {
        system.debug('Successs Event');
        List<String> successIds = results.getEventUuids();
        system.debug('Successs Event' + successIds);
        createTask(successIds, true);
    }

    public void onFailure(EventBus.FailureResult results) {
        List<String> errorIds = results.getEventUuids();
        system.debug('Failure Event' + errorIds);
        createTask(errorIds, false);
    }

    private void createTask(List<String> eventIds, boolean isSuccess) {
        List<Task> tasksToInsert = new List<Task>();

        if(isSuccess) {
            for (String eventId : eventIds) {
            Task task = new Task();
            task.Subject = 'Platform Event Processing Successfully';            
            task.Description = 'Event ID: ' + eventId;
            tasksToInsert.add(task);
        }
        } else {
            for (String eventId : eventIds) 
            {
                Task task = new Task();
                task.Subject = 'Platform Event Processing Failed';                
                task.Description = 'Event ID: ' + eventId;
                tasksToInsert.add(task);
            }
        }

        
        
        if (!tasksToInsert.isEmpty()) {
            system.debug('taskkk -> '+tasksToInsert);
            insert tasksToInsert;
        }
    }
    
}