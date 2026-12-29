import { LightningElement } from 'lwc';

const AREAS = ['Baner', 'Hinjewadi', 'Kharadi', 'Wakad', 'Viman Nagar'];
const TYPES = ['Residential', 'Commercial'];

export default class PropertySearchFilter extends LightningElement {
    area = '';
    propertyType = '';
    minPrice = null;
    maxPrice = null;
    timer;

    areaOptions = [{ label: 'All areas', value: '' }, ...AREAS.map((a) => ({ label: a, value: a }))];
    typeOptions = [{ label: 'All types', value: '' }, ...TYPES.map((t) => ({ label: t, value: t }))];

    handleArea(event) {
        this.area = event.detail.value;
        this.fireFilterChanged();
    }

    handleType(event) {
        this.propertyType = event.detail.value;
        this.fireFilterChanged();
    }

    handleMin(event) {
        this.minPrice = event.detail.value ? Number(event.detail.value) : null;
        this.fireFilterChanged();
    }

    handleMax(event) {
        this.maxPrice = event.detail.value ? Number(event.detail.value) : null;
        this.fireFilterChanged();
    }

    handleClear() {
        this.area = '';
        this.propertyType = '';
        this.minPrice = null;
        this.maxPrice = null;
        this.fireFilterChanged();
    }

    // Child -> parent: tells propertyListings the filters changed
    fireFilterChanged() {
        clearTimeout(this.timer);
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.timer = setTimeout(() => {
            this.dispatchEvent(new CustomEvent('filterchanged', {
                detail: {
                    area: this.area,
                    propertyType: this.propertyType,
                    minPrice: this.minPrice,
                    maxPrice: this.maxPrice
                }
            }));
        }, 300);
    }
}
