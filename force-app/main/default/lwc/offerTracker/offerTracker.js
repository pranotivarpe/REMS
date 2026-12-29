import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import getOffers from '@salesforce/apex/RemsController.getOffers';
import updateOfferStatus from '@salesforce/apex/RemsController.updateOfferStatus';

const COLUMNS = [
    { label: 'Offer', fieldName: 'Name' },
    { label: 'Buyer', fieldName: 'buyerName' },
    { label: 'Amount', fieldName: 'Offer_Amount__c', type: 'currency', typeAttributes: { currencyCode: 'INR' } },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Expires', fieldName: 'Expiry_Date__c', type: 'date-local' },
    {
        type: 'button',
        initialWidth: 100,
        typeAttributes: { label: 'Accept', name: 'Accepted', variant: 'brand', disabled: { fieldName: 'isLocked' } }
    },
    {
        type: 'button',
        initialWidth: 100,
        typeAttributes: { label: 'Reject', name: 'Rejected', variant: 'destructive-text', disabled: { fieldName: 'isLocked' } }
    }
];

export default class OfferTracker extends LightningElement {
    @api recordId;
    columns = COLUMNS;
    rows = [];
    wiredResult;

    @wire(getOffers, { propertyId: '$recordId' })
    wiredOffers(result) {
        this.wiredResult = result;
        if (result.data) {
            this.rows = result.data.map((o) => ({
                ...o,
                buyerName: o.Buyer__r ? o.Buyer__r.Name : '',
                isLocked: o.Status__c !== 'Submitted' && o.Status__c !== 'Countered'
            }));
        } else if (result.error) {
            this.toast('Could not load offers', result.error.body ? result.error.body.message : '', 'error');
        }
    }

    get hasOffers() {
        return this.rows.length > 0;
    }

    async handleRowAction(event) {
        const status = event.detail.action.name;
        const offerId = event.detail.row.Id;
        try {
            await updateOfferStatus({ offerId, status });
            this.toast('Offer ' + status.toLowerCase(), event.detail.row.Name + ' is now ' + status, 'success');
            await refreshApex(this.wiredResult);
            notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        } catch (e) {
            this.toast('Could not update the offer', e.body ? e.body.message : '', 'error');
        }
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
