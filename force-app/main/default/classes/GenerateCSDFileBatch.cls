public  class GenerateCSDFileBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    public string selectedColumns;
    public string filterColumns;
    public string csvContent;    
    public OpportunityWrapper oppyWrapper;
    
    
    public GenerateCSDFileBatch(OpportunityWrapper oppyWrapper,string selectedColumns) {
        this.selectedColumns = selectedColumns;
        this.filterColumns = OpportunityLib.getFilterColumnsString(oppyWrapper);
        this.oppyWrapper = oppyWrapper;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, Name, CloseDate, Amount, Account.Name FROM Opportunity';
        return Database.getQueryLocator(query +' '+ filterColumns + ' ORDER BY CreatedDate DESC');
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) 
    {

        try{
            List<Opportunity> opportunities = (List<Opportunity>)scope;
        
        //Build CSV content based on selected columns
        String csvContent = '';
        if(String.isNotBlank(this.selectedColumns)) {
           csvContent = this.selectedColumns + '\n';
        }

        String csvRows = '';
        
        for (Opportunity opp : opportunities) {
            List<String> rowValues = new List<String>();
            
            for (String column : this.selectedColumns.split('\n')) {
                String columnName = column.trim();
                String value = OpportunityLib.getColumnValue(opp, columnName);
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
        String fileName = 'Opportunities_Search_' + Datetime.now().format('yyyyMMdd_HHmmss') + '.csv';
        opportunityData.saveCSVToFile(oppyWrapper, csvContent, fileName);
    }
    
}