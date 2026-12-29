import { LightningElement, wire } from 'lwc';
import getProperties from '@salesforce/apex/RemsController.getProperties';

export default class PropertyListings extends LightningElement {
    filters = { area: '', propertyType: '', minPrice: null, maxPrice: null };
    properties = [];
    error;

    @wire(getProperties, {
        area: '$filters.area',
        propertyType: '$filters.propertyType',
        minPrice: '$filters.minPrice',
        maxPrice: '$filters.maxPrice'
    })
    wiredProperties({ data, error }) {
        if (data) {
            this.properties = data;
            this.error = undefined;
        } else if (error) {
            this.properties = [];
            this.error = error.body ? error.body.message : 'Could not load properties';
        }
    }

    get isEmpty() {
        return !this.error && this.properties.length === 0;
    }

    handleFilterChanged(event) {
        this.filters = { ...event.detail };
    }
}
