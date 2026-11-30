@IsTest
private class SmartCityGuest360ControllerTest {

    @TestSetup
    static void setupTestData() {
        Contact guest = new Contact(
            FirstName = 'Elena',
            LastName = 'Rostova',
            Email = 'elena.rostova@example.com',
            Phone = '+91 98765 43210',
            City_of_Origin__c = 'Vienna',
            Preferred_Language__c = 'English',
            Tourist_Type__c = 'International'
        );
        insert guest;

        Tourism_Destination__c dest = new Tourism_Destination__c(
            Name = 'Hyderabad',
            State__c = 'Telangana',
            Best_Season__c = 'Winter',
            Is_Active__c = true
        );
        insert dest;

        Tourism_Attraction__c attr = new Tourism_Attraction__c(
            Name = 'Golconda Fort',
            Tourism_Destination__c = dest.Id,
            Category__c = 'Historical',
            Entry_Fee__c = 300.0,
            Is_Active__c = true
        );
        insert attr;

        Tourism_Booking__c tb = new Tourism_Booking__c(
            Tourist__c = guest.Id,
            Attraction__c = attr.Id,
            Visit_Date__c = Date.today().addDays(3),
            Number_of_Visitors__c = 2,
            Status__c = 'Confirmed'
        );
        insert tb;

        Hotel__c hotel = new Hotel__c(
            Name = 'Taj Falaknuma Palace',
            Location__c = 'Falaknuma, Hyderabad',
            Star_Rating__c = '5 Star',
            Is_Active__c = true
        );
        insert hotel;

        Room__c room = new Room__c(
            Name = 'Grand Presidential Suite',
            Hotel__c = hotel.Id,
            Room_Type__c = 'Suite',
            Price_Per_Night__c = 30000.0,
            Max_Guests__c = 2,
            Is_Available__c = true
        );
        insert room;

        Hotel_Reservation__c hr = new Hotel_Reservation__c(
            Guest__c = guest.Id,
            Hotel__c = hotel.Id,
            Room__c = room.Id,
            Check_In_Date__c = Date.today().addDays(1),
            Check_Out_Date__c = Date.today().addDays(3),
            Number_of_Guests__c = 2,
            Status__c = 'Confirmed'
        );
        insert hr;

        Restaurant__c rest = new Restaurant__c(
            Name = 'Adaa Fine Dining',
            Location__c = 'Hyderabad',
            Cuisine_Type__c = 'Indian',
            Price_Range__c = 'Fine Dining',
            Is_Active__c = true
        );
        insert rest;

        Vehicle__c veh = new Vehicle__c(
            Name = 'Luxury EV Limousine',
            Vehicle_Type__c = 'Sedan',
            Registration_Number__c = 'TS-09-VIP-9999',
            Capacity__c = 4,
            Is_Available__c = true
        );
        insert veh;

        Driver__c driver = new Driver__c(
            Name = 'Master Chauffeur Rajiv',
            License_Number__c = 'DL-VIP-8888',
            Rating__c = 5.0,
            Is_Available__c = true
        );
        insert driver;

        Transport_Request__c tr = new Transport_Request__c(
            Tourist__c = guest.Id,
            Pickup_Location__c = 'Airport Terminal 2',
            Drop_Location__c = 'Taj Falaknuma Palace',
            Pickup_Date_Time__c = Datetime.now().addDays(1),
            Vehicle_Type_Requested__c = 'Sedan',
            Number_of_Passengers__c = 2,
            Assigned_Vehicle__c = veh.Id,
            Assigned_Driver__c = driver.Id,
            Estimated_Fare__c = 2500.0,
            Status__c = 'Assigned'
        );
        insert tr;
    }

    @IsTest
    static void testGetSampleGuests() {
        Test.startTest();
        List<Contact> guests = SmartCityGuest360Controller.getSampleGuests();
        Test.stopTest();
        System.assert(!guests.isEmpty(), 'Expected sample guests');
    }

    @IsTest
    static void testGetGuestProfile() {
        Contact c = [SELECT Id FROM Contact WHERE Email = 'elena.rostova@example.com' LIMIT 1];

        Test.startTest();
        SmartCityGuest360Controller.GuestProfile profile = SmartCityGuest360Controller.getGuestProfile(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, profile);
        System.assertEquals('Elena Rostova', profile.name);
        System.assertEquals('Vienna', profile.cityOfOrigin);
        System.assert(profile.totalSpend > 0, 'Total spend should be positive');
        System.assert(profile.totalBookings >= 3, 'Should have hotel, tour, and transport bookings');
        System.assertNotEquals('Silver Urban Explorer', profile.loyaltyTier, 'High spend should elevate tier');
    }

    @IsTest
    static void testGetGuestProfileFallback() {
        Test.startTest();
        SmartCityGuest360Controller.GuestProfile profile = SmartCityGuest360Controller.getGuestProfile(null);
        Test.stopTest();
        System.assertNotEquals(null, profile, 'Should fallback to available contact');
    }

    @IsTest
    static void testGetPersonalizedRecommendations() {
        Contact c = [SELECT Id FROM Contact WHERE Email = 'elena.rostova@example.com' LIMIT 1];

        Test.startTest();
        List<SmartCityGuest360Controller.RecommendationItem> recs = SmartCityGuest360Controller.getPersonalizedRecommendations(c.Id);
        Test.stopTest();

        System.assert(!recs.isEmpty(), 'Expected recommendations');
        System.assertNotEquals(null, recs[0].title);
        System.assertNotEquals(null, recs[0].aiReasoning);
    }

    @IsTest
    static void testGenerateSmartItinerary() {
        Contact c = [SELECT Id FROM Contact WHERE Email = 'elena.rostova@example.com' LIMIT 1];

        Test.startTest();
        String itin = SmartCityGuest360Controller.generateSmartItinerary(c.Id, 'Hyderabad', 3);
        String defaultItin = SmartCityGuest360Controller.generateSmartItinerary(null, null, null);
        Test.stopTest();

        System.assert(itin.contains('ELENA ROSTOVA'));
        System.assert(itin.contains('DAY 1'));
        System.assert(itin.contains('DAY 2'));
        System.assert(itin.contains('DAY 3'));
        System.assert(defaultItin.contains('DAY 1'));
    }
}
