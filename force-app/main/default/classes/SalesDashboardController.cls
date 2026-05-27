public with sharing class SalesDashboardController {

    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData() {

        DashboardData data = new DashboardData();

        // Hot Leads Count
        data.hotLeads = [
            SELECT COUNT()
            FROM Lead
            WHERE Priority__c = 'Hot'
        ];

        // Open Opportunities
        data.openOpportunities = [
            SELECT COUNT()
            FROM Opportunity
            WHERE StageName != 'Closed Won'
            AND StageName != 'Closed Lost'
        ];

        // Pipeline Revenue
        AggregateResult[] revenueResult = [
            SELECT SUM(Amount) total
            FROM Opportunity
            WHERE StageName != 'Closed Won'
            AND StageName != 'Closed Lost'
        ];

        if(revenueResult[0].get('total') != null) {
            data.pipelineRevenue =
                (Decimal) revenueResult[0].get('total');
        } else {
            data.pipelineRevenue = 0;
        }

        // Risky Deals
        data.riskyDeals = [
            SELECT COUNT()
            FROM Opportunity
            WHERE Deal_Health__c = 'Red'
        ];

        // Recent Hot Leads
        data.recentHotLeads = [
            SELECT Id, Name, Company, Status
            FROM Lead
            WHERE Priority__c = 'Hot'
            ORDER BY CreatedDate DESC
            LIMIT 5
        ];

        // Risky Opportunities
        data.riskyOpportunities = [
            SELECT Id, Name, Amount, StageName, Owner.Name
            FROM Opportunity
            WHERE Deal_Health__c = 'Red'
            ORDER BY LastModifiedDate DESC
            LIMIT 5
        ];

        data.kanbanOpportunities = [
    SELECT Id,
           Name,
           Amount,
           StageName,
           Owner.Name
    FROM Opportunity
    WHERE StageName != 'Closed Won'
    AND StageName != 'Closed Lost'
    ORDER BY CreatedDate DESC
];

data.riskAnalysis = new List<RiskOpportunityWrapper>();

List<Opportunity> opportunities = [
    SELECT Id,
           Name,
           Amount,
           StageName,
           LastModifiedDate
    FROM Opportunity
    WHERE StageName != 'Closed Won'
    AND StageName != 'Closed Lost'
];

for(Opportunity opp : opportunities) {

    RiskOpportunityWrapper wrapper =
        new RiskOpportunityWrapper();

    wrapper.opportunityName = opp.Name;
    wrapper.amount = opp.Amount;
    wrapper.stage = opp.StageName;

    Integer daysInactive =
        opp.LastModifiedDate.date().daysBetween(Date.today());

    // High Risk
    if(daysInactive > 14 && opp.Amount > 50000) {

        wrapper.riskLevel = 'High Risk';

    }
    // Medium Risk
    else if(daysInactive > 7) {

        wrapper.riskLevel = 'Medium Risk';

    }
    // Low Risk
    else {

        wrapper.riskLevel = 'Low Risk';
    }

    data.riskAnalysis.add(wrapper);
}

        return data;
    }

    public class DashboardData {

        @AuraEnabled public Integer hotLeads;
        @AuraEnabled public Integer openOpportunities;
        @AuraEnabled public Decimal pipelineRevenue;
        @AuraEnabled public Integer riskyDeals;

        @AuraEnabled public List<Lead> recentHotLeads;
        @AuraEnabled public List<Opportunity> riskyOpportunities;
        @AuraEnabled public List<Opportunity> kanbanOpportunities;
        @AuraEnabled public List<RiskOpportunityWrapper> riskAnalysis;
    }

    public class RiskOpportunityWrapper {

    @AuraEnabled public String opportunityName;
    @AuraEnabled public Decimal amount;
    @AuraEnabled public String stage;
    @AuraEnabled public String riskLevel;
}
}