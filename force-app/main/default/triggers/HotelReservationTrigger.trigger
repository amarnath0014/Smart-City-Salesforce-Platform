/**
 * @description Logic-less trigger for Hotel_Reservation__c delegating
 *              processing to HotelReservationTriggerHandler.
 */
trigger HotelReservationTrigger on Hotel_Reservation__c (before insert, before update) {
    HotelReservationTriggerHandler handler = new HotelReservationTriggerHandler();

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.beforeInsert(Trigger.new);
    } else if (Trigger.isBefore && Trigger.isUpdate) {
        handler.beforeUpdate(Trigger.new, Trigger.oldMap);
    }
}
