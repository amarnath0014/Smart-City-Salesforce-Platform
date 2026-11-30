/**
 * @description Trigger Handler for Hotel_Reservation__c implementing bulkified
 *              validation to prevent double-booking of hotel rooms.
 */
public with sharing class HotelReservationTriggerHandler {

    /**
     * @description Handles before insert logic
     * @param newReservations Trigger.new list
     */
    public void beforeInsert(List<Hotel_Reservation__c> newReservations) {
        validateNoDoubleBooking(newReservations, null);
    }

    /**
     * @description Handles before update logic
     * @param newReservations Trigger.new list
     * @param oldMap Trigger.oldMap
     */
    public void beforeUpdate(List<Hotel_Reservation__c> newReservations, Map<Id, Hotel_Reservation__c> oldMap) {
        List<Hotel_Reservation__c> reservationsToCheck = new List<Hotel_Reservation__c>();

        for (Hotel_Reservation__c res : newReservations) {
            Hotel_Reservation__c oldRes = oldMap.get(res.Id);
            // Only validate if Room, Check-In, Check-Out, or Status changed
            if (res.Room__c != oldRes.Room__c ||
                res.Check_In_Date__c != oldRes.Check_In_Date__c ||
                res.Check_Out_Date__c != oldRes.Check_Out_Date__c ||
                res.Status__c != oldRes.Status__c) {
                reservationsToCheck.add(res);
            }
        }

        if (!reservationsToCheck.isEmpty()) {
            validateNoDoubleBooking(reservationsToCheck, oldMap.keySet());
        }
    }

    /**
     * @description Core bulkified validation algorithm preventing double-booking.
     * @param reservations List of reservations to validate
     * @param excludeIds Set of reservation IDs to exclude from collision query
     */
    private void validateNoDoubleBooking(List<Hotel_Reservation__c> reservations, Set<Id> excludeIds) {
        Set<Id> roomIds = new Set<Id>();
        Date minCheckIn = null;
        Date maxCheckOut = null;
        List<Hotel_Reservation__c> validList = new List<Hotel_Reservation__c>();

        // Step 1: Collect non-cancelled reservations with valid room and dates
        for (Hotel_Reservation__c res : reservations) {
            if (res.Room__c != null && 
                res.Check_In_Date__c != null && 
                res.Check_Out_Date__c != null && 
                res.Status__c != 'Cancelled') {
                
                validList.add(res);
                roomIds.add(res.Room__c);

                if (minCheckIn == null || res.Check_In_Date__c < minCheckIn) {
                    minCheckIn = res.Check_In_Date__c;
                }
                if (maxCheckOut == null || res.Check_Out_Date__c > maxCheckOut) {
                    maxCheckOut = res.Check_Out_Date__c;
                }
            }
        }

        if (validList.isEmpty() || roomIds.isEmpty()) {
            return;
        }

        // Step 2: In-batch collision detection (prevents double-booking within the same trigger execution)
        for (Integer i = 0; i < validList.size(); i++) {
            Hotel_Reservation__c resA = validList[i];
            for (Integer j = i + 1; j < validList.size(); j++) {
                Hotel_Reservation__c resB = validList[j];
                if (resA.Room__c == resB.Room__c &&
                    RoomAvailabilityService.doDatesOverlap(
                        resA.Check_In_Date__c, resA.Check_Out_Date__c,
                        resB.Check_In_Date__c, resB.Check_Out_Date__c
                    )) {
                    resB.addError('Conflict with another reservation in the same request for room dates: ' + 
                                  resA.Check_In_Date__c.format() + ' to ' + resA.Check_Out_Date__c.format());
                }
            }
        }

        // Step 3: Database collision detection against existing records
        List<Hotel_Reservation__c> existingReservations = RoomAvailabilityService.getOverlappingReservations(
            roomIds, minCheckIn, maxCheckOut, excludeIds
        );

        if (existingReservations.isEmpty()) {
            return;
        }

        // Group existing reservations by Room ID for O(1) lookup
        Map<Id, List<Hotel_Reservation__c>> roomToExistingMap = new Map<Id, List<Hotel_Reservation__c>>();
        for (Hotel_Reservation__c existing : existingReservations) {
            if (!roomToExistingMap.containsKey(existing.Room__c)) {
                roomToExistingMap.put(existing.Room__c, new List<Hotel_Reservation__c>());
            }
            roomToExistingMap.get(existing.Room__c).add(existing);
        }

        // Step 4: Validate each incoming reservation against existing database records
        for (Hotel_Reservation__c res : validList) {
            if (roomToExistingMap.containsKey(res.Room__c)) {
                for (Hotel_Reservation__c existing : roomToExistingMap.get(res.Room__c)) {
                    if (RoomAvailabilityService.doDatesOverlap(
                        res.Check_In_Date__c, res.Check_Out_Date__c,
                        existing.Check_In_Date__c, existing.Check_Out_Date__c
                    )) {
                        res.addError('This room is already reserved from ' + 
                                     existing.Check_In_Date__c.format() + ' to ' + 
                                     existing.Check_Out_Date__c.format() + 
                                     ' (Reservation: ' + existing.Name + '). Please choose different dates or select another room.');
                        break;
                    }
                }
            }
        }
    }
}
