// Live Agentforce Conversational Reasoning Test Harness
List<AgentforceReasoningService.AgentQueryRequest> inquiries = new List<AgentforceReasoningService.AgentQueryRequest>();

// Turn 1: Tourist asking about city sights (Tourism Concierge)
AgentforceReasoningService.AgentQueryRequest turn1 = new AgentforceReasoningService.AgentQueryRequest();
turn1.userPrompt = 'Hi! What are the best historical attractions and monuments to visit in the city?';
inquiries.add(turn1);

// Turn 2: Tourist booking a hotel room (Hotel Booking)
AgentforceReasoningService.AgentQueryRequest turn2 = new AgentforceReasoningService.AgentQueryRequest();
turn2.userPrompt = 'Can I book a suite at Grand Palace Hotel for 4 days starting tomorrow?';
turn2.checkInDate = Date.today().addDays(1);
turn2.checkOutDate = Date.today().addDays(5);
inquiries.add(turn2);

// Turn 3: Guardrail Check - Invalid checkout before checkin
AgentforceReasoningService.AgentQueryRequest turn3 = new AgentforceReasoningService.AgentQueryRequest();
turn3.userPrompt = 'I need a room from 10 days ahead to 5 days ahead.';
turn3.checkInDate = Date.today().addDays(10);
turn3.checkOutDate = Date.today().addDays(5);
inquiries.add(turn3);

// Turn 4: Large group ride request (Transport Dispatch + Capacity Guardrail)
AgentforceReasoningService.AgentQueryRequest turn4 = new AgentforceReasoningService.AgentQueryRequest();
turn4.userPrompt = 'We need a cab for our family of 6 from Rajiv Gandhi International Airport to Grand Palace Hotel.';
turn4.passengerCount = 6;
turn4.pickupLocation = 'Airport Terminal 1';
turn4.dropLocation = 'Grand Palace Hotel';
turn4.touristEmail = 'arjun.test@smartcity.org';
inquiries.add(turn4);

List<AgentforceReasoningService.AgentQueryResponse> responses = AgentforceReasoningService.reasonAndExecute(inquiries);

System.debug('=================== AGENTFORCE REASONING SIMULATION RESULTS ===================');
for (Integer i = 0; i < responses.size(); i++) {
    AgentforceReasoningService.AgentQueryResponse r = responses[i];
    System.debug('------------------------------------------------------------------------');
    System.debug('TURN #' + (i + 1) + ' USER PROMPT: ' + inquiries[i].userPrompt);
    System.debug('MATCHED TOPIC: ' + r.matchedTopic);
    System.debug('ACTION EXECUTED: ' + r.actionExecuted + ' (Record ID: ' + r.recordId + ')');
    System.debug('CONFIDENCE SCORE: ' + r.confidenceScore + '%');
    System.debug('GUARDRAIL STATUS: ' + (r.guardrailTriggered ? 'TRIGGERED (' + r.guardrailMessage + ')' : 'CLEAR (' + r.guardrailMessage + ')'));
    System.debug('AGENTFORCE RESPONSE: ' + r.agentResponse);
}
System.debug('================================================================================');
