/**
 * Synchronizes activated Orders to the external ERP.
 *
 * The synchronous entry point only flags eligible Orders as "Processing" and hands the
 * callouts to a Queueable job. This avoids the "uncommitted work pending" error that occurs
 * when a callout follows DML in the same transaction, and keeps callouts within governor limits.
 */
public with sharing class OrderSyncService {
    @TestVisible
    private static final String ERP_ENDPOINT = 'callout:ERP_Credential/orders';
    private static final String ORDER_STATUS_ACTIVATED = 'Activated';
    private static final String SYNC_STATUS_PROCESSING = 'Processing';
    private static final String SYNC_STATUS_SYNCED = 'Synced';
    private static final String SYNC_STATUS_FAILED = 'Failed';
    private static final Integer CALLOUT_TIMEOUT_MS = 30000;

    /** Max callouts per Queueable execution (platform limit is 100 per transaction). */
    @TestVisible
    private static final Integer CALLOUT_CHUNK_SIZE = 50;

    /**
     * Marks activated Orders as "Processing" and queues the ERP sync.
     * Orders that are not activated or not visible to the running user are ignored.
     *
     * @param orderIds Ids of the Orders to sync
     * @throws AuraHandledException if the Orders cannot be flagged or the job cannot be queued
     */
    @AuraEnabled
    public static void syncOrdersToERP(List<Id> orderIds) {
        if (orderIds == null || orderIds.isEmpty()) {
            return;
        }

        try {
            List<Order> ordersToUpdate = new List<Order>();
            for (Order activatedOrder : [
                SELECT Id
                FROM Order
                WHERE Id IN :new Set<Id>(orderIds) AND Status = :ORDER_STATUS_ACTIVATED
                WITH USER_MODE
            ]) {
                ordersToUpdate.add(new Order(Id = activatedOrder.Id, Sync_Status__c = SYNC_STATUS_PROCESSING));
            }

            if (ordersToUpdate.isEmpty()) {
                return;
            }

            update as user ordersToUpdate;
            System.enqueueJob(new OrderSyncJob(new List<Id>(new Map<Id, Order>(ordersToUpdate).keySet())));
        } catch (Exception e) {
            AuraHandledException auraException = new AuraHandledException('Unable to start the order sync.');
            auraException.setMessage('Unable to start the order sync: ' + e.getMessage());
            throw auraException;
        }
    }

    /**
     * Sends Orders to the ERP in chunks and records the outcome on each Order.
     * Chains itself until all Order Ids have been processed.
     */
    public with sharing class OrderSyncJob implements Queueable, Database.AllowsCallouts {
        private final List<Id> orderIds;

        /**
         * @param orderIds Ids of the Orders still to be sent to the ERP
         */
        public OrderSyncJob(List<Id> orderIds) {
            this.orderIds = orderIds;
        }

        /**
         * @param context Queueable context supplied by the platform
         */
        public void execute(QueueableContext context) {
            Integer chunkEnd = Math.min(CALLOUT_CHUNK_SIZE, orderIds.size());
            List<Id> currentChunk = new List<Id>();
            for (Integer i = 0; i < chunkEnd; i++) {
                currentChunk.add(orderIds[i]);
            }

            List<Order> resultUpdates = new List<Order>();
            Http http = new Http();
            for (Order order : [
                SELECT Id, Status, TotalAmount, AccountId, External_Id__c
                FROM Order
                WHERE Id IN :currentChunk
                WITH USER_MODE
            ]) {
                resultUpdates.add(new Order(Id = order.Id, Sync_Status__c = sendToErp(http, order)));
            }

            if (!resultUpdates.isEmpty()) {
                for (Database.SaveResult result : Database.update(resultUpdates, false, AccessLevel.USER_MODE)) {
                    if (!result.isSuccess()) {
                        System.debug(LoggingLevel.ERROR, 'Order sync status update failed: ' + result.getErrors());
                    }
                }
            }

            if (orderIds.size() > chunkEnd) {
                System.enqueueJob(new OrderSyncJob(trimProcessed(chunkEnd)));
            }
        }

        private List<Id> trimProcessed(Integer processedCount) {
            List<Id> remaining = new List<Id>();
            for (Integer i = processedCount; i < orderIds.size(); i++) {
                remaining.add(orderIds[i]);
            }
            return remaining;
        }

        private String sendToErp(Http http, Order order) {
            HttpRequest request = new HttpRequest();
            request.setEndpoint(ERP_ENDPOINT);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setTimeout(CALLOUT_TIMEOUT_MS);
            request.setBody(JSON.serialize(order));

            try {
                HttpResponse response = http.send(request);
                Boolean isSuccess = response.getStatusCode() >= 200 && response.getStatusCode() < 300;
                return isSuccess ? SYNC_STATUS_SYNCED : SYNC_STATUS_FAILED;
            } catch (CalloutException e) {
                return SYNC_STATUS_FAILED;
            }
        }
    }
}
