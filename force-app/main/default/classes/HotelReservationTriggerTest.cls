/**
 * @description Comprehensive unit tests for HotelReservationTrigger and HotelReservationTriggerHandler.
 */
@isTest
private class HotelReservationTriggerTest {

    @testSetup
    static void setupTestData() {
        Hotel__c h = new Hotel__c(
            Name = 'ITC Kohenur',
            Location__c = 'HITEC City',
            Star_Rating__c = '5 Star',
            Is_Active__c = true
        );
        insert h;

        Room__c r1 = new Room__c(
            Name = 'Room 101',
            Hotel__c = h.Id,
            Room_Type__c = 'Deluxe',
            Price_Per_Night__c = 6000,
            Max_Guests__c = 2,
            Is_Available__c = true
        );
        Room__c r2 = new Room__c(
            Name = 'Room 102',
            Hotel__c = h.Id,
            Room_Type__c = 'Suite',
            Price_Per_Night__c = 12000,
            Max_Guests__c = 4,
            Is_Available__c = true
        );
        insert new List<Room__c>{ r1, r2 };
    }

    @isTest
    static void testSingleReservationSuccess() {
        Room__c r = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 101' LIMIT 1];

        Test.startTest();
        Hotel_Reservation__c res = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(5),
            Check_Out_Date__c = Date.today().addDays(10),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        insert res;
        Test.stopTest();

        Hotel_Reservation__c queried = [SELECT Id, Status__c FROM Hotel_Reservation__c WHERE Id = :res.Id];
        Assert.areEqual('Confirmed', queried.Status__c, 'Reservation should insert successfully.');
    }

    @isTest
    static void testDoubleBookingCollision() {
        Room__c r = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 101' LIMIT 1];

        insert new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(5),
            Check_Out_Date__c = Date.today().addDays(10),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );

        Test.startTest();
        Hotel_Reservation__c collidingRes = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(7),
            Check_Out_Date__c = Date.today().addDays(12),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );

        Boolean exceptionCaught = false;
        try {
            insert collidingRes;
        } catch (DmlException ex) {
            exceptionCaught = true;
            Assert.isTrue(ex.getMessage().contains('already reserved'), 'Error message should indicate room is already reserved.');
        }
        Test.stopTest();

        Assert.isTrue(exceptionCaught, 'Overlapping reservation should throw a DmlException.');
    }

    @isTest
    static void testUpdateCollision() {
        Room__c r = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 101' LIMIT 1];

        Hotel_Reservation__c res1 = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(5),
            Check_Out_Date__c = Date.today().addDays(10),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        Hotel_Reservation__c res2 = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(20),
            Check_Out_Date__c = Date.today().addDays(25),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        insert new List<Hotel_Reservation__c>{ res1, res2 };

        Test.startTest();
        res2.Check_In_Date__c = Date.today().addDays(8);
        res2.Check_Out_Date__c = Date.today().addDays(14);

        Boolean exceptionCaught = false;
        try {
            update res2;
        } catch (DmlException ex) {
            exceptionCaught = true;
        }
        Test.stopTest();

        Assert.isTrue(exceptionCaught, 'Updating to an overlapping date range should be blocked.');
    }

    @isTest
    static void testInBatchCollision() {
        Room__c r = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 101' LIMIT 1];

        Hotel_Reservation__c resA = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(5),
            Check_Out_Date__c = Date.today().addDays(10),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        Hotel_Reservation__c resB = new Hotel_Reservation__c(
            Hotel__c = r.Hotel__c,
            Room__c = r.Id,
            Check_In_Date__c = Date.today().addDays(7),
            Check_Out_Date__c = Date.today().addDays(12),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );

        Test.startTest();
        Database.SaveResult[] results = Database.insert(new List<Hotel_Reservation__c>{ resA, resB }, false);
        Test.stopTest();

        Assert.isTrue(results[0].isSuccess(), 'First reservation in batch should succeed.');
        Assert.isFalse(results[1].isSuccess(), 'Second conflicting reservation in batch should fail.');
    }

    @isTest
    static void testBulkReservations() {
        Room__c r1 = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 101' LIMIT 1];
        Room__c r2 = [SELECT Id, Hotel__c FROM Room__c WHERE Name = 'Room 102' LIMIT 1];

        List<Hotel_Reservation__c> bulkList = new List<Hotel_Reservation__c>();
        for (Integer i = 0; i < 10; i++) {
            bulkList.add(new Hotel_Reservation__c(
                Hotel__c = r1.Hotel__c,
                Room__c = r1.Id,
                Check_In_Date__c = Date.today().addDays(i * 10 + 1),
                Check_Out_Date__c = Date.today().addDays(i * 10 + 5),
                Number_of_Guests__c = 1,
                Status__c = 'Confirmed'
            ));
            bulkList.add(new Hotel_Reservation__c(
                Hotel__c = r2.Hotel__c,
                Room__c = r2.Id,
                Check_In_Date__c = Date.today().addDays(i * 10 + 1),
                Check_Out_Date__c = Date.today().addDays(i * 10 + 5),
                Number_of_Guests__c = 2,
                Status__c = 'Confirmed'
            ));
        }

        Test.startTest();
        insert bulkList;
        Test.stopTest();

        List<Hotel_Reservation__c> inserted = [SELECT Id FROM Hotel_Reservation__c WHERE Id IN :bulkList];
        Assert.areEqual(20, inserted.size(), 'All 20 bulk reservations should be created without governor limit issues.');
    }
}
