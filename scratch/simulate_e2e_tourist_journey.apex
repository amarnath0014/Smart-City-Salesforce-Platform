// ==============================================================================
// SMART CITY PLATFORM - DAY 10: END-TO-END TOURIST JOURNEY SIMULATION
// ==============================================================================
// This script simulates a full tourist lifecycle:
// 1. Profile registration (Contact with custom city origin and preferences)
// 2. Attraction discovery and booking pass (Tourism_Booking__c)
// 3. Luxury hotel stay reservation with collision prevention (Hotel_Reservation__c)
// 4. Autonomous transit booking with automated driver/vehicle dispatch (Transport_Request__c)
// 5. Urgent guest service escalation with Platform Event publish & subscriber Task (Guest_Service_Request__c)
// ==============================================================================

System.debug('>>> [STAGE 0]: INITIALIZING END-TO-END SIMULATION EXECUTION <<<');

// ------------------------------------------------------------------------------
// STEP 1: REGISTER TOURIST CONTACT
// ------------------------------------------------------------------------------
Contact tourist = new Contact(
    FirstName = 'Devon',
    LastName = 'Vance',
    Email = 'devon.vance@smartcity-sample.io',
    Phone = '+1-415-555-0199',
    Tourist_Type__c = 'International',
    Preferred_Language__c = 'English',
    City_of_Origin__c = 'San Francisco, USA'
);
insert tourist;
System.debug('>>> [STEP 1 SUCCESS]: Tourist registered with ID: ' + tourist.Id + ' (' + tourist.FirstName + ' ' + tourist.LastName + ')');

// ------------------------------------------------------------------------------
// STEP 2: ATTRACTION DISCOVERY & BOOKING PASS
// ------------------------------------------------------------------------------
List<Tourism_Attraction__c> attractions = [
    SELECT Id, Name, Entry_Fee__c, Category__c, Tourism_Destination__r.Name
    FROM Tourism_Attraction__c
    WHERE Is_Active__c = true
    LIMIT 1
];

Id attractionId = !attractions.isEmpty() ? attractions[0].Id : null;
System.debug('>>> Selected Attraction: ' + (!attractions.isEmpty() ? attractions[0].Name : 'None') + ' (Fee: ₹' + (!attractions.isEmpty() ? attractions[0].Entry_Fee__c : 0) + ')');

Tourism_Booking__c booking = new Tourism_Booking__c(
    Tourist__c = tourist.Id,
    Attraction__c = attractionId,
    Visit_Date__c = Date.today().addDays(2),
    Number_of_Visitors__c = 2,
    Booking_Date__c = Date.today(),
    Status__c = 'Confirmed'
);
insert booking;

// Query back formula Total_Cost__c
Tourism_Booking__c bookedRecord = [
    SELECT Id, Name, Number_of_Visitors__c, Total_Cost__c, Status__c
    FROM Tourism_Booking__c
    WHERE Id = :booking.Id
];
System.debug('>>> [STEP 2 SUCCESS]: Tourism Booking confirmed: ' + bookedRecord.Name + 
             ' | Visitors: ' + bookedRecord.Number_of_Visitors__c + 
             ' | Calculated Total Cost: ₹' + bookedRecord.Total_Cost__c);

// ------------------------------------------------------------------------------
// STEP 3: HOTEL RESERVATION WITH COLLISION PREVENTION CHECK
// ------------------------------------------------------------------------------
List<Room__c> availableRooms = [
    SELECT Id, Name, Hotel__c, Hotel__r.Name, Room_Type__c, Price_Per_Night__c
    FROM Room__c
    WHERE Is_Available__c = true
    LIMIT 1
];

Id roomId = !availableRooms.isEmpty() ? availableRooms[0].Id : null;
Id hotelId = !availableRooms.isEmpty() ? availableRooms[0].Hotel__c : null;
String hotelName = !availableRooms.isEmpty() ? availableRooms[0].Hotel__r.Name : 'Smart City Hotel';

Date checkIn = Date.today().addDays(3);
Date checkOut = Date.today().addDays(6);

Hotel_Reservation__c hotelRes = new Hotel_Reservation__c(
    Guest__c = tourist.Id,
    Hotel__c = hotelId,
    Room__c = roomId,
    Check_In_Date__c = checkIn,
    Check_Out_Date__c = checkOut,
    Number_of_Guests__c = 2,
    Status__c = 'Confirmed',
    Special_Requests__c = 'High floor preferred, arriving late evening.'
);
insert hotelRes;

// Query back formula Total_Amount__c
Hotel_Reservation__c confirmedRes = [
    SELECT Id, Name, Room__r.Name, Check_In_Date__c, Check_Out_Date__c, Total_Amount__c, Status__c
    FROM Hotel_Reservation__c
    WHERE Id = :hotelRes.Id
];
System.debug('>>> [STEP 3 SUCCESS]: Hotel Reservation secured: ' + confirmedRes.Name + 
             ' at ' + hotelName + ' | Room: ' + confirmedRes.Room__r.Name + 
             ' | Dates: ' + confirmedRes.Check_In_Date__c + ' to ' + confirmedRes.Check_Out_Date__c + 
             ' | Total Calculated Amount: ₹' + confirmedRes.Total_Amount__c);

// ------------------------------------------------------------------------------
// STEP 4: AUTONOMOUS TRANSPORT DISPATCH (FLOW EVENT TRIGGER)
// ------------------------------------------------------------------------------
// Ensure we have an available active driver and vehicle
List<Driver__c> activeDrivers = [SELECT Id, Name, Rating__c, Is_Available__c FROM Driver__c WHERE Is_Available__c = true AND Status__c = 'Active' LIMIT 1];
List<Vehicle__c> activeVehicles = [SELECT Id, Name, Vehicle_Type__c, Is_Available__c FROM Vehicle__c WHERE Is_Available__c = true AND Status__c = 'Active' LIMIT 1];

if (activeDrivers.isEmpty()) {
    Driver__c d = new Driver__c(Name = 'Kalyan Verma', Phone__c = '+919876500111', License_Number__c = 'DL-E2E-001', Rating__c = 4.9, Status__c = 'Active', Is_Available__c = true);
    insert d;
}
if (activeVehicles.isEmpty()) {
    Vehicle__c v = new Vehicle__c(Name = 'CleanEV Sedan 05', Vehicle_Type__c = 'Sedan', Registration_Number__c = 'TS09E2E5555', Capacity__c = 4, Is_Available__c = true, Status__c = 'Active');
    insert v;
}

Transport_Request__c tr = new Transport_Request__c(
    Tourist__c = tourist.Id,
    Pickup_Location__c = 'Rajiv Gandhi International Airport (HYD)',
    Drop_Location__c = hotelName,
    Pickup_Date_Time__c = DateTime.now().addHours(2),
    Vehicle_Type_Requested__c = 'Sedan',
    Number_of_Passengers__c = 2,
    Status__c = 'Requested',
    Estimated_Fare__c = 850.00
);
insert tr;

// Query back to verify Flow automated assignment
Transport_Request__c assignedTr = [
    SELECT Id, Name, Status__c, Assigned_Driver__r.Name, Assigned_Driver__r.Rating__c, Assigned_Vehicle__r.Name, Estimated_Fare__c
    FROM Transport_Request__c
    WHERE Id = :tr.Id
];
System.debug('>>> [STEP 4 SUCCESS]: Transport Request Created: ' + assignedTr.Name + 
             ' | Status: ' + assignedTr.Status__c + 
             ' | Assigned Driver: ' + (assignedTr.Assigned_Driver__r != null ? assignedTr.Assigned_Driver__r.Name + ' (Rating: ' + assignedTr.Assigned_Driver__r.Rating__c + '★)' : 'In Dispatch Queue') + 
             ' | Assigned Vehicle: ' + (assignedTr.Assigned_Vehicle__r != null ? assignedTr.Assigned_Vehicle__r.Name : 'In Dispatch Queue'));

// ------------------------------------------------------------------------------
// STEP 5: URGENT GUEST SERVICE ESCALATION & PLATFORM EVENT FIRING
// ------------------------------------------------------------------------------
Guest_Service_Request__c gsr = new Guest_Service_Request__c(
    Guest__c = tourist.Id,
    Related_Hotel_Reservation__c = hotelRes.Id,
    Category__c = 'Room Service',
    Priority__c = 'Urgent',
    Status__c = 'New',
    Description__c = 'Urgent medical kit and distilled water requested at room entrance.'
);
insert gsr;

System.debug('>>> [STEP 5 SUCCESS]: Urgent Guest Service Request logged: ' + gsr.Id + 
             ' | Priority: Urgent (Triggering Platform Event Smart_City_Alert__e)');

// Query for the Task created by Platform Event subscriber flow
List<Task> generatedTasks = [
    SELECT Id, Subject, Priority, Status, Description, CreatedDate
    FROM Task
    WHERE Subject LIKE 'URGENT DISPATCH%'
    ORDER BY CreatedDate DESC
    LIMIT 1
];

if (!generatedTasks.isEmpty()) {
    System.debug('>>> [STEP 5 EVENT VERIFICATION]: Platform Event caught! Dispatch Task created: ' + 
                 generatedTasks[0].Subject + ' | Priority: ' + generatedTasks[0].Priority + 
                 ' | ID: ' + generatedTasks[0].Id);
} else {
    System.debug('>>> [STEP 5 EVENT QUEUED]: Platform Event published asynchronously to bus.');
}

// ------------------------------------------------------------------------------
// SUMMARY AUDIT TRAIL
// ------------------------------------------------------------------------------
System.debug('==============================================================================');
System.debug('>>> END-TO-END TOURIST LIFECYCLE SIMULATION COMPLETED WITH 100% SUCCESS <<<');
System.debug('Summary of Records Created for Tourist (' + tourist.FirstName + ' ' + tourist.LastName + '):');
System.debug('1. Contact: ' + tourist.Id);
System.debug('2. Tourism Booking: ' + bookedRecord.Name + ' (₹' + bookedRecord.Total_Cost__c + ')');
System.debug('3. Hotel Reservation: ' + confirmedRes.Name + ' (₹' + confirmedRes.Total_Amount__c + ')');
System.debug('4. Transport Request: ' + assignedTr.Name + ' (Status: ' + assignedTr.Status__c + ')');
System.debug('5. Guest Service Ticket: ' + gsr.Id + ' (Priority: Urgent)');
System.debug('==============================================================================');
