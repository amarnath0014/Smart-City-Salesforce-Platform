import { LightningElement, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import SMART_CITY_CHANNEL from '@salesforce/messageChannel/SmartCityMessageChannel__c';

export default class SmartCityFilter extends LightningElement {
    itemType = 'Attraction';
    searchTerm = '';
    selectedCategory = 'All';
    maxPrice = 2000;

    @wire(MessageContext)
    messageContext;

    get attractionVariant() {
        return this.itemType === 'Attraction' ? 'brand' : 'neutral';
    }

    get hotelVariant() {
        return this.itemType === 'Hotel' ? 'brand' : 'neutral';
    }

    get categoryLabel() {
        return this.itemType === 'Hotel' ? 'Hotel Star Rating' : 'Attraction Category';
    }

    get sliderMax() {
        return this.itemType === 'Hotel' ? 25000 : 2500;
    }

    get sliderStep() {
        return this.itemType === 'Hotel' ? 500 : 50;
    }

    get categoryOptions() {
        if (this.itemType === 'Hotel') {
            return [
                { label: 'All Star Ratings', value: 'All' },
                { label: '5 Star Luxury', value: '5 Star' },
                { label: '4 Star Premium', value: '4 Star' },
                { label: '3 Star Comfort', value: '3 Star' }
            ];
        }
        return [
            { label: 'All Categories', value: 'All' },
            { label: 'Historical & Heritage', value: 'Historical' },
            { label: 'Nature & Botanical', value: 'Nature' },
            { label: 'Adventure & Safari', value: 'Adventure' },
            { label: 'Cultural & Religious', value: 'Cultural' },
            { label: 'Entertainment & Theme Parks', value: 'Entertainment' }
        ];
    }

    handleSelectAttraction() {
        this.itemType = 'Attraction';
        this.selectedCategory = 'All';
        this.maxPrice = 2000;
        this.publishFilterChange();
    }

    handleSelectHotel() {
        this.itemType = 'Hotel';
        this.selectedCategory = 'All';
        this.maxPrice = 20000;
        this.publishFilterChange();
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        this.publishFilterChange();
    }

    handleCategoryChange(event) {
        this.selectedCategory = event.detail.value;
        this.publishFilterChange();
    }

    handlePriceChange(event) {
        this.maxPrice = event.detail.value;
        this.publishFilterChange();
    }

    handleReset() {
        this.searchTerm = '';
        this.selectedCategory = 'All';
        this.maxPrice = this.itemType === 'Hotel' ? 20000 : 2000;
        this.publishFilterChange();
    }

    handleApply() {
        this.publishFilterChange();
    }

    publishFilterChange() {
        const payload = {
            itemType: this.itemType,
            searchTerm: this.searchTerm,
            category: this.selectedCategory,
            maxPrice: this.maxPrice
        };
        publish(this.messageContext, SMART_CITY_CHANNEL, payload);
    }
}
