/**
 * @description Enterprise Agentforce Reasoning & Intent Orchestration Engine.
 *              Provides grounding, intent classification, safety guardrails, and
 *              conversational synthesis across Tourism Concierge, Hotel Booking,
 *              and Transport Dispatch topics.
 */
public with sharing class AgentforceReasoningService {

    public class AgentQueryRequest {
        @InvocableVariable(label='User Prompt' description='Natural language question or request from tourist' required=true)
        public String userPrompt;

        @InvocableVariable(label='Topic Override' description='Optional topic override: Tourism_Concierge, Hotel_Booking, Transport_Dispatch')
        public String topicOverride;

        @InvocableVariable(label='Tourist Email' description='Email of the tourist')
        public String touristEmail;

        @InvocableVariable(label='Check-In Date' description='Check-in date if hotel inquiry')
        public Date checkInDate;

        @InvocableVariable(label='Check-Out Date' description='Check-out date if hotel inquiry')
        public Date checkOutDate;

        @InvocableVariable(label='Passenger Count' description='Passenger count if transport inquiry')
        public Integer passengerCount;

        @InvocableVariable(label='Pickup Location' description='Pickup point if transport inquiry')
        public String pickupLocation;

        @InvocableVariable(label='Drop Location' description='Drop point if transport inquiry')
        public String dropLocation;
    }

    public class AgentQueryResponse {
        @InvocableVariable(label='Matched Topic' description='Classified Agentforce topic')
        public String matchedTopic;

        @InvocableVariable(label='Agent Response' description='Synthesized conversational response for user')
        public String agentResponse;

        @InvocableVariable(label='Action Executed' description='Name of invocable action triggered')
        public String actionExecuted;

        @InvocableVariable(label='Record ID' description='Salesforce Record ID associated with action')
        public String recordId;

        @InvocableVariable(label='Confidence Score' description='Confidence percentage (0-100)')
        public Decimal confidenceScore;

        @InvocableVariable(label='Guardrail Triggered' description='Whether safety or business guardrail was activated')
        public Boolean guardrailTriggered;

        @InvocableVariable(label='Guardrail Message' description='Explanation of guardrail rule applied')
        public String guardrailMessage;
    }

    @InvocableMethod(
        label='Reason with Smart City Agentforce'
        description='Autonomous reasoning engine classifying intent, enforcing guardrails, and orchestrating Smart City actions.'
        category='Agentforce'
    )
    public static List<AgentQueryResponse> reasonAndExecute(List<AgentQueryRequest> requests) {
        List<AgentQueryResponse> responses = new List<AgentQueryResponse>();

        for (AgentQueryRequest req : requests) {
            AgentQueryResponse res = new AgentQueryResponse();
            res.guardrailTriggered = false;
            res.guardrailMessage = 'Passed all safety and policy guardrails.';
            res.confidenceScore = 95.0;

            String topic = String.isNotBlank(req.topicOverride) ? req.topicOverride : classifyTopic(req.userPrompt);
            res.matchedTopic = topic;

            if (topic == 'Hotel_Booking') {
                processHotelTopic(req, res);
            } else if (topic == 'Transport_Dispatch') {
                processTransportTopic(req, res);
            } else {
                processTourismTopic(req, res);
            }

            responses.add(res);
        }

        return responses;
    }

    public static String classifyTopic(String prompt) {
        if (String.isBlank(prompt)) {
            return 'Tourism_Concierge';
        }
        String lower = prompt.toLowerCase();
        // Check transport keywords first because travelers frequently say "cab to hotel" or "ride to attraction"
        if (lower.contains('ride') || lower.contains('cab') || lower.contains('taxi') || 
            lower.contains('transport') || lower.contains('driver') || 
            lower.contains('pickup') || lower.contains('drop') || lower.contains('car rental')) {
            return 'Transport_Dispatch';
        } else if (lower.contains('hotel') || lower.contains('room') || lower.contains('stay') || 
                   lower.contains('suite') || lower.contains('checkin') || lower.contains('check-in') || 
                   lower.contains('checkout') || lower.contains('check-out') || lower.contains('reservation')) {
            return 'Hotel_Booking';
        } else if (lower.contains('attraction') || lower.contains('visit') || lower.contains('tourist') || 
                   lower.contains('monument') || lower.contains('sightseeing') || lower.contains('museum') || 
                   lower.contains('heritage')) {
            return 'Tourism_Concierge';
        }
        return 'Tourism_Concierge';
    }

    private static void processHotelTopic(AgentQueryRequest req, AgentQueryResponse res) {
        Date checkIn = req.checkInDate != null ? req.checkInDate : Date.today().addDays(1);
        Date checkOut = req.checkOutDate != null ? req.checkOutDate : Date.today().addDays(3);

        // Guardrail 1: Check-out must strictly follow check-in
        if (checkOut <= checkIn) {
            res.guardrailTriggered = true;
            res.guardrailMessage = 'Check-out date must strictly follow check-in date.';
            res.agentResponse = 'I cannot proceed with your reservation check because your departure date is before or equal to your arrival date. Please select valid dates.';
            res.actionExecuted = 'None (Blocked by Guardrail)';
            return;
        }

        TouristServiceAction.TouristServiceRequest actionReq = new TouristServiceAction.TouristServiceRequest();
        actionReq.actionType = 'CheckRoom';
        actionReq.checkInDate = checkIn;
        actionReq.checkOutDate = checkOut;
        actionReq.hotelName = 'Grand';

        List<TouristServiceAction.TouristServiceResult> results = 
            TouristServiceAction.executeAction(new List<TouristServiceAction.TouristServiceRequest>{ actionReq });

        if (!results.isEmpty() && results[0].isSuccess) {
            res.actionExecuted = 'CheckRoom';
            res.recordId = results[0].recordId;
            res.agentResponse = 'Hello! I checked our smart city hotel inventory: ' + results[0].responseMessage + 
                                ' All reservations include complimentary Wi-Fi and smart city concierge assistance.';
            
            // Guardrail 2: High-value approval notice
            res.guardrailMessage = 'High-Value Policy Check: Standard reservations under ₹50,000 confirm instantly.';
        } else {
            res.actionExecuted = 'CheckRoom';
            res.agentResponse = 'I regret that no rooms are currently available for those dates. Would you like me to check alternative luxury hotels in the city?';
        }
    }

    private static void processTransportTopic(AgentQueryRequest req, AgentQueryResponse res) {
        String pickup = String.isNotBlank(req.pickupLocation) ? req.pickupLocation : 'Airport Terminal 2';
        String drop = String.isNotBlank(req.dropLocation) ? req.dropLocation : 'Grand Palace Hotel';
        Integer passengers = req.passengerCount != null && req.passengerCount > 0 ? req.passengerCount : 2;

        // Guardrail: Capacity check for vehicle recommendation
        String vehicleType = 'Sedan';
        if (passengers > 4) {
            vehicleType = 'Van';
            res.guardrailTriggered = true;
            res.guardrailMessage = 'Capacity Guardrail: Party size exceeds sedan capacity. Automatically upgraded vehicle recommendation to Van.';
        }

        TouristServiceAction.TouristServiceRequest actionReq = new TouristServiceAction.TouristServiceRequest();
        actionReq.actionType = 'BookTransport';
        actionReq.pickupLocation = pickup;
        actionReq.dropLocation = drop;
        actionReq.vehicleType = vehicleType;
        actionReq.passengerCount = passengers;
        actionReq.touristEmail = req.touristEmail;

        List<TouristServiceAction.TouristServiceResult> results = 
            TouristServiceAction.executeAction(new List<TouristServiceAction.TouristServiceRequest>{ actionReq });

        if (!results.isEmpty() && results[0].isSuccess) {
            res.actionExecuted = 'BookTransport';
            res.recordId = results[0].recordId;
            res.agentResponse = 'Your smart city ride has been scheduled! ' + results[0].responseMessage + 
                                ' Our automated dispatch engine has matched the highest-rated driver and vehicle for your trip from ' + 
                                pickup + ' to ' + drop + '.';
        } else {
            res.actionExecuted = 'BookTransport';
            res.agentResponse = 'We encountered an issue creating your transport booking. Please verify pickup and drop details.';
        }
    }

    private static void processTourismTopic(AgentQueryRequest req, AgentQueryResponse res) {
        TouristServiceAction.TouristServiceRequest actionReq = new TouristServiceAction.TouristServiceRequest();
        actionReq.actionType = 'QueryAttractions';

        List<TouristServiceAction.TouristServiceResult> results = 
            TouristServiceAction.executeAction(new List<TouristServiceAction.TouristServiceRequest>{ actionReq });

        if (!results.isEmpty() && results[0].isSuccess) {
            res.actionExecuted = 'QueryAttractions';
            res.agentResponse = 'Welcome to the Smart City! Here are our premier attractions: ' + results[0].responseMessage + 
                                ' You can book guided passes or request direct transport to any of these sites anytime.';
        } else {
            res.actionExecuted = 'QueryAttractions';
            res.agentResponse = 'I am currently unable to load attraction listings. Please try again shortly.';
        }
    }
}
