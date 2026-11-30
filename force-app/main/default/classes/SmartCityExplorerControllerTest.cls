@isTest
private class SmartCityExplorerControllerTest {

    @testSetup
    static void setupTestData() {
        Tourism_Destination__c dest = new Tourism_Destination__c(
            Name = 'Hyderabad Test',
            State__c = 'Telangana',
            Best_Season__c = 'Winter',
            Is_Active__c = true
        );
        insert dest;

        Tourism_Attraction__c attr1 = new Tourism_Attraction__c(
            Name = 'Charminar Explorer Test',
            Tourism_Destination__c = dest.Id,
            Category__c = 'Historical',
            Entry_Fee__c = 100,
            Opening_Hours__c = '09:00 AM - 05:00 PM',
            Is_Active__c = true
        );
        Tourism_Attraction__c attr2 = new Tourism_Attraction__c(
            Name = 'Wonderland Safari Test',
            Tourism_Destination__c = dest.Id,
            Category__c = 'Adventure',
            Entry_Fee__c = 800,
            Opening_Hours__c = '08:00 AM - 06:00 PM',
            Is_Active__c = true
        );
        insert new List<Tourism_Attraction__c>{ attr1, attr2 };

        Hotel__c h = new Hotel__c(
            Name = 'Royal Palace Hotel Test',
            Star_Rating__c = '5 Star',
            Location__c = 'HITEC City, Hyderabad',
            Is_Active__c = true
        );
        insert h;

        Contact tourist = new Contact(
            FirstName = 'Explorer',
            LastName = 'Tourist',
            Email = 'explorer.tourist@test.com',
            Tourist_Type__c = 'Domestic'
        );
        insert tourist;
    }

    @isTest
    static void testGetExplorerItemsAttractions() {
        Test.startTest();
        List<SmartCityExplorerController.ExplorerItem> allItems = 
            SmartCityExplorerController.getExplorerItems('Attraction', '', 'All', 1000);
        List<SmartCityExplorerController.ExplorerItem> filteredItems = 
            SmartCityExplorerController.getExplorerItems('Attraction', 'Charminar', 'Historical', 500);
        Test.stopTest();

        System.assertNotEquals(0, allItems.size(), 'Should return attractions');
        System.assertEquals(1, filteredItems.size(), 'Should return single matched attraction');
        System.assertEquals('Charminar Explorer Test', filteredItems[0].name);
    }

    @isTest
    static void testGetExplorerItemsHotels() {
        Test.startTest();
        List<SmartCityExplorerController.ExplorerItem> hotels = 
            SmartCityExplorerController.getExplorerItems('Hotel', 'Palace', '5 Star', null);
        Test.stopTest();

        System.assertEquals(1, hotels.size(), 'Should find 5-star hotel');
        System.assertEquals('Hotel', hotels[0].itemType);
    }

    @isTest
    static void testQuickBookAttraction() {
        Contact tourist = [SELECT Id FROM Contact WHERE LastName = 'Tourist' LIMIT 1];
        Tourism_Attraction__c attr = [SELECT Id FROM Tourism_Attraction__c WHERE Name = 'Charminar Explorer Test' LIMIT 1];

        Test.startTest();
        SmartCityExplorerController.QuickBookingResult res = 
            SmartCityExplorerController.quickBookAttraction(tourist.Id, attr.Id, Date.today().addDays(3), 2);
        Test.stopTest();

        System.assertEquals(true, res.isSuccess, 'Booking should succeed');
        System.assertNotEquals(null, res.bookingId, 'Booking ID should be populated');
    }

    @isTest
    static void testQuickBookAttractionValidationFailure() {
        Contact tourist = [SELECT Id FROM Contact WHERE LastName = 'Tourist' LIMIT 1];

        Test.startTest();
        SmartCityExplorerController.QuickBookingResult res = 
            SmartCityExplorerController.quickBookAttraction(tourist.Id, null, null, 0);
        Test.stopTest();

        System.assertEquals(false, res.isSuccess, 'Booking should fail on missing fields');
    }
}
