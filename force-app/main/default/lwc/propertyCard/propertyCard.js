import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class PropertyCard extends NavigationMixin(LightningElement) {
    @api property;
    showModal = false;

    get hasImage() {
        return this.property && this.property.Image_URL__c;
    }

    get isSold() {
        return this.property && this.property.Status__c === 'Sold';
    }

    get badgeClass() {
        const status = this.property ? this.property.Status__c : '';
        if (status === 'Available') {
            return 'slds-badge slds-theme_success';
        }
        if (status === 'Under Offer') {
            return 'slds-badge slds-theme_warning';
        }
        return 'slds-badge slds-theme_error';
    }

    openRecord(event) {
        event.preventDefault();
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.property.Id,
                objectApiName: 'Property__c',
                actionName: 'view'
            }
        });
    }

    handleBookVisit() {
        this.showModal = true;
        this.dispatchEvent(new CustomEvent('bookvisit', { detail: { propertyId: this.property.Id } }));
    }

    closeModal() {
        this.showModal = false;
    }

    handleSubmit(event) {
        event.preventDefault();
        const fields = event.detail.fields;
        fields.Property__c = this.property.Id;
        this.template.querySelector('lightning-record-edit-form').submit(fields);
    }

    handleSuccess() {
        this.showModal = false;
        this.dispatchEvent(new ShowToastEvent({
            title: 'Visit booked',
            message: 'The agent will confirm your visit.',
            variant: 'success'
        }));
    }

    handleError(event) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Could not book the visit',
            message: event.detail.message,
            variant: 'error'
        }));
    }
}
