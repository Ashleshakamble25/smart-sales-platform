import { LightningElement, wire } from 'lwc';
import getDashboardData from '@salesforce/apex/SalesDashboardController.getDashboardData';
import getSalesAnalytics from '@salesforce/apex/SalesAnalyticsController.getSalesAnalytics';
import { NavigationMixin } from 'lightning/navigation' ;

export default class SalesDashboard extends NavigationMixin(LightningElement) {

    dashboardData;
    analyticsData;

    @wire(getDashboardData)
    wiredDashboard({ error, data }) {
        if (data) {
            this.dashboardData = data;
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getSalesAnalytics)
wiredAnalytics({ error, data }) {

    if(data) {
        this.analyticsData = data;
    }
    else if(error) {
        console.error(error);
    }
}

    get hotLeads() {
        return this.dashboardData?.hotLeads || 0;
    }

    get openOpportunities() {
        return this.dashboardData?.openOpportunities || 0;
    }

    get pipelineRevenue() {
        return this.dashboardData?.pipelineRevenue || 0;
    }

    get riskyDeals() {
        return this.dashboardData?.riskyDeals || 0;
    }

    get recentHotLeads() {
    return this.dashboardData?.recentHotLeads || [];
}

get riskyOpportunities() {
    return this.dashboardData?.riskyOpportunities || [];
}

get kanbanOpportunities() {
    return this.dashboardData?.kanbanOpportunities || [];
}

get newInquiryOpps() {
    return this.kanbanOpportunities.filter(
        opp => opp.StageName === 'New Inquiry'
    );
}

get discoveryOpps() {
    return this.kanbanOpportunities.filter(
        opp => opp.StageName === 'Discovery Call'
    );
}

get proposalOpps() {
    return this.kanbanOpportunities.filter(
        opp => opp.StageName === 'Proposal Sent'
    );
}

get negotiationOpps() {
    return this.kanbanOpportunities.filter(
        opp => opp.StageName === 'Negotiation'
    );
}

get riskAnalysis() {
    return this.dashboardData?.riskAnalysis || [];
}

get totalOpportunities() {
    return this.analyticsData?.totalOpportunities || 0;
}

get wonDeals() {
    return this.analyticsData?.wonDeals || 0;
}

navigateToLead(event) {

    const leadId = event.target.dataset.id;

    this[NavigationMixin.Navigate]({

        type: 'standard__recordPage',

        attributes: {

            recordId: leadId,

            objectApiName: 'Lead',

            actionName: 'view'

        }

    });

}

navigateToOpportunity(event) {

    const oppId = event.target.dataset.id;

    this[NavigationMixin.Navigate]({

        type: 'standard__recordPage',

        attributes: {

            recordId: oppId,

            objectApiName: 'Opportunity',

            actionName: 'view'

        }

    });

}


}