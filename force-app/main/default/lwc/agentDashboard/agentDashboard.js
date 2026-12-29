import { LightningElement, wire } from 'lwc';
import getAgentDashboard from '@salesforce/apex/RemsController.getAgentDashboard';

const DEAL_COLUMNS = [
    { label: 'Deal', fieldName: 'Name' },
    { label: 'Property', fieldName: 'propertyName' },
    { label: 'Sale price', fieldName: 'Sale_Price__c', type: 'currency', typeAttributes: { currencyCode: 'INR' } },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Commission', fieldName: 'Commission__c', type: 'currency', typeAttributes: { currencyCode: 'INR' } }
];

const VISIT_COLUMNS = [
    { label: 'Visit', fieldName: 'Name' },
    { label: 'Property', fieldName: 'propertyName' },
    { label: 'Buyer', fieldName: 'buyerName' },
    {
        label: 'Date',
        fieldName: 'Visit_Date__c',
        type: 'date',
        typeAttributes: { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }
    },
    { label: 'Status', fieldName: 'Status__c' }
];

export default class AgentDashboard extends LightningElement {
    summary;
    error;
    dealColumns = DEAL_COLUMNS;
    visitColumns = VISIT_COLUMNS;

    @wire(getAgentDashboard)
    wiredSummary({ data, error }) {
        if (data) {
            this.summary = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : 'Could not load the dashboard';
        }
    }

    get title() {
        if (this.summary && this.summary.hasAgent) {
            return 'My dashboard: ' + this.summary.agentName + ' (' + this.summary.tier + ')';
        }
        return 'My dashboard';
    }

    get dealRows() {
        const deals = this.summary && this.summary.deals ? this.summary.deals : [];
        return deals.map((d) => ({
            ...d,
            propertyName: d.Property__r ? d.Property__r.Name : ''
        }));
    }

    get visitRows() {
        const visits = this.summary && this.summary.visits ? this.summary.visits : [];
        return visits.map((v) => ({
            ...v,
            propertyName: v.Property__r ? v.Property__r.Name : '',
            buyerName: v.Buyer__r ? v.Buyer__r.Name : ''
        }));
    }

    get hasDeals() {
        return this.dealRows.length > 0;
    }

    get hasVisits() {
        return this.visitRows.length > 0;
    }
}
