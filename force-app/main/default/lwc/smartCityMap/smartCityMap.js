import { LightningElement, wire, track } from 'lwc';
import { subscribe, MessageContext } from 'lightning/messageService';
import SMART_CITY_CHANNEL from '@salesforce/messageChannel/SmartCityMessageChannel__c';

// City Geo Coordinate Directory
const CITY_COORDINATES = {
    'hyderabad': { Latitude: 17.3850, Longitude: 78.4867, City: 'Hyderabad', Country: 'India' },
    'jaipur': { Latitude: 26.9124, Longitude: 75.7873, City: 'Jaipur', Country: 'India' },
    'goa': { Latitude: 15.2993, Longitude: 74.1240, City: 'Goa', Country: 'India' },
    'bengaluru': { Latitude: 12.9716, Longitude: 77.5946, City: 'Bengaluru', Country: 'India' },
    'default': { Latitude: 20.5937, Longitude: 78.9629, City: 'India', Country: 'India' }
};

export default class SmartCityMap extends LightningElement {
    @track mapMarkers = [];
    zoomLevel = 6;
    mapTitle = 'Smart City Geographic Locator';
    subscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
        // Initial overview pins across 4 smart cities
        this.loadDefaultCityMarkers();
    }

    subscribeToMessageChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                SMART_CITY_CHANNEL,
                (message) => this.handleMessage(message)
            );
        }
    }

    handleMessage(message) {
        if (message.recordData) {
            try {
                const item = JSON.parse(message.recordData);
                this.focusItemLocation(item);
            } catch (e) {
                console.error('Error parsing map recordData', e);
            }
        }
    }

    loadDefaultCityMarkers() {
        this.mapMarkers = [
            {
                location: CITY_COORDINATES.hyderabad,
                title: 'Hyderabad Hub',
                description: 'City of Pearls & Cyberabad Tech Corridor',
                icon: 'standard:location'
            },
            {
                location: CITY_COORDINATES.jaipur,
                title: 'Jaipur Pink City',
                description: 'UNESCO World Heritage Rajput Palaces',
                icon: 'standard:location'
            },
            {
                location: CITY_COORDINATES.goa,
                title: 'Goa Coastal Retreat',
                description: 'Heritage Churches & Beach Hospitality',
                icon: 'standard:location'
            },
            {
                location: CITY_COORDINATES.bengaluru,
                title: 'Bengaluru Silicon Valley',
                description: 'Botanical Gardens & Tech Transit',
                icon: 'standard:location'
            }
        ];
        this.zoomLevel = 5;
    }

    focusItemLocation(item) {
        let cityKey = 'default';
        const searchStr = ((item.subtitle || '') + ' ' + (item.location || '') + ' ' + (item.name || '')).toLowerCase();
        
        if (searchStr.includes('hyderabad')) cityKey = 'hyderabad';
        else if (searchStr.includes('jaipur')) cityKey = 'jaipur';
        else if (searchStr.includes('goa')) cityKey = 'goa';
        else if (searchStr.includes('bengaluru') || searchStr.includes('bangalore')) cityKey = 'bengaluru';

        const coords = CITY_COORDINATES[cityKey];

        this.mapTitle = `Location Pin: ${item.name}`;
        this.mapMarkers = [{
            location: coords,
            title: item.name,
            description: `${item.subtitle} | Rate: ₹${item.price}`,
            icon: item.iconName || 'standard:location'
        }];
        this.zoomLevel = 13;
    }

    get hasMarkers() {
        return this.mapMarkers && this.mapMarkers.length > 0;
    }
}
