/**
 * @description Comprehensive unit tests for TouristServiceAction Invocable Apex.
 */
@isTest
private class TouristServiceActionTest {

    @testSetup
    static void setupTestData() {
        Tourism_Destination__c dest = new Tourism_Destination__c(
            Name = 'Hyderabad',
            State__c = 'Telangana',
            Is_Active__c = true
        );
        insert dest;

        Tourism_Attraction__c att = new Tourism_Attraction__c(
            Name = 'Charminar Heritage Walk',
            Tourism_Destination__c = dest.Id,
            Category__c = 'Historical',
            Entry_Fee__c = 50,
            Is_Active__c = true
        );
        insert att;

        Hotel__c h = new Hotel__c(Name = 'Hotel Taj Krishna', Location__c = 'Banjara Hills', Is_Active__c = true);
        insert h;

        Room__c r = new Room__c(
            Name = 'Deluxe Room 201',
            Hotel__c = h.Id,
            Room_Type__c = 'Deluxe',
            Price_Per_Night__c = 5000,
            Max_Guests__c = 2,
            Is_Available__c = true
        );
        insert r;

        Driver__c d = new Driver__c(
            Name = 'Suresh Goud',
            License_Number__c = 'DL-TS-12345',
            Is_Available__c = true,
            Rating__c = 4.8,
            Status__c = 'Active'
        );
        insert d;

        Vehicle__c v = new Vehicle__c(
            Name = 'Honda City TS01',
            Registration_Number__c = 'TS01AB5678',
            Vehicle_Type__c = 'Sedan',
            Capacity__c = 4,
            Is_Available__c = true,
            Status__c = 'Active'
        );
        insert v;

        Contact c = new Contact(
            LastName = 'Reddy',
            Email = 'tourist.reddy@example.com',
            Tourist_Type__c = 'Domestic'
        );
        insert c;
    }

    @isTest
    static void testCheckRoomAvailable() {
        TouristServiceAction.TouristServiceRequest req = new TouristServiceAction.TouristServiceRequest();
        req.actionType = 'CheckRoom';
        req.hotelName = 'Taj Krishna';
        req.roomType = 'Deluxe';
        req.checkInDate = Date.today().addDays(2);
        req.checkOutDate = Date.today().addDays(5);

        Test.startTest();
        List<TouristServiceAction.TouristServiceResult> results = TouristServiceAction.executeAction(
            new List<TouristServiceAction.TouristServiceRequest>{ req }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size());
        Assert.isTrue(results[0].isSuccess, 'Should successfully check room availability.');
        Assert.areEqual(1, results[0].availableCount, 'Should find 1 available room.');
    }

    @isTest
    static void testCheckRoomInvalidDates() {
        TouristServiceAction.TouristServiceRequest req = new TouristServiceAction.TouristServiceRequest();
        req.actionType = 'CheckRoom';
        req.hotelName = 'Taj Krishna';
        req.checkInDate = null;

        Test.startTest();
        List<TouristServiceAction.TouristServiceResult> results = TouristServiceAction.executeAction(
            new List<TouristServiceAction.TouristServiceRequest>{ req }
        );
        Test.stopTest();

        Assert.isFalse(results[0].isSuccess, 'Null dates should return error.');
    }

    @isTest
    static void testBookTransport() {
        TouristServiceAction.TouristServiceRequest req = new TouristServiceAction.TouristServiceRequest();
        req.actionType = 'BookTransport';
        req.pickupLocation = 'Secunderabad Station';
        req.dropLocation = 'Hotel Taj Krishna';
        req.vehicleType = 'Sedan';
        req.passengerCount = 2;
        req.touristEmail = 'tourist.reddy@example.com';

        Test.startTest();
        List<TouristServiceAction.TouristServiceResult> results = TouristServiceAction.executeAction(
            new List<TouristServiceAction.TouristServiceRequest>{ req }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size());
        Assert.isTrue(results[0].isSuccess, 'Transport should be successfully booked.');
        Assert.isNotNull(results[0].recordId, 'Transport Request ID should be returned.');
    }

    @isTest
    static void testQueryAttractions() {
        TouristServiceAction.TouristServiceRequest req = new TouristServiceAction.TouristServiceRequest();
        req.actionType = 'QueryAttractions';

        Test.startTest();
        List<TouristServiceAction.TouristServiceResult> results = TouristServiceAction.executeAction(
            new List<TouristServiceAction.TouristServiceRequest>{ req }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size());
        Assert.isTrue(results[0].isSuccess, 'Attractions query should succeed.');
        Assert.isTrue(results[0].responseMessage.contains('Charminar'), 'Response should mention Charminar.');
    }

    @isTest
    static void testUnsupportedAction() {
        TouristServiceAction.TouristServiceRequest req = new TouristServiceAction.TouristServiceRequest();
        req.actionType = 'UnknownAction';

        Test.startTest();
        List<TouristServiceAction.TouristServiceResult> results = TouristServiceAction.executeAction(
            new List<TouristServiceAction.TouristServiceRequest>{ req }
        );
        Test.stopTest();

        Assert.isFalse(results[0].isSuccess, 'Unknown action should return failure.');
    }
}
