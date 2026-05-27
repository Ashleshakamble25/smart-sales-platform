public with sharing class SalesAnalyticsController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getSalesAnalytics() {

        Map<String, Object> analytics = new Map<String, Object>();

        // Total Opportunities
        Integer totalOpportunities =
            [SELECT COUNT() FROM Opportunity];

        // Won Opportunities
        Integer wonDeals =
            [SELECT COUNT()
             FROM Opportunity
             WHERE StageName = 'Closed Won'];

        // Pipeline Revenue
        AggregateResult pipeline =
            [SELECT SUM(Amount) total
             FROM Opportunity
             WHERE IsClosed = false];

        Decimal revenue =
            (Decimal) pipeline.get('total');

        // Hot Leads
        Integer hotLeads =
            [SELECT COUNT()
             FROM Lead
             WHERE Rating = 'Hot'];

             List<AggregateResult> productStats =
[
    SELECT Product_Name__c,
           COUNT(Id) total
    FROM Product_Interest__c
    GROUP BY Product_Name__c
];

        analytics.put('totalOpportunities', totalOpportunities);
        analytics.put('wonDeals', wonDeals);
        analytics.put('pipelineRevenue', revenue);
        analytics.put('hotLeads', hotLeads);
        analytics.put('productStats', productStats);

        return analytics;
    }
}