import { LightningElement, api } from 'lwc';

export default class SmartCityTile extends LightningElement {
    @api item;
    @api isSelected = false;

    get tileClass() {
        return this.isSelected 
            ? 'tile-card tile-card_selected slds-box slds-box_x-small'
            : 'tile-card slds-box slds-box_x-small';
    }

    handleTileClick() {
        const selectEvent = new CustomEvent('selected', {
            detail: this.item
        });
        this.dispatchEvent(selectEvent);
    }
}
