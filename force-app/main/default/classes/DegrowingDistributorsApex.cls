public with sharing class DegrowingDistributorsApex {
    
    public class DistributorSalesData {
        @AuraEnabled
        public String distributor { get; set; }
        @AuraEnabled
        public Decimal block1Sales { get; set; }
        @AuraEnabled
        public Decimal block2Sales { get; set; }
        @AuraEnabled
        public Decimal difference { get; set; }
        
        public DistributorSalesData(String distributor, Decimal block1Sales, Decimal block2Sales, Decimal difference) {
            this.distributor = distributor;
            this.block1Sales = block1Sales;
            this.block2Sales = block2Sales;
            this.difference = difference;
        }
    }
    
    @AuraEnabled
    public static List<DistributorSalesData> getSalesData(Date startDate1, Date endDate1, Date startDate2, Date endDate2) {
        List<DistributorSalesData> combinedResults = new List<DistributorSalesData>();

        try {
            // Aggregate Query for Block 1 Sales
            List<AggregateResult> block1Sales = [
                SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                FROM Invoice__c
                WHERE Invoice_Date__c >= :startDate1 AND Invoice_Date__c <= :endDate1
                GROUP BY Store__r.Name
            ];
            
            // Aggregate Query for Block 2 Sales
            List<AggregateResult> block2Sales = [
                SELECT Store__r.Name distributor, SUM(Grand_Total__c) totalSales
                FROM Invoice__c
                WHERE Invoice_Date__c >= :startDate2 AND Invoice_Date__c <= :endDate2
                GROUP BY Store__r.Name
            ];
            
            // Map to store block 1 sales by distributor
            Map<String, Decimal> distributorToBlock1Sales = new Map<String, Decimal>();
            for (AggregateResult ar : block1Sales) {
                distributorToBlock1Sales.put((String) ar.get('distributor'), (Decimal) ar.get('totalSales'));
            }
            
            // Combine results
            for (AggregateResult ar : block2Sales) {
                String distributor = (String) ar.get('distributor');
                Decimal block2Sale = (Decimal) ar.get('totalSales');
                Decimal block1Sale = distributorToBlock1Sales.containsKey(distributor) ? distributorToBlock1Sales.get(distributor) : 0;
                Decimal difference =  block1Sale - block2Sale;
                
                // Create a new DistributorSalesData for combined data
                combinedResults.add(new DistributorSalesData(distributor, block1Sale, block2Sale, difference));
            }
        } catch (Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
            throw e;
        }
        
        return combinedResults;
    }
}