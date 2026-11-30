@isTest
private class AgentforceReasoningServiceTest {

    @testSetup
    static void setupTestData() {
        // Destination & Attraction
        Tourism_Destination__c dest = new Tourism_Destination__c(
            Name = 'Hyderabad Metro',
            State__c = 'Telangana',
            Best_Season__c = 'Winter',
            Is_Active__c = true
        );
        insert dest;

        Tourism_Attraction__c att = new Tourism_Attraction__c(
            Name = 'Charminar Heritage',
            Tourism_Destination__c = dest.Id,
            Category__c = 'Historical',
            Entry_Fee__c = 50.00,
            Is_Active__c = true
        );
        insert att;

        // Hotel & Room
        Hotel__c hotel = new Hotel__c(
            Name = 'Grand Palace Hotel',
            Star_Rating__c = '5 Star',
            Is_Active__c = true
        );
        insert hotel;

        Room__c room = new Room__c(
            Name = 'Suite 301',
            Hotel__c = hotel.Id,
            Room_Type__c = 'Suite',
            Price_Per_Night__c = 15000.00,
            Max_Guests__c = 3,
            Floor__c = 3,
            Is_Available__c = true
        );
        insert room;

        // Vehicle & Driver
        Vehicle__c veh = new Vehicle__c(
            Name = 'Electric Van 10',
            Vehicle_Type__c = 'Van',
            Registration_Number__c = 'TS09EV9999',
            Capacity__c = 8,
            Is_Available__c = true,
            Status__c = 'Active'
        );
        insert veh;

        Driver__c driver = new Driver__c(
            Name = 'Ravi Kiran',
            Phone__c = '+919988776655',
            License_Number__c = 'DL-TEST-9999',
            Rating__c = 4.9,
            Status__c = 'Active',
            Is_Available__c = true
        );
        insert driver;

        // Tourist Contact
        Contact tourist = new Contact(
            FirstName = 'Arjun',
            LastName = 'Sharma',
            Email = 'arjun.test@smartcity.org',
            Tourist_Type__c = 'Domestic'
        );
        insert tourist;
    }

    @isTest
    static void testTopicClassification() {
        Test.startTest();
        System.assertEquals('Hotel_Booking', AgentforceReasoningService.classifyTopic('Can I book a room for 3 nights?'), 'Should classify as Hotel_Booking');
        System.assertEquals('Transport_Dispatch', AgentforceReasoningService.classifyTopic('I need a ride to the airport'), 'Should classify as Transport_Dispatch');
        System.assertEquals('Tourism_Concierge', AgentforceReasoningService.classifyTopic('What are the top heritage spots to visit?'), 'Should classify as Tourism_Concierge');
        System.assertEquals('Tourism_Concierge', AgentforceReasoningService.classifyTopic(''), 'Blank prompt defaults to Tourism_Concierge');
        Test.stopTest();
    }

    @isTest
    static void testHotelBookingFlowSuccess() {
        AgentforceReasoningService.AgentQueryRequest req = new AgentforceReasoningService.AgentQueryRequest();
        req.userPrompt = 'I want to reserve a deluxe room at Grand Palace';
        req.checkInDate = Date.today().addDays(5);
        req.checkOutDate = Date.today().addDays(8);

        Test.startTest();
        List<AgentforceReasoningService.AgentQueryResponse> responses = 
            AgentforceReasoningService.reasonAndExecute(new List<AgentforceReasoningService.AgentQueryRequest>{ req });
        Test.stopTest();

        System.assertEquals(1, responses.size(), 'Should return one response');
        System.assertEquals('Hotel_Booking', responses[0].matchedTopic, 'Topic should be Hotel_Booking');
        System.assertEquals(false, responses[0].guardrailTriggered, 'Valid dates should not trigger guardrail');
        System.assertEquals('CheckRoom', responses[0].actionExecuted, 'Action should be CheckRoom');
        System.assert(responses[0].agentResponse.contains('Grand Palace Hotel'), 'Should mention hotel');
    }

    @isTest
    static void testHotelBookingGuardrailBlock() {
        AgentforceReasoningService.AgentQueryRequest req = new AgentforceReasoningService.AgentQueryRequest();
        req.userPrompt = 'Check room availability for me';
        req.checkInDate = Date.today().addDays(10);
        req.checkOutDate = Date.today().addDays(5); // Invalid: Check-out before Check-in

        Test.startTest();
        List<AgentforceReasoningService.AgentQueryResponse> responses = 
            AgentforceReasoningService.reasonAndExecute(new List<AgentforceReasoningService.AgentQueryRequest>{ req });
        Test.stopTest();

        System.assertEquals(true, responses[0].guardrailTriggered, 'Invalid dates should trigger guardrail');
        System.assert(responses[0].guardrailMessage.contains('strictly follow'), 'Guardrail message should explain date order');
        System.assertEquals('None (Blocked by Guardrail)', responses[0].actionExecuted, 'Action should be blocked');
    }

    @isTest
    static void testTransportDispatchWithCapacityGuardrail() {
        AgentforceReasoningService.AgentQueryRequest req = new AgentforceReasoningService.AgentQueryRequest();
        req.userPrompt = 'We need a cab for 6 people from Airport to Hotel';
        req.passengerCount = 6;
        req.pickupLocation = 'RGIA Hyderabad';
        req.dropLocation = 'Grand Palace Hotel';
        req.touristEmail = 'arjun.test@smartcity.org';

        Test.startTest();
        List<AgentforceReasoningService.AgentQueryResponse> responses = 
            AgentforceReasoningService.reasonAndExecute(new List<AgentforceReasoningService.AgentQueryRequest>{ req });
        Test.stopTest();

        System.assertEquals('Transport_Dispatch', responses[0].matchedTopic, 'Topic should be Transport_Dispatch');
        System.assertEquals(true, responses[0].guardrailTriggered, 'Group size > 4 should trigger capacity guardrail');
        System.assert(responses[0].guardrailMessage.contains('Van'), 'Should recommend Van for large group');
        System.assertEquals('BookTransport', responses[0].actionExecuted, 'Should execute BookTransport');
        System.assertNotEquals(null, responses[0].recordId, 'Should create transport request');
    }

    @isTest
    static void testTourismConciergeAttractions() {
        AgentforceReasoningService.AgentQueryRequest req = new AgentforceReasoningService.AgentQueryRequest();
        req.userPrompt = 'Tell me about the best tourist spots in the city';

        Test.startTest();
        List<AgentforceReasoningService.AgentQueryResponse> responses = 
            AgentforceReasoningService.reasonAndExecute(new List<AgentforceReasoningService.AgentQueryRequest>{ req });
        Test.stopTest();

        System.assertEquals('Tourism_Concierge', responses[0].matchedTopic, 'Topic should be Tourism_Concierge');
        System.assertEquals('QueryAttractions', responses[0].actionExecuted, 'Action should be QueryAttractions');
        System.assert(responses[0].agentResponse.contains('Charminar Heritage'), 'Response should mention Charminar');
    }
}
