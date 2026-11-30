/**
 * @description Comprehensive unit tests for RoomAvailabilityService.
 */
@isTest
private class RoomAvailabilityServiceTest {

    @testSetup
    static void setupTestData() {
        Hotel__c hotel = new Hotel__c(
            Name = 'Grand Palace Hyderabad',
            Location__c = 'Banjara Hills',
            Star_Rating__c = '5 Star',
            Is_Active__c = true
        );
        insert hotel;

        Room__c room = new Room__c(
            Name = 'Deluxe Suite 501',
            Hotel__c = hotel.Id,
            Room_Type__c = 'Suite',
            Price_Per_Night__c = 8000,
            Max_Guests__c = 3,
            Is_Available__c = true
        );
        insert room;

        Hotel_Reservation__c res = new Hotel_Reservation__c(
            Hotel__c = hotel.Id,
            Room__c = room.Id,
            Check_In_Date__c = Date.today().addDays(10),
            Check_Out_Date__c = Date.today().addDays(15),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        insert res;
    }

    @isTest
    static void testCalculateStayDuration() {
        Date checkIn = Date.today();
        Date checkOut = Date.today().addDays(4);

        Test.startTest();
        Integer duration = RoomAvailabilityService.calculateStayDuration(checkIn, checkOut);
        Integer zeroDuration = RoomAvailabilityService.calculateStayDuration(checkOut, checkIn);
        Integer nullDuration = RoomAvailabilityService.calculateStayDuration(null, checkOut);
        Test.stopTest();

        Assert.areEqual(4, duration, 'Stay duration should be 4 nights.');
        Assert.areEqual(0, zeroDuration, 'Invalid dates should return 0.');
        Assert.areEqual(0, nullDuration, 'Null dates should return 0.');
    }

    @isTest
    static void testDoDatesOverlap() {
        Date startA = Date.today().addDays(5);
        Date endA = Date.today().addDays(10);

        Test.startTest();
        Boolean overlap1 = RoomAvailabilityService.doDatesOverlap(startA, endA, Date.today().addDays(7), Date.today().addDays(12));
        Boolean overlap2 = RoomAvailabilityService.doDatesOverlap(startA, endA, Date.today().addDays(3), Date.today().addDays(7));
        Boolean overlap3 = RoomAvailabilityService.doDatesOverlap(startA, endA, Date.today().addDays(6), Date.today().addDays(9));

        Boolean noOverlapBefore = RoomAvailabilityService.doDatesOverlap(startA, endA, Date.today().addDays(1), Date.today().addDays(5));
        Boolean noOverlapAfter = RoomAvailabilityService.doDatesOverlap(startA, endA, Date.today().addDays(10), Date.today().addDays(15));
        Boolean nullCase = RoomAvailabilityService.doDatesOverlap(null, endA, startA, null);
        Test.stopTest();

        Assert.isTrue(overlap1, 'Should detect right-overlapping interval.');
        Assert.isTrue(overlap2, 'Should detect left-overlapping interval.');
        Assert.isTrue(overlap3, 'Should detect enclosed overlapping interval.');
        Assert.isFalse(noOverlapBefore, 'Back-to-back departure/arrival should not overlap.');
        Assert.isFalse(noOverlapAfter, 'Separated future dates should not overlap.');
        Assert.isFalse(nullCase, 'Null dates should return false.');
    }

    @isTest
    static void testGetOverlappingReservations() {
        Room__c r = [SELECT Id FROM Room__c LIMIT 1];

        Test.startTest();
        List<Hotel_Reservation__c> overlaps = RoomAvailabilityService.getOverlappingReservations(
            new Set<Id>{ r.Id },
            Date.today().addDays(12),
            Date.today().addDays(18),
            null
        );

        List<Hotel_Reservation__c> noOverlaps = RoomAvailabilityService.getOverlappingReservations(
            new Set<Id>{ r.Id },
            Date.today().addDays(20),
            Date.today().addDays(25),
            null
        );

        List<Hotel_Reservation__c> emptySetResult = RoomAvailabilityService.getOverlappingReservations(
            new Set<Id>(), Date.today(), Date.today().addDays(2), null
        );
        Test.stopTest();

        Assert.areEqual(1, overlaps.size(), 'Should find 1 overlapping reservation.');
        Assert.areEqual(0, noOverlaps.size(), 'Should find 0 reservations outside date window.');
        Assert.areEqual(0, emptySetResult.size(), 'Empty set should return empty list.');
    }
}
