import { LightningElement, track, wire } from 'lwc';
import getSampleGuests from '@salesforce/apex/SmartCityGuest360Controller.getSampleGuests';
import getGuestProfile from '@salesforce/apex/SmartCityGuest360Controller.getGuestProfile';
import getPersonalizedRecommendations from '@salesforce/apex/SmartCityGuest360Controller.getPersonalizedRecommendations';

export default class SmartCityGuestProfileCard extends LightningElement {
    @track selectedContactId;
    @track guestOptions = [];
    @track guestProfile;
    @track recommendations = [];
    @track isLoading = true;

    @wire(getSampleGuests)
    wiredGuests({ error, data }) {
        if (data && data.length > 0) {
            this.guestOptions = data.map(g => ({
                label: `${g.Name} (${g.City_of_Origin__c || 'Global'})`,
                value: g.Id
            }));
            if (!this.selectedContactId) {
                this.selectedContactId = data[0].Id;
            }
        } else if (error) {
            console.error('Error fetching sample guests:', error);
            this.isLoading = false;
        }
    }

    @wire(getGuestProfile, { contactId: '$selectedContactId' })
    wiredProfile({ error, data }) {
        if (data) {
            this.guestProfile = data;
            this.isLoading = false;
        } else if (error) {
            console.error('Error fetching profile:', error);
            this.isLoading = false;
        }
    }

    @wire(getPersonalizedRecommendations, { contactId: '$selectedContactId' })
    wiredRecs({ error, data }) {
        if (data) {
            this.recommendations = data;
        } else if (error) {
            console.error('Error fetching recs:', error);
        }
    }

    handleGuestChange(event) {
        this.selectedContactId = event.detail.value;
        this.isLoading = true;
    }

    get initials() {
        if (!this.guestProfile || !this.guestProfile.name) return 'SC';
        const parts = this.guestProfile.name.split(' ');
        if (parts.length >= 2) {
            return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
        }
        return parts[0][0].toUpperCase();
    }

    get loyaltyClass() {
        if (!this.guestProfile) return 'loyalty-badge silver';
        const tier = this.guestProfile.loyaltyTier || '';
        if (tier.includes('Platinum')) return 'loyalty-badge platinum';
        if (tier.includes('Gold')) return 'loyalty-badge gold';
        return 'loyalty-badge silver';
    }

    get formattedSpend() {
        if (!this.guestProfile || !this.guestProfile.totalSpend) return '0.00';
        return this.guestProfile.totalSpend.toLocaleString('en-IN', { minimumFractionDigits: 2 });
    }

    get hasRecentBookings() {
        return this.guestProfile && this.guestProfile.recentBookings && this.guestProfile.recentBookings.length > 0;
    }
}
