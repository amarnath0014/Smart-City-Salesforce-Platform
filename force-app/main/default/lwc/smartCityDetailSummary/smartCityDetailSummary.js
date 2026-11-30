import { LightningElement, wire, track } from 'lwc';
import { subscribe, MessageContext } from 'lightning/messageService';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import SMART_CITY_CHANNEL from '@salesforce/messageChannel/SmartCityMessageChannel__c';
import quickBookAttraction from '@salesforce/apex/SmartCityExplorerController.quickBookAttraction';

export default class SmartCityDetailSummary extends NavigationMixin(LightningElement) {
    @track item = null;
    isModalOpen = false;
    visitDate = '';
    visitorCount = 2;
    subscription = null;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
        const tomorrow = new Date();
        tomorrow.setDate(tomorrow.getDate() + 1);
        this.visitDate = tomorrow.toISOString().slice(0, 10);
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
                this.item = JSON.parse(message.recordData);
            } catch (e) {
                console.error('Failed to parse recordData payload', e);
            }
        }
    }

    get hasSelection() {
        return this.item !== null;
    }

    get todayDate() {
        return new Date().toISOString().slice(0, 10);
    }

    get calculatedTotal() {
        if (!this.item || !this.item.price) return 0;
        return (this.item.price * (this.visitorCount || 1)).toLocaleString('en-IN');
    }

    handleNavigateToRecord() {
        if (!this.item || !this.item.id) return;
        const objectApiName = this.item.itemType === 'Hotel' ? 'Hotel__c' : 'Tourism_Attraction__c';
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.item.id,
                objectApiName: objectApiName,
                actionName: 'view'
            }
        });
    }

    handleOpenBookingModal() {
        this.isModalOpen = true;
    }

    handleCloseBookingModal() {
        this.isModalOpen = false;
    }

    handleDateChange(event) {
        this.visitDate = event.target.value;
    }

    handleVisitorChange(event) {
        this.visitorCount = parseInt(event.target.value, 10) || 1;
    }

    async handleConfirmBooking() {
        if (!this.visitDate || this.visitorCount < 1) {
            this.showToast('Validation Error', 'Please choose a valid visit date and visitor count.', 'error');
            return;
        }

        try {
            const res = await quickBookAttraction({
                touristId: null, // Controller auto-resolves or uses active tourist
                attractionId: this.item.id,
                visitDate: this.visitDate,
                visitors: this.visitorCount
            });

            if (res.isSuccess) {
                this.showToast('Booking Confirmed!', res.message, 'success');
                this.isModalOpen = false;
            } else {
                this.showToast('Booking Issue', res.message, 'error');
            }
        } catch (err) {
            this.showToast('Unexpected Error', err.body ? err.body.message : err.message, 'error');
        }
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }
}
