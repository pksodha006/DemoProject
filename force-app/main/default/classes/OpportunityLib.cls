public class OpportunityLib {

    public String getCurrentUserIPAddress() 
    {       
        String ipAddress = 'N/A';
                
        if (RestContext.request != null) {
            ipAddress = RestContext.request.remoteAddress;
        } else {
            
            List<LoginHistory> loginHistory = [
                SELECT SourceIp 
                FROM LoginHistory 
                WHERE UserId = :UserInfo.getUserId() 
                ORDER BY LoginTime DESC 
                LIMIT 1
            ];
            
            if (!loginHistory.isEmpty()) {
                ipAddress = loginHistory[0].SourceIp;
            }
        }
        
        return ipAddress;
        
    }

    public String buildSearchCriteria(OpportunityWrapper oppyWrapper) {
        List<String> criteria = new List<String>();
        
        if (String.isNotBlank(oppyWrapper.oppyName)) {
            criteria.add('Opportunity Name: "' + oppyWrapper.oppyName+ '"');
        }
        if (String.isNotBlank(oppyWrapper.closeDate)) {
            criteria.add('Close Date: ' + oppyWrapper.closeDate);
        }
        if (String.isNotBlank(oppyWrapper.amount)) {
            criteria.add('Amount: ' + oppyWrapper.amount);
        }
        if (String.isNotBlank(oppyWrapper.accountName)) {
            criteria.add('Account Name: "' + oppyWrapper.accountName + '"');
        }
        
        return criteria.isEmpty() ? 'No filters' : String.join(criteria, ' | ');
    }     
    
    public String getColumnValue(Opportunity opp, String columnName) {
        String value = '';
        
        try {
            switch on columnName {
                when 'Opportunity Name' {
                    value = opp.Name;
                }
                when 'Opportunity Description' {
                    value = opp.Description != null ? opp.Description : '';
                }
                when 'Opportunity Close Date' {
                    value = opp.CloseDate != null ? String.valueOf(opp.CloseDate) : '';
                }
                when 'Opportunity Amount' {
                    value = opp.Amount != null ? String.valueOf(opp.Amount) : '';
                }                
                when 'Next Steps' {
                    value = opp.NextStep != null ? opp.NextStep : '';
                }
                when 'Account Name' {
                    value = opp.Account != null && opp.Account.Name != null ? opp.Account.Name : '';
                }                
                when else {
                    value = '';
                }
            }
        } catch (Exception e) {
            System.debug('Error getting column value: ' + e.getMessage());
            value = '';
        }
        
        return value;
    }

}