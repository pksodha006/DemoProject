public with sharing class OpportunityController {
    
    @auraEnabled(cacheable=true)
    public static List<Opportunity> getOpportunities(string oppyName, string closeDate, string amount, string accountName) 
    {
        List<Opportunity> lstopportunity = new List<Opportunity>();        
        try{
            OpportunityData oppyData = new OpportunityData();            
            OpportunityWrapper oppyWrapper = new OpportunityWrapper(oppyName, closeDate, amount, accountName);            
            lstopportunity = oppyData.getOpportunities(oppyWrapper);
            
        }
        catch(Exception e) {
            System.debug('Error: ' + e.getMessage());           
        }
        return lstopportunity;
    }        

    @auraEnabled
    public static Map<String, Object> logCSVDownload(String csvContent, String oppyName, String closeDate, String amount, String accountName, String fileName) {
        try {
            
            OpportunityData oppyData = new OpportunityData();
            OpportunityWrapper oppyWrapper = new OpportunityWrapper(oppyName, closeDate, amount, accountName);
            oppyData.insertDownloadFile(oppyWrapper, csvContent, fileName);
            

            Map<String, Object> response = new Map<String, Object>();
            response.put('success', true);
            response.put('message', 'CSV download logged successfully');
            
            return response;
        }
        catch(Exception e) {
            System.debug('Error logging CSV download: ' + e.getMessage());
            Map<String, Object> response = new Map<String, Object>();
            response.put('success', false);
            response.put('message', 'Error: ' + e.getMessage());
            return response;
        }
    }

    @AuraEnabled(cacheable=true)
    public static Integer getOpportunityCount(string oppyName, string closeDate, string amount, string accountName) 
    {
        try{
            OpportunityWrapper oppyWrapper = new OpportunityWrapper(oppyName, closeDate, amount, accountName);
            OpportunityData oppyData = new OpportunityData();
            return oppyData.getOpportunityCount(oppyWrapper);
        } catch (Exception e) {
            System.debug('Error retrieving opportunity count: ' + e.getMessage());
            return 0; // Return 0 or handle the error as needed
        }       
    }
    
    @auraEnabled
    public static List<Opportunity> getOpportunityviaPagination(string oppyName, string closeDate, string amount, string accountName, integer pageSize, integer offsetVal) 
    {
        List<Opportunity> lstopportunity = new List<Opportunity>();        
        try{
            OpportunityData oppyData = new OpportunityData();            
            OpportunityWrapper oppyWrapper = new OpportunityWrapper(oppyName, closeDate, amount, accountName);            
            lstopportunity = oppyData.getOpportunityviaPagination(oppyWrapper, pageSize, offsetVal);
            
        }
        catch(Exception e) {
            System.debug('Error: ' + e.getMessage());           
        }
        return lstopportunity;
    } 
    
    @auraEnabled
    public static Map<String, Object> saveLogCSVDownload(String oppyName, String closeDate, String amount, String accountName, String selectedColumns) 
    {
        try {
            
            OpportunityData oppyData = new OpportunityData();
            OpportunityWrapper oppyWrapper = new OpportunityWrapper(oppyName, closeDate, amount, accountName);
            
            saveCSDFileBatch batch = new saveCSDFileBatch(oppyWrapper, selectedColumns);
            Id jobId = Database.executeBatch(batch, 200); // Adjust batch size as needed

            Map<String, Object> response = new Map<String, Object>();
            if(jobId != null) {
                response.put('success', true);
                response.put('message', 'CSV download logged successfully. Batch Job ID: ' + jobId);
            } else {
                response.put('success', false);
                response.put('message', 'Failed to initiate batch job for CSV download logging.');
            }
                        
            return response;
        }
        catch(Exception e) {
            System.debug('Error logging CSV download: ' + e.getMessage());
            Map<String, Object> response = new Map<String, Object>();
            response.put('success', false);
            response.put('message', 'Error: ' + e.getMessage());
            return response;
        }
    }

}