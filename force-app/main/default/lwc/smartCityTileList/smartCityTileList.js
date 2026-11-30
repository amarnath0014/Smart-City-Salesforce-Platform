import { LightningElement, wire, track } from 'lwc';
import { subscribe, publish, MessageContext } from 'lightning/messageService';
import SMART_CITY_CHANNEL from '@salesforce/messageChannel/SmartCityMessageChannel__c';
import getExplorerItems from '@salesforce/apex/SmartCityExplorerController.getExplorerItems';

export default class SmartCityTileList extends LightningElement {
    @track items = [];
    itemType = 'Attraction';
    searchTerm = '';
    category = 'All';
    maxPrice = 2000;
    selectedRecordId = null;
    isLoading = false;

    subscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
    }

    subscribeToMessageChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                SMART_CITY_CHANNEL,
                (message) => this.handleFilterMessage(message)
            );
        }
    }

    handleFilterMessage(message) {
        if (message.itemType) {
            this.itemType = message.itemType;
        }
        if (message.searchTerm !== undefined) {
            this.searchTerm = message.searchTerm;
        }
        if (message.category !== undefined) {
            this.category = message.category;
        }
        if (message.maxPrice !== undefined) {
            this.maxPrice = message.maxPrice;
        }
    }

    @wire(getExplorerItems, { 
        itemType: '$itemType', 
        searchKey: '$searchTerm', 
        category: '$category', 
        maxPrice: '$maxPrice' 
    })
    wiredItems({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.items = data.map(item => ({
                ...item,
                isSelected: item.id === this.selectedRecordId
            }));
            // Auto-select first item if none selected or type changed
            if (this.items.length > 0 && !this.selectedRecordId) {
                this.selectItem(this.items[0]);
            }
        } else if (error) {
            this.items = [];
            console.error('Error fetching explorer items:', error);
        }
    }

    get hasItems() {
        return this.items && this.items.length > 0;
    }

    get cardTitle() {
        return this.itemType === 'Hotel' ? 'Featured Hotels & Luxury Stays' : 'Premier Attractions & Landmarks';
    }

    get cardIcon() {
        return this.itemType === 'Hotel' ? 'standard:household' : 'standard:channel_programs';
    }

    get statusMessage() {
        const count = this.items ? this.items.length : 0;
        return `Found ${count} ${this.itemType}(s) matching your criteria`;
    }

    handleTileSelected(event) {
        const selectedItem = event.detail;
        this.selectItem(selectedItem);
    }

    selectItem(item) {
        this.selectedRecordId = item.id;
        this.items = this.items.map(i => ({
            ...i,
            isSelected: i.id === item.id
        }));

        // Publish selection to LMS for detail summary & map
        const payload = {
            recordId: item.id,
            recordData: JSON.stringify(item),
            itemType: this.itemType
        };
        publish(this.messageContext, SMART_CITY_CHANNEL, payload);
    }
}
