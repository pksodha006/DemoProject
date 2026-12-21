public with sharing class opportunityData {
    
    public List<Opportunity> getOpportunities(OpportunityWrapper oppyWrapper) 
    {        
        String dbquery = 'SELECT Id, Name, Description, CloseDate, Amount, NextStep, Account.Name FROM Opportunity WHERE id != null ';
                
        if(oppyWrapper.oppyName != null && oppyWrapper.oppyName != '') {
            String oppyNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.oppyName) + '%';
            dbquery += 'AND Name LIKE :oppyNameKey ';
        }

        if(oppyWrapper.accountName != null && oppyWrapper.accountName != '') {  
            String accountNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.accountName) + '%';
            dbquery += 'AND Account.Name LIKE :accountNameKey ';
        }  

        if(oppyWrapper.closeDate != null && oppyWrapper.closeDate != '') {
            date closeDateValue = date.valueOf(oppyWrapper.closeDate);
            dbquery += 'AND CloseDate = :closeDateValue ';
        }

        if(oppyWrapper.amount != null && oppyWrapper.amount != '') {
            Decimal amountValue = Decimal.valueOf(oppyWrapper.amount);
            dbquery += 'AND Amount = :amountValue ';
        }

                 
        return Database.query(dbquery+' ORDER BY CreatedDate DESC LIMIT 49999');
    }

    public void insertDownloadFile(OpportunityWrapper oppyWrapper, String csvContent, String fileName) 
    {
        
        Id userId = UserInfo.getUserId();
            
        // Get IP address - prioritize client IP passed from LWC
        OpportunityLib objOpportunityLib = new OpportunityLib();
        String ipAddress = objOpportunityLib.getCurrentUserIPAddress();
        
        // Build search criteria string
        String searchCriteria = objOpportunityLib.buildSearchCriteria(oppyWrapper);
        
        
        // Create ContentVersion to store the CSV file
        if (String.isNotBlank(csvContent)) {
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            cv.VersionData = Blob.valueOf(csvContent);
            cv.IsMajorVersion = true;
            insert cv;
            
            // Link the file to the download log
            String contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
            
             // Create CSV Download Log record
            Download_Log__c downloadLog = new Download_Log__c();
            downloadLog.Downloaded_By__c = userId;
            downloadLog.IP_Address__c = ipAddress;
            downloadLog.Search_Criteria__c = searchCriteria;            
            downloadLog.File_Name__c = fileName;
            downloadLog.DocumentLinkId__c = contentDocumentId;
            insert downloadLog;

            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = contentDocumentId;
            cdl.LinkedEntityId = downloadLog.Id;
            cdl.ShareType = 'V';
            insert cdl;
            
        }


    }  

    public Integer getOpportunityCount(OpportunityWrapper oppyWrapper) {

        String dbquery = 'SELECT COUNT() FROM Opportunity WHERE id != null ';
                
        if(oppyWrapper.oppyName != null && oppyWrapper.oppyName != '') {
            String oppyNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.oppyName) + '%';
            dbquery += 'AND Name LIKE :oppyNameKey ';
        }

        if(oppyWrapper.accountName != null && oppyWrapper.accountName != '') {  
            String accountNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.accountName) + '%';
            dbquery += 'AND Account.Name LIKE :accountNameKey ';
        }  

        if(oppyWrapper.closeDate != null && oppyWrapper.closeDate != '') {
            date closeDateValue = date.valueOf(oppyWrapper.closeDate);
            dbquery += 'AND CloseDate = :closeDateValue ';
        }

        if(oppyWrapper.amount != null && oppyWrapper.amount != '') {
            Decimal amountValue = Decimal.valueOf(oppyWrapper.amount);
            dbquery += 'AND Amount = :amountValue ';
        }


        return Integer.valueOf(Database.countQuery(dbquery));
    }

    public List<Opportunity> getOpportunityviaPagination(OpportunityWrapper oppyWrapper, Integer pageNumber, Integer offsetVal){
        string dbquery = 'SELECT Id, Name, Description, CloseDate, Amount, NextStep, Account.Name FROM Opportunity WHERE id != null ';
                
        if(oppyWrapper.oppyName != null && oppyWrapper.oppyName != '') {
            String oppyNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.oppyName) + '%';
            dbquery += 'AND Name LIKE :oppyNameKey ';
        }

        if(oppyWrapper.accountName != null && oppyWrapper.accountName != '') {  
            String accountNameKey = '%' + String.escapeSingleQuotes(oppyWrapper.accountName) + '%';
            dbquery += 'AND Account.Name LIKE :accountNameKey ';
        }  

        if(oppyWrapper.closeDate != null && oppyWrapper.closeDate != '') {
            date closeDateValue = date.valueOf(oppyWrapper.closeDate);
            dbquery += 'AND CloseDate = :closeDateValue ';
        }

        if(oppyWrapper.amount != null && oppyWrapper.amount != '') {
            Decimal amountValue = Decimal.valueOf(oppyWrapper.amount);
            dbquery += 'AND Amount = :amountValue ';
        }
                 
        return Database.query(dbquery+' ORDER BY CreatedDate DESC LIMIT :pageNumber OFFSET :offsetVal');

    }

    public static void saveCSVToFile(OpportunityWrapper oppyWrapper, String csvContent, String fileName) 
    {

        OpportunityLib objOpportunityLib = new OpportunityLib();
        Id userId = UserInfo.getUserId();
            
        // Get IP address - prioritize client IP passed from LWC
        String ipAddress = objOpportunityLib.getCurrentUserIPAddress();
        
        // Build search criteria string
        String searchCriteria = objOpportunityLib.buildSearchCriteria(oppyWrapper);
        
        
        // Create ContentVersion to store the CSV file
        if (String.isNotBlank(csvContent)) {
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            cv.VersionData = Blob.valueOf(csvContent);
            cv.IsMajorVersion = true;
            insert cv;
            
            // Link the file to the download log
            String contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
            
             // Create CSV Download Log record
            Download_Log__c downloadLog = new Download_Log__c();
            downloadLog.Downloaded_By__c = userId;
            downloadLog.IP_Address__c = ipAddress;
            downloadLog.Search_Criteria__c = searchCriteria;            
            downloadLog.File_Name__c = fileName;
            downloadLog.DocumentLinkId__c = contentDocumentId;
            insert downloadLog;

            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = contentDocumentId;
            cdl.LinkedEntityId = downloadLog.Id;
            cdl.ShareType = 'V';
            insert cdl;
            
        }
    }


}