public with sharing class saveCSDFileBatch implements Database.Batchable<SObject>, Database.Stateful  {
    
    public string selectedColumns;
    public string filterColumns;
    public string csvContent;    
    public OpportunityWrapper oppyWrapper;
    
    
    public saveCSDFileBatch(OpportunityWrapper oppyWrapper,string selectedColumns) {
        this.selectedColumns = selectedColumns;
        //this.filterColumns = OpportunityLib.getFilterColumnsString(oppyWrapper);
        this.oppyWrapper = oppyWrapper;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) 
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
       
        return Database.getQueryLocator(dbquery + ' ORDER BY CreatedDate DESC');
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) 
    {

        try{
            List<Opportunity> opportunities = (List<Opportunity>)scope;
            OpportunityLib objOpportunityLib = new OpportunityLib();
            //Build CSV content based on selected columns
            //String csvContent = '';
            if(String.isNotBlank(this.selectedColumns)) {
                csvContent = this.selectedColumns + '\n';
            }

            String csvRows = '';
            system.debug('Selected columns for CSV: ' + this.selectedColumns);
            for (Opportunity opp : opportunities) {
                List<String> rowValues = new List<String>();
                
                for (String column : this.selectedColumns.split(',')) {
                    String columnName = column.trim();
                    String value = objOpportunityLib.getColumnValue(opp, columnName);
                    rowValues.add(value);
                }
                
                csvRows += String.join(rowValues, ',') + '\n';
            }
            
            csvContent += csvRows;                    
            }
            catch(Exception e) {
                System.debug('Error: ' + e.getMessage());
            }               
    }

    public void finish(Database.BatchableContext BC) {
        String fileName = 'Opportunities_' + Datetime.now().format('yyyyMMdd_HHmmss') + '.csv';
        opportunityData.saveCSVToFile(oppyWrapper, csvContent, fileName);
    }

}