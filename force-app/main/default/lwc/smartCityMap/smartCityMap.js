import { LightningElement, wire, track } from 'lwc';
import { subscribe, MessageContext } from 'lightning/messageService';
import SMART_CITY_CHANNEL from '@salesforce/messageChannel/SmartCityMessageChannel__c';

// Exact Landmark & Property Geo Coordinate Directory
const PLACE_COORDINATES = [
    { key: 'charminar', Latitude: 17.3616, Longitude: 78.4747, City: 'Hyderabad', Country: 'India' },
    { key: 'golconda', Latitude: 17.3833, Longitude: 78.4011, City: 'Hyderabad', Country: 'India' },
    { key: 'ramoji', Latitude: 17.2543, Longitude: 78.6808, City: 'Hyderabad', Country: 'India' },
    { key: 'falaknuma', Latitude: 17.3313, Longitude: 78.4673, City: 'Hyderabad', Country: 'India' },
    { key: 'kohenur', Latitude: 17.4348, Longitude: 78.3822, City: 'Hyderabad', Country: 'India' },
    { key: 'trident', Latitude: 17.4485, Longitude: 78.3812, City: 'Hyderabad', Country: 'India' },
    { key: 'amber', Latitude: 26.9855, Longitude: 75.8513, City: 'Jaipur', Country: 'India' },
    { key: 'hawa mahal', Latitude: 26.9239, Longitude: 75.8267, City: 'Jaipur', Country: 'India' },
    { key: 'city palace', Latitude: 26.9258, Longitude: 75.8237, City: 'Jaipur', Country: 'India' },
    { key: 'rambagh', Latitude: 26.8982, Longitude: 75.8082, City: 'Jaipur', Country: 'India' },
    { key: 'dudhsagar', Latitude: 15.3144, Longitude: 74.3143, City: 'Goa', Country: 'India' },
    { key: 'bom jesus', Latitude: 15.5009, Longitude: 73.9116, City: 'Goa', Country: 'India' },
    { key: 'baga', Latitude: 15.5553, Longitude: 73.7517, City: 'Goa', Country: 'India' },
    { key: 'w goa', Latitude: 15.5968, Longitude: 73.7336, City: 'Goa', Country: 'India' },
    { key: 'lalbagh', Latitude: 12.9507, Longitude: 77.5848, City: 'Bengaluru', Country: 'India' },
    { key: 'bangalore palace', Latitude: 12.9988, Longitude: 77.5921, City: 'Bengaluru', Country: 'India' },
    { key: 'cubbon', Latitude: 12.9764, Longitude: 77.5929, City: 'Bengaluru', Country: 'India' },
    { key: 'leela', Latitude: 12.9606, Longitude: 77.6484, City: 'Bengaluru', Country: 'India' }
];

// City Center Fallback Coordinates
const CITY_COORDINATES = {
    'hyderabad': { Latitude: 17.3850, Longitude: 78.4867, City: 'Hyderabad', Country: 'India' },
    'jaipur': { Latitude: 26.9124, Longitude: 75.7873, City: 'Jaipur', Country: 'India' },
    'goa': { Latitude: 15.2993, Longitude: 74.1240, City: 'Goa', Country: 'India' },
    'bengaluru': { Latitude: 12.9716, Longitude: 77.5946, City: 'Bengaluru', Country: 'India' },
    'default': { Latitude: 20.5937, Longitude: 78.9629, City: 'India', Country: 'India' }
};

export default class SmartCityMap extends LightningElement {
    @track mapMarkers = [];
    zoomLevel = 5;
    mapTitle = 'Smart City Geographic Locator';
    subscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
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
        const searchStr = ((item.name || '') + ' ' + (item.subtitle || '') + ' ' + (item.location || '')).toLowerCase();
        
        // 1. Match specific landmark or hotel first
        let coords = null;
        for (const place of PLACE_COORDINATES) {
            if (searchStr.includes(place.key)) {
                coords = { Latitude: place.Latitude, Longitude: place.Longitude, City: place.City, Country: place.Country };
                break;
            }
        }

        // 2. Fallback to city center
        if (!coords) {
            let cityKey = 'default';
            if (searchStr.includes('hyderabad')) cityKey = 'hyderabad';
            else if (searchStr.includes('jaipur')) cityKey = 'jaipur';
            else if (searchStr.includes('goa')) cityKey = 'goa';
            else if (searchStr.includes('bengaluru') || searchStr.includes('bangalore')) cityKey = 'bengaluru';
            coords = CITY_COORDINATES[cityKey];
        }

        this.mapTitle = `Location Pin: ${item.name}`;
        this.mapMarkers = [{
            location: coords,
            title: item.name,
            description: `${item.subtitle} | Rate: ₹${item.price}`,
            icon: item.iconName || 'standard:location'
        }];
        this.zoomLevel = 15;
    }

    get hasMarkers() {
        return this.mapMarkers && this.mapMarkers.length > 0;
    }
}
