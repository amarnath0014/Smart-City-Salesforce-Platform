/**
 * @description Invocable Apex Action allowing Agentforce Service & Employee Agents
 *              to query availability and autonomously orchestrate tourist services.
 */
public with sharing class TouristServiceAction {

    public class TouristServiceRequest {
        @InvocableVariable(label='Action Type' description='Action to perform: CheckRoom, BookTransport, QueryAttractions' required=true)
        public String actionType;

        @InvocableVariable(label='Hotel Name' description='Name of hotel for room checking')
        public String hotelName;

        @InvocableVariable(label='Room Type' description='Room type: Standard, Deluxe, Suite, Family')
        public String roomType;

        @InvocableVariable(label='Check-In Date' description='Arrival date')
        public Date checkInDate;

        @InvocableVariable(label='Check-Out Date' description='Departure date')
        public Date checkOutDate;

        @InvocableVariable(label='Pickup Location' description='Pickup address/point')
        public String pickupLocation;

        @InvocableVariable(label='Drop Location' description='Destination address/point')
        public String dropLocation;

        @InvocableVariable(label='Vehicle Type' description='Requested vehicle: Sedan, SUV, Van, Auto-Rickshaw')
        public String vehicleType;

        @InvocableVariable(label='Passenger Count' description='Number of passengers')
        public Integer passengerCount;

        @InvocableVariable(label='Tourist Email' description='Email of the tourist')
        public String touristEmail;
    }

    public class TouristServiceResult {
        @InvocableVariable(label='Is Success' description='Whether the action succeeded')
        public Boolean isSuccess;

        @InvocableVariable(label='Response Message' description='Natural language summary for Agentforce to communicate to the user')
        public String responseMessage;

        @InvocableVariable(label='Record ID' description='Salesforce ID of any created or queried record')
        public String recordId;

        @InvocableVariable(label='Available Count' description='Count of available options')
        public Integer availableCount;
    }

    @InvocableMethod(
        label='Execute Smart City Service Action' 
        description='Grounded Agentforce action to check room availability, book city transport, or query city attractions.'
        category='Smart City Tourism'
    )
    public static List<TouristServiceResult> executeAction(List<TouristServiceRequest> requests) {
        List<TouristServiceResult> results = new List<TouristServiceResult>();

        for (TouristServiceRequest req : requests) {
            TouristServiceResult res = new TouristServiceResult();
            try {
                if (req.actionType == 'CheckRoom') {
                    handleCheckRoom(req, res);
                } else if (req.actionType == 'BookTransport') {
                    handleBookTransport(req, res);
                } else if (req.actionType == 'QueryAttractions') {
                    handleQueryAttractions(req, res);
                } else {
                    res.isSuccess = false;
                    res.responseMessage = 'Unsupported action type: ' + req.actionType;
                }
            } catch (Exception ex) {
                res.isSuccess = false;
                res.responseMessage = 'Error processing request: ' + ex.getMessage();
            }
            results.add(res);
        }

        return results;
    }

    private static void handleCheckRoom(TouristServiceRequest req, TouristServiceResult res) {
        if (req.checkInDate == null || req.checkOutDate == null) {
            res.isSuccess = false;
            res.responseMessage = 'Please provide valid Check-In and Check-Out dates.';
            return;
        }

        String hotelFilter = String.isNotBlank(req.hotelName) ? '%' + req.hotelName + '%' : '%';
        String roomTypeFilter = String.isNotBlank(req.roomType) ? req.roomType : '%';

        List<Room__c> matchingRooms = [
            SELECT Id, Name, Room_Type__c, Price_Per_Night__c, Hotel__r.Name
            FROM Room__c
            WHERE Hotel__r.Name LIKE :hotelFilter
              AND Room_Type__c LIKE :roomTypeFilter
              AND Is_Available__c = true
            WITH USER_MODE
            LIMIT 50
        ];

        if (matchingRooms.isEmpty()) {
            res.isSuccess = false;
            res.availableCount = 0;
            res.responseMessage = 'No active rooms found matching your criteria at ' + req.hotelName;
            return;
        }

        Set<Id> roomIds = new Map<Id, Room__c>(matchingRooms).keySet();

        List<Hotel_Reservation__c> overlaps = RoomAvailabilityService.getOverlappingReservations(
            roomIds, req.checkInDate, req.checkOutDate, null
        );

        Set<Id> bookedRoomIds = new Set<Id>();
        for (Hotel_Reservation__c resRecord : overlaps) {
            bookedRoomIds.add(resRecord.Room__c);
        }

        List<Room__c> availableRooms = new List<Room__c>();
        for (Room__c r : matchingRooms) {
            if (!bookedRoomIds.contains(r.Id)) {
                availableRooms.add(r);
            }
        }

        res.isSuccess = true;
        res.availableCount = availableRooms.size();
        if (!availableRooms.isEmpty()) {
            Room__c best = availableRooms[0];
            res.recordId = best.Id;
            res.responseMessage = 'Found ' + availableRooms.size() + ' available room(s). Recommended: ' + 
                                  best.Name + ' (' + best.Room_Type__c + ') at ' + best.Hotel__r.Name + 
                                  ' for ₹' + best.Price_Per_Night__c + '/night.';
        } else {
            res.responseMessage = 'All rooms of this type are currently booked for the requested dates.';
        }
    }

    private static void handleBookTransport(TouristServiceRequest req, TouristServiceResult res) {
        if (String.isBlank(req.pickupLocation) || String.isBlank(req.dropLocation)) {
            res.isSuccess = false;
            res.responseMessage = 'Pickup and Drop locations are required to book transport.';
            return;
        }

        Id touristId = null;
        if (String.isNotBlank(req.touristEmail)) {
            List<Contact> contacts = [
                SELECT Id FROM Contact WHERE Email = :req.touristEmail WITH USER_MODE LIMIT 1
            ];
            if (!contacts.isEmpty()) {
                touristId = contacts[0].Id;
            }
        }

        Transport_Request__c tr = new Transport_Request__c(
            Tourist__c = touristId,
            Pickup_Location__c = req.pickupLocation,
            Drop_Location__c = req.dropLocation,
            Vehicle_Type_Requested__c = String.isNotBlank(req.vehicleType) ? req.vehicleType : 'Sedan',
            Number_of_Passengers__c = (req.passengerCount != null && req.passengerCount > 0) ? req.passengerCount : 1,
            Status__c = 'Requested'
        );

        insert as user tr;

        Transport_Request__c createdTR = [
            SELECT Id, Name, Status__c, Assigned_Driver__r.Name, Assigned_Vehicle__r.Name
            FROM Transport_Request__c
            WHERE Id = :tr.Id
            WITH USER_MODE
        ];

        res.isSuccess = true;
        res.recordId = createdTR.Id;
        if (createdTR.Status__c == 'Assigned' && createdTR.Assigned_Driver__r != null) {
            res.responseMessage = 'Transport booked successfully! Booking Ref: ' + createdTR.Name + 
                                  '. Assigned Driver: ' + createdTR.Assigned_Driver__r.Name + 
                                  ' with Vehicle: ' + createdTR.Assigned_Vehicle__r.Name + '.';
        } else {
            res.responseMessage = 'Transport request logged with Ref: ' + createdTR.Name + 
                                  '. Dispatch team is reviewing driver availability.';
        }
    }

    private static void handleQueryAttractions(TouristServiceRequest req, TouristServiceResult res) {
        List<Tourism_Attraction__c> attractions = [
            SELECT Id, Name, Category__c, Entry_Fee__c, Opening_Hours__c, Tourism_Destination__r.Name
            FROM Tourism_Attraction__c
            WHERE Is_Active__c = true
            WITH USER_MODE
            ORDER BY Name ASC
            LIMIT 5
        ];

        res.isSuccess = true;
        res.availableCount = attractions.size();
        if (attractions.isEmpty()) {
            res.responseMessage = 'No active attractions currently found in the system.';
        } else {
            List<String> names = new List<String>();
            for (Tourism_Attraction__c att : attractions) {
                names.add(att.Name + ' (' + att.Category__c + ', Fee: ₹' + att.Entry_Fee__c + ')');
            }
            res.responseMessage = 'Top City Attractions: ' + String.join(names, '; ');
        }
    }
}
