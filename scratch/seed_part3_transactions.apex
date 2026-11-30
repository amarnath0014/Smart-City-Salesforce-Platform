// Part 3: Operational Transactions
System.debug('--- Seeding Part 3: Transactions ---');

List<Contact> tourists = [SELECT Id FROM Contact WHERE Tourist_Type__c != null ORDER BY CreatedDate DESC LIMIT 10];
List<Tourism_Attraction__c> attrs = [SELECT Id FROM Tourism_Attraction__c ORDER BY CreatedDate DESC LIMIT 10];
List<Hotel__c> hotels = [SELECT Id FROM Hotel__c ORDER BY CreatedDate DESC LIMIT 10];
List<Room__c> rooms = [SELECT Id, Price_Per_Night__c FROM Room__c ORDER BY CreatedDate DESC LIMIT 20];
List<Restaurant__c> rests = [SELECT Id FROM Restaurant__c ORDER BY CreatedDate DESC LIMIT 10];
List<Vehicle__c> vehs = [SELECT Id FROM Vehicle__c ORDER BY CreatedDate DESC LIMIT 10];
List<Driver__c> drivers = [SELECT Id FROM Driver__c ORDER BY CreatedDate DESC LIMIT 10];

// Tourism Bookings
List<Tourism_Booking__c> tbList = new List<Tourism_Booking__c>();
if (tourists.size() >= 3 && attrs.size() >= 3) {
    tbList.add(new Tourism_Booking__c(Tourist__c=tourists[0].Id, Attraction__c=attrs[0].Id, Visit_Date__c=Date.today().addDays(5), Number_of_Visitors__c=2, Status__c='Confirmed', Booking_Date__c=Date.today().addDays(-2)));
    tbList.add(new Tourism_Booking__c(Tourist__c=tourists[1].Id, Attraction__c=attrs[1].Id, Visit_Date__c=Date.today().addDays(8), Number_of_Visitors__c=4, Status__c='Planned', Booking_Date__c=Date.today()));
    tbList.add(new Tourism_Booking__c(Tourist__c=tourists[2].Id, Attraction__c=attrs[2].Id, Visit_Date__c=Date.today().addDays(12), Number_of_Visitors__c=3, Status__c='Confirmed', Booking_Date__c=Date.today().addDays(-1)));
    if (tourists.size() >= 5 && attrs.size() >= 5) {
        tbList.add(new Tourism_Booking__c(Tourist__c=tourists[3].Id, Attraction__c=attrs[3].Id, Visit_Date__c=Date.today().addDays(15), Number_of_Visitors__c=2, Status__c='Confirmed', Booking_Date__c=Date.today()));
        tbList.add(new Tourism_Booking__c(Tourist__c=tourists[4].Id, Attraction__c=attrs[4].Id, Visit_Date__c=Date.today().addDays(20), Number_of_Visitors__c=5, Status__c='Planned', Booking_Date__c=Date.today()));
    }
}
if (!tbList.isEmpty()) insert tbList;

// Hotel Reservations
List<Hotel_Reservation__c> hrList = new List<Hotel_Reservation__c>();
if (tourists.size() >= 4 && rooms.size() >= 4 && hotels.size() >= 2) {
    hrList.add(new Hotel_Reservation__c(Guest__c=tourists[0].Id, Hotel__c=hotels[0].Id, Room__c=rooms[0].Id, Check_In_Date__c=Date.today().addDays(70), Check_Out_Date__c=Date.today().addDays(74), Number_of_Guests__c=2, Status__c='Confirmed', Special_Requests__c='High floor room, sunrise view.'));
    hrList.add(new Hotel_Reservation__c(Guest__c=tourists[1].Id, Hotel__c=hotels[0].Id, Room__c=rooms[1].Id, Check_In_Date__c=Date.today().addDays(75), Check_Out_Date__c=Date.today().addDays(78), Number_of_Guests__c=1, Status__c='Pending', Special_Requests__c='Late check-in at 10 PM.'));
    hrList.add(new Hotel_Reservation__c(Guest__c=tourists[2].Id, Hotel__c=hotels[1].Id, Room__c=rooms[2].Id, Check_In_Date__c=Date.today().addDays(80), Check_Out_Date__c=Date.today().addDays(85), Number_of_Guests__c=3, Status__c='Confirmed', Special_Requests__c='Honeymoon setup with floral garlands.'));
    hrList.add(new Hotel_Reservation__c(Guest__c=tourists[3].Id, Hotel__c=hotels[1].Id, Room__c=rooms[3].Id, Check_In_Date__c=Date.today().addDays(86), Check_Out_Date__c=Date.today().addDays(90), Number_of_Guests__c=2, Status__c='Pending', Special_Requests__c='Extra quiet room with garden view.'));
}
if (!hrList.isEmpty()) insert hrList;

// Restaurant Reservations
List<Restaurant_Reservation__c> rrList = new List<Restaurant_Reservation__c>();
if (tourists.size() >= 3 && rests.size() >= 2) {
    rrList.add(new Restaurant_Reservation__c(Guest__c=tourists[0].Id, Restaurant__c=rests[0].Id, Reservation_Date__c=Date.today().addDays(3), Reservation_Time__c='08:00 PM', Number_of_Guests__c=2, Status__c='Confirmed', Special_Requests__c='Quiet table for anniversary dinner.'));
    rrList.add(new Restaurant_Reservation__c(Guest__c=tourists[1].Id, Restaurant__c=rests[1].Id, Reservation_Date__c=Date.today().addDays(5), Reservation_Time__c='07:30 PM', Number_of_Guests__c=4, Status__c='Confirmed', Special_Requests__c='Vegetarian preferences, baby high chair.'));
    rrList.add(new Restaurant_Reservation__c(Guest__c=tourists[2].Id, Restaurant__c=rests[0].Id, Reservation_Date__c=Date.today().addDays(6), Reservation_Time__c='01:00 PM', Number_of_Guests__c=3, Status__c='Requested', Special_Requests__c='Window seating overlooking courtyard.'));
    if (tourists.size() >= 4) {
        rrList.add(new Restaurant_Reservation__c(Guest__c=tourists[3].Id, Restaurant__c=rests[1].Id, Reservation_Date__c=Date.today().addDays(9), Reservation_Time__c='08:30 PM', Number_of_Guests__c=2, Status__c='Requested', Special_Requests__c='Candlelight table for two.'));
    }
}
if (!rrList.isEmpty()) insert rrList;

// Transport Requests
List<Transport_Request__c> trList = new List<Transport_Request__c>();
if (tourists.size() >= 3 && vehs.size() >= 2 && drivers.size() >= 2) {
    trList.add(new Transport_Request__c(Tourist__c=tourists[0].Id, Vehicle_Type_Requested__c='Sedan', Pickup_Location__c='Rajiv Gandhi International Airport (HYD)', Drop_Location__c='Taj Falaknuma Palace, Hyderabad', Pickup_Date_Time__c=DateTime.now().addDays(2), Number_of_Passengers__c=2, Assigned_Vehicle__c=vehs[0].Id, Assigned_Driver__c=drivers[0].Id, Status__c='Assigned', Estimated_Fare__c=1450, Special_Instructions__c='Flight BA-277. Driver holding name board.'));
    trList.add(new Transport_Request__c(Tourist__c=tourists[1].Id, Vehicle_Type_Requested__c='SUV', Pickup_Location__c='ITC Kohenur, HITEC City', Drop_Location__c='Golconda Fort Sound & Light Arena', Pickup_Date_Time__c=DateTime.now().addDays(3), Number_of_Passengers__c=4, Assigned_Vehicle__c=vehs[1].Id, Assigned_Driver__c=drivers[1].Id, Status__c='Assigned', Estimated_Fare__c=950, Special_Instructions__c='Photography gear, large trunk space required.'));
    trList.add(new Transport_Request__c(Tourist__c=tourists[2].Id, Vehicle_Type_Requested__c='Van', Pickup_Location__c='Goa Dabolim Airport (GOI)', Drop_Location__c='W Goa Retreat, Vagator', Pickup_Date_Time__c=DateTime.now().addDays(6), Number_of_Passengers__c=6, Status__c='Requested', Estimated_Fare__c=2800, Special_Instructions__c='Group with surfboards and luggage.'));
}
if (!trList.isEmpty()) insert trList;

// Guest Service Requests
List<Guest_Service_Request__c> gsList = new List<Guest_Service_Request__c>();
if (tourists.size() >= 3) {
    gsList.add(new Guest_Service_Request__c(Guest__c=tourists[0].Id, Category__c='Room Service', Priority__c='High', Status__c='Resolved', Description__c='Requested extra hypoallergenic towels and herbal amenities.', Resolution__c='Housekeeping delivered deluxe herbal amenity kit within 15 minutes.'));
    gsList.add(new Guest_Service_Request__c(Guest__c=tourists[1].Id, Category__c='Information', Priority__c='Medium', Status__c='New', Description__c='Inquired about best sunset spots near Amber Fort.', Resolution__c=''));
    gsList.add(new Guest_Service_Request__c(Guest__c=tourists[2].Id, Category__c='Maintenance', Priority__c='Urgent', Status__c='In Progress', Description__c='Thermostat in suite showing error E-04.', Resolution__c=''));
}
if (!gsList.isEmpty()) insert gsList;

System.debug('Part 3 completed! Transactions seeded successfully.');
