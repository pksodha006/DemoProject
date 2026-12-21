public class OpportunityWrapper 
{
    public string oppyName {get; set;}
    public string closeDate {get; set;}
    public string amount { get; set;}
    public string accountName { get; set;}
    
    public OpportunityWrapper() {
    }

    public OpportunityWrapper(string oppyName, string closeDate, string amount, string accountName) {
        this.oppyName = oppyName;
        this.closeDate = closeDate;
        this.amount = amount;
        this.accountName = accountName;
    }
}