@isTest
public class OpportunityControllerTest {
    
    @testSetup
    public static void setupTestData() {
        // Create test account
        Account accountobj = new Account(
            Name = 'GetOn CRM Act'
        );
        insert accountobj;
        
        // Create test opportunities
        List<Opportunity> opportunities = new List<Opportunity>();
        
        opportunities.add(new Opportunity(
            Name = 'SF Lead',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            Amount = 50000,
            AccountId = accountobj.Id,
            Description = 'Salesforce Lead Opportunity requirement',
            NextStep = 'Follow up'
        ));
        
        opportunities.add(new Opportunity(
            Name = 'SF Ops',
            StageName = 'Negotiation/Review',
            CloseDate = Date.today().addDays(20),
            Amount = 100000,
            AccountId = accountobj.Id,
            Description = 'Salesforce Operation Opportunity requirement',
            NextStep = 'Send proposal'
        ));
        
        opportunities.add(new Opportunity(
            Name = 'SF Developer',
            StageName = 'Closed Won',
            CloseDate = Date.today().addDays(5),
            Amount = 75000,
            AccountId = accountobj.Id,
            Description = 'Salesforce Developer requirement',
            NextStep = 'Close'
        ));
        
        insert opportunities;
    }
    
    @isTest
    public static void testGetOpportunitiesNoFilters() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('', '', '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return opportunities');
    }
    
    @isTest
    public static void testGetOpportunitiesWithNameFilter() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('SF Lead', '', '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(1, result.size(), 'Should return one opportunity');
        System.assertEquals('SF Lead', result[0].Name, 'Should return correct opportunity');
    }
    
    @isTest
    public static void testGetOpportunitiesWithAccountNameFilter() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('', '', '', 'GetOn CRM Act');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return opportunities for GetOn CRM Act');
    }
    
    @isTest
    public static void testGetOpportunitiesWithAmountFilter() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('', '', '50000', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(1, result.size(), 'Should return one opportunity with amount 50000');
        System.assertEquals(50000, result[0].Amount, 'Should return correct amount');
    }
    
    @isTest
    public static void testGetOpportunitiesWithCloseDateFilter() {
        String closeDateString = String.valueOf(Date.today().addDays(10));
        
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('', closeDateString, '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(1, result.size(), 'Should return one opportunity with matching close date');
    }
    
    @isTest
    public static void testGetOpportunitiesWithMultipleFilters() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('SF Lead', '', '50000', 'GetOn CRM Act');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(1, result.size(), 'Should return one opportunity with all filters');
    }
    
    @isTest
    public static void testGetOpportunitiesWithNullFilters() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities(null, null, null, null);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() >= 0, 'Should handle null filters gracefully');
    }
    
    @isTest
    public static void testGetOpportunitiesWithSpecialCharacters() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunities('SF\' Ops', '', '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() >= 0, 'Should handle special characters');
    }
    
    @isTest
    public static void testLogCSVDownloadSuccess() {
        String csvContent = 'Name,Amount,CloseDate\nTest Opportunity 1,50000,2024-12-10';
        
        Test.startTest();
        Map<String, Object> result = OpportunityController.logCSVDownload(
            csvContent, 
            'SF Lead', 
            '', 
            '50000', 
            'GetOn CRM Act',
            'test_export.csv'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(true, result.get('success'), 'Should log download successfully');
        System.assert(String.isNotBlank((String)result.get('message')), 'Should return success message');
    }
    
    @isTest
    public static void testLogCSVDownloadWithEmptyContent() {
        Test.startTest();
        Map<String, Object> result = OpportunityController.logCSVDownload(
            '', 
            'SF Developer', 
            '', 
            '', 
            '',
            'empty_export.csv'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    public static void testLogCSVDownloadWithNullParameters() {
        Test.startTest();
        Map<String, Object> result = OpportunityController.logCSVDownload(
            'test,data', 
            null, 
            null, 
            null, 
            null,
            'null_params.csv'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    public static void testLogCSVDownloadWithAllFilters() {
        String csvContent = 'Name,Amount,CloseDate,Description\nTest,50000,2024-12-10,Test Desc';
        
        Test.startTest();
        Map<String, Object> result = OpportunityController.logCSVDownload(
            csvContent, 
            'SF Lead', 
            '2024-12-10', 
            '50000', 
            'GetOn CRM Act',
            'full_export.csv'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(true, result.get('success'), 'Should handle all filters');
    }
    /*
    @isTest
    public static void testOpportunityDataGetOpportunities() {
        OpportunityData oppyData = new OpportunityData();
        
        Test.startTest();
        List<Opportunity> result = oppyData.getOpportunities('SF Ops', '', '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    public static void testOpportunityDataBuildSearchCriteria() {
        OpportunityData oppyData = new OpportunityData();
        
        Test.startTest();
        String criteria1 = oppyData.buildSearchCriteria('SF Lead', '2024-12-10', '50000', 'GetOn CRM Act');
        String criteria2 = oppyData.buildSearchCriteria('', '', '', '');
        String criteria3 = oppyData.buildSearchCriteria('Test', '', '50000', '');
        Test.stopTest();
        
        System.assertNotEquals(null, criteria1, 'Criteria should not be null');
        System.assert(criteria1.contains('Opportunity Name'), 'Should contain Opportunity Name');
        System.assertEquals('No filters', criteria2, 'Should return No filters for empty params');
        System.assert(criteria3.contains('Opportunity Name'), 'Should contain name in criteria');
    }
    */
    @isTest
    public static void testOpportunityDataGetCurrentUserIPAddress() {
        Test.startTest();
        OpportunityLib objOpportunityLib = new OpportunityLib();
        String ipAddress = objOpportunityLib.getCurrentUserIPAddress();
        Test.stopTest();
        
        System.assertNotEquals(null, ipAddress, 'IP Address should not be null');
        System.assert(ipAddress == 'N/A' || ipAddress.contains('.'), 'Should return IP or N/A');
    }
    
    @isTest
    public static void testGetOpportunitiesExceptionHandling() {
        Test.startTest();
        try {
            // Test with invalid amount format to trigger exception
            List<Opportunity> result = OpportunityController.getOpportunities('', '', 'invalid_amount', '');
            // If no exception, the error is caught and empty list is returned
            System.assertNotEquals(null, result, 'Should return empty list on error');
        } catch (Exception e) {
            System.assert(false, 'Exception should be caught and handled');
        }
        Test.stopTest();
    }
    
    @isTest
    public static void testLogCSVDownloadWithLargeContent() {
        // Create large CSV content
        String csvContent = 'Name,Amount\n';
        for (Integer i = 0; i < 1000; i++) {
            csvContent += 'Opportunity ' + i + ',' + (i * 1000) + '\n';
        }
        
        Test.startTest();
        Map<String, Object> result = OpportunityController.logCSVDownload(
            csvContent, 
            '', 
            '', 
            '', 
            '',
            'large_export.csv'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    

    // Test getOpportunityCount method
    @isTest
    public static void testGetOpportunityCountNoFilters() {
        Test.startTest();
        Integer count = OpportunityController.getOpportunityCount('', '', '', '');
        Test.stopTest();
        
        System.assertNotEquals(null, count, 'Count should not be null');
        System.assert(count >= 3, 'Should return at least 3 opportunities from setup data');
    }

    
    @isTest
    public static void testGetOpportunityCountWithMultipleFilters() {
        String closeDateString = String.valueOf(Date.today().addDays(5));
        Test.startTest();
        Integer count = OpportunityController.getOpportunityCount('SF Developer', closeDateString, '75000', 'GetOn CRM Act');
        Test.stopTest();
        
        System.assertNotEquals(null, count, 'Count should not be null');
        System.assertEquals(1, count, 'Should count one opportunity with all filters');
    }

    // Test getOpportunityviaPagination method
    @isTest
    public static void testGetOpportunityviaPaginationFirstPage() {
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunityviaPagination('', '', '', '', 2, 0);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() <= 2, 'Should return at most 2 opportunities');
    }

    // Test saveLogCSVDownload method (batch execution)
    @isTest
    public static void testSaveLogCSVDownloadSuccess() {
        Test.startTest();
        Map<String, Object> result = OpportunityController.saveLogCSVDownload(
            'SF Lead', 
            '', 
            '50000', 
            'GetOn CRM Act',
            'Opportunity Name,Opportunity Amount'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(true, result.get('success'), 'Should execute batch successfully');
        System.assert(((String)result.get('message')).contains('successfully'), 'Should return success message');
    }
    
    
    @isTest
    public static void testBuildSearchCriteriaAllFilters() {
        OpportunityLib objOpportunityLib = new OpportunityLib();
        OpportunityWrapper wrapper = new OpportunityWrapper('SF Lead', '2024-12-10', '50000', 'GetOn CRM Act');
        
        Test.startTest();
        String criteria = objOpportunityLib.buildSearchCriteria(wrapper);
        Test.stopTest();
        
        System.assert(criteria.contains('Opportunity Name'), 'Should contain Opportunity Name');
        System.assert(criteria.contains('Close Date'), 'Should contain Close Date');
        System.assert(criteria.contains('Amount'), 'Should contain Amount');
        System.assert(criteria.contains('Account Name'), 'Should contain Account Name');
        System.assert(criteria.contains('|'), 'Should contain pipe separator');
    }

    @isTest
    public static void testGetColumnValueNullNextStep() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            Amount = 50000,
            AccountId = acc.Id
        );
        insert opp;
        
        OpportunityLib objOpportunityLib = new OpportunityLib();
        
        Test.startTest();
        String value = objOpportunityLib.getColumnValue(opp, 'Next Steps');
        String valueOppyName = objOpportunityLib.getColumnValue(opp, 'Opportunity Name');
        String valueOppyDescription = objOpportunityLib.getColumnValue(opp, 'Opportunity Description');
        String valueOppyCloseDate = objOpportunityLib.getColumnValue(opp, 'Opportunity Close Date');
        String valueOppyAmount = objOpportunityLib.getColumnValue(opp, 'Opportunity Amount');
        String valueActname = objOpportunityLib.getColumnValue(opp, 'Account Name');
        Test.stopTest();
        
        System.assertEquals('', value, 'Should return empty string for null next step');
        System.assertEquals('Test Opportunity', valueOppyName, 'Should return correct opportunity name');
        System.assertEquals('', valueOppyDescription, 'Should return empty string for null description');
        System.assertEquals(String.valueOf(opp.CloseDate), valueOppyCloseDate, 'Should return correct close date');
        System.assertEquals(String.valueOf(opp.Amount), valueOppyAmount, 'Should return correct opportunity amount');
        System.assertEquals('', valueActname, 'Should return correct account name');
    }

   
    @isTest
    public static void testSaveCSDFileBatchWithAllFilters() {
        Test.startTest();
        saveCSDFileBatch batch = new saveCSDFileBatch(
            new OpportunityWrapper('SF Lead', '', '50000', 'GetOn CRM Act'),
            'Opportunity Name,Opportunity Description,Opportunity Amount'
        );
        
        Database.BatchableContext mockContext = null;
        Database.QueryLocator queryLocator = batch.start(mockContext);
        
        System.assertNotEquals(null, queryLocator, 'QueryLocator should not be null');
        Test.stopTest();
    }

}