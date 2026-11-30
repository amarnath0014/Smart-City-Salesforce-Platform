/**
 * @description Enterprise service class handling room availability, stay duration,
 *              and booking collision detection for the Smart City Tourism Platform.
 */
public with sharing class RoomAvailabilityService {

    /**
     * @description Calculates stay duration in nights between check-in and check-out.
     * @param checkIn Arrival date
     * @param checkOut Departure date
     * @return Number of nights (minimum 0)
     */
    public static Integer calculateStayDuration(Date checkIn, Date checkOut) {
        if (checkIn == null || checkOut == null || checkOut <= checkIn) {
            return 0;
        }
        return checkIn.daysBetween(checkOut);
    }

    /**
     * @description Finds existing reservations that overlap with the requested date range for specified rooms.
     * @param roomIds Set of Room__c IDs to check
     * @param minCheckIn Earliest check-in date in the batch
     * @param maxCheckOut Latest check-out date in the batch
     * @param excludeReservationIds Reservation IDs to exclude (used during updates)
     * @return List of overlapping active Hotel_Reservation__c records
     */
    public static List<Hotel_Reservation__c> getOverlappingReservations(
        Set<Id> roomIds, 
        Date minCheckIn, 
        Date maxCheckOut, 
        Set<Id> excludeReservationIds
    ) {
        if (roomIds == null || roomIds.isEmpty() || minCheckIn == null || maxCheckOut == null) {
            return new List<Hotel_Reservation__c>();
        }

        Set<Id> exclusions = (excludeReservationIds != null) ? excludeReservationIds : new Set<Id>();

        return [
            SELECT Id, Name, Room__c, Check_In_Date__c, Check_Out_Date__c, Status__c, Room__r.Name
            FROM Hotel_Reservation__c
            WHERE Room__c IN :roomIds
              AND Status__c != 'Cancelled'
              AND Id NOT IN :exclusions
              AND Check_In_Date__c < :maxCheckOut
              AND Check_Out_Date__c > :minCheckIn
            WITH USER_MODE
        ];
    }

    /**
     * @description Checks if a specific date interval collides with another date interval.
     *              Formula: (StartA < EndB) AND (EndA > StartB)
     * @param startA Check-In A
     * @param endA Check-Out A
     * @param startB Check-In B
     * @param endB Check-Out B
     * @return Boolean true if intervals overlap
     */
    public static Boolean doDatesOverlap(Date startA, Date endA, Date startB, Date endB) {
        if (startA == null || endA == null || startB == null || endB == null) {
            return false;
        }
        return (startA < endB) && (endA > startB);
    }
}
