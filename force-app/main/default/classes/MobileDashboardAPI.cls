@RestResource(urlMapping='/dashboard/*')
global with sharing class MobileDashboardAPI {

    @HttpGet
    global static DashboardResponse getDashboardData() {

        Integer hotLeads =
        [
            SELECT COUNT()
            FROM Lead
            WHERE Rating = 'Hot'
        ];

        Integer openOpportunities =
[
    SELECT COUNT()
    FROM Opportunity
    WHERE IsClosed = false
];

AggregateResult revenueResult =
[
    SELECT SUM(Amount) totalRevenue
    FROM Opportunity
    WHERE IsClosed = false
];

Decimal pipelineRevenue =
    (Decimal) revenueResult.get('totalRevenue');

Integer riskyDeals =
[
    SELECT COUNT()
    FROM Opportunity
    WHERE StageName = 'Negotiation/Review'
];

        return new DashboardResponse(
            hotLeads,
            openOpportunities,
            pipelineRevenue,
            riskyDeals
        );
    }

    global class DashboardResponse {

        public Integer hotLeads;
        public Integer openOpportunities;
        public Decimal pipelineRevenue;
        public Integer riskyDeals;

        public DashboardResponse(
            Integer hotLeads,
            Integer openOpportunities,
            Decimal pipelineRevenue,
            Integer riskyDeals
        ) {
            this.hotLeads = hotLeads;
            this.openOpportunities = openOpportunities;
            this.pipelineRevenue = pipelineRevenue;
            this.riskyDeals = riskyDeals;
        }
    }
}