// Part 1: Destinations, Attractions, Hotels, Rooms
System.debug('--- Seeding Part 1: Catalogs ---');

// Destinations
Map<String, Tourism_Destination__c> destMap = new Map<String, Tourism_Destination__c>();
for (Tourism_Destination__c d : [SELECT Id, Name FROM Tourism_Destination__c]) {
    destMap.put(d.Name, d);
}
List<Tourism_Destination__c> dests = new List<Tourism_Destination__c>();
if (!destMap.containsKey('Hyderabad')) {
    dests.add(new Tourism_Destination__c(Name='Hyderabad', State__c='Telangana', Best_Season__c='Winter', Is_Active__c=true, Description__c='The City of Pearls, Nizami palaces, and tech corridors.'));
}
if (!destMap.containsKey('Jaipur')) {
    dests.add(new Tourism_Destination__c(Name='Jaipur', State__c='Rajasthan', Best_Season__c='Winter', Is_Active__c=true, Description__c='The Pink City, famed for UNESCO hill forts and palaces.'));
}
if (!destMap.containsKey('Goa')) {
    dests.add(new Tourism_Destination__c(Name='Goa', State__c='Goa', Best_Season__c='Winter', Is_Active__c=true, Description__c='Pristine coastal haven blending Portuguese heritage and beaches.'));
}
if (!destMap.containsKey('Bengaluru')) {
    dests.add(new Tourism_Destination__c(Name='Bengaluru', State__c='Karnataka', Best_Season__c='All Year', Is_Active__c=true, Description__c='Silicon Valley of India with botanical gardens and pleasant weather.'));
}
if (!dests.isEmpty()) {
    insert dests;
    for (Tourism_Destination__c d : dests) destMap.put(d.Name, d);
}

// Attractions
Map<String, Tourism_Attraction__c> attrMap = new Map<String, Tourism_Attraction__c>();
for (Tourism_Attraction__c a : [SELECT Id, Name FROM Tourism_Attraction__c]) {
    attrMap.put(a.Name, a);
}
List<Tourism_Attraction__c> attrs = new List<Tourism_Attraction__c>();
if (destMap.containsKey('Hyderabad')) {
    Id hId = destMap.get('Hyderabad').Id;
    if (!attrMap.containsKey('Charminar Heritage Monument')) {
        attrs.add(new Tourism_Attraction__c(Name='Charminar Heritage Monument', Tourism_Destination__c=hId, Category__c='Historical', Entry_Fee__c=100, Opening_Hours__c='09:00 AM - 05:30 PM', Is_Active__c=true, Description__c='1591 CE architectural landmark with four grand minarets.'));
    }
    if (!attrMap.containsKey('Golconda Fort & Sound Show')) {
        attrs.add(new Tourism_Attraction__c(Name='Golconda Fort & Sound Show', Tourism_Destination__c=hId, Category__c='Historical', Entry_Fee__c=250, Opening_Hours__c='09:00 AM - 06:00 PM', Is_Active__c=true, Description__c='Massive acoustic fortress and diamond trading hub.'));
    }
    if (!attrMap.containsKey('Ramoji Film City Wonderland')) {
        attrs.add(new Tourism_Attraction__c(Name='Ramoji Film City Wonderland', Tourism_Destination__c=hId, Category__c='Entertainment', Entry_Fee__c=1500, Opening_Hours__c='09:00 AM - 08:00 PM', Is_Active__c=true, Description__c='World largest integrated film theme park studio.'));
    }
}
if (destMap.containsKey('Jaipur')) {
    Id jId = destMap.get('Jaipur').Id;
    if (!attrMap.containsKey('Amber Fort & Palace')) {
        attrs.add(new Tourism_Attraction__c(Name='Amber Fort & Palace', Tourism_Destination__c=jId, Category__c='Historical', Entry_Fee__c=500, Opening_Hours__c='08:00 AM - 06:00 PM', Is_Active__c=true, Description__c='Opulent Rajput hilltop palace and Sheesh Mahal mirror hall.'));
    }
    if (!attrMap.containsKey('Hawa Mahal Breeze Palace')) {
        attrs.add(new Tourism_Attraction__c(Name='Hawa Mahal Breeze Palace', Tourism_Destination__c=jId, Category__c='Historical', Entry_Fee__c=200, Opening_Hours__c='09:00 AM - 05:00 PM', Is_Active__c=true, Description__c='Iconic pink sandstone facade with 953 ornate windows.'));
    }
}
if (destMap.containsKey('Goa')) {
    Id gId = destMap.get('Goa').Id;
    if (!attrMap.containsKey('Dudhsagar Waterfalls Eco Safari')) {
        attrs.add(new Tourism_Attraction__c(Name='Dudhsagar Waterfalls Eco Safari', Tourism_Destination__c=gId, Category__c='Adventure', Entry_Fee__c=750, Opening_Hours__c='06:00 AM - 04:00 PM', Is_Active__c=true, Description__c='Four-tiered cascading 310m jungle waterfall safari.'));
    }
    if (!attrMap.containsKey('Basilica of Bom Jesus Heritage')) {
        attrs.add(new Tourism_Attraction__c(Name='Basilica of Bom Jesus Heritage', Tourism_Destination__c=gId, Category__c='Cultural', Entry_Fee__c=50, Opening_Hours__c='09:00 AM - 06:30 PM', Is_Active__c=true, Description__c='16th century UNESCO Baroque church with sacred relics.'));
    }
}
if (destMap.containsKey('Bengaluru')) {
    Id bId = destMap.get('Bengaluru').Id;
    if (!attrMap.containsKey('Lalbagh Botanical Gardens')) {
        attrs.add(new Tourism_Attraction__c(Name='Lalbagh Botanical Gardens', Tourism_Destination__c=bId, Category__c='Nature', Entry_Fee__c=50, Opening_Hours__c='06:00 AM - 07:00 PM', Is_Active__c=true, Description__c='240-acre botanical paradise with rare tropical flora and glass house.'));
    }
    if (!attrMap.containsKey('Bangalore Royal Palace')) {
        attrs.add(new Tourism_Attraction__c(Name='Bangalore Royal Palace', Tourism_Destination__c=bId, Category__c='Historical', Entry_Fee__c=450, Opening_Hours__c='10:00 AM - 05:30 PM', Is_Active__c=true, Description__c='Tudor-style royal estate of the Wadiyar dynasty.'));
    }
}
if (!attrs.isEmpty()) {
    insert attrs;
}

// Hotels
Map<String, Hotel__c> hotelMap = new Map<String, Hotel__c>();
for (Hotel__c h : [SELECT Id, Name FROM Hotel__c]) {
    hotelMap.put(h.Name, h);
}
List<Hotel__c> hotels = new List<Hotel__c>();
if (!hotelMap.containsKey('Taj Falaknuma Palace')) {
    hotels.add(new Hotel__c(Name='Taj Falaknuma Palace', Star_Rating__c='5 Star', Location__c='Engine Bowli, Falaknuma, Hyderabad', Phone__c='+91 40 6629 8585', Email__c='falaknuma.palace@tajhotels.com', Is_Active__c=true, Description__c='Restored 1893 royal palace standing 2,000 feet above Hyderabad.'));
}
if (!hotelMap.containsKey('The Rambagh Palace Jaipur')) {
    hotels.add(new Hotel__c(Name='The Rambagh Palace Jaipur', Star_Rating__c='5 Star', Location__c='Bhawani Singh Road, Jaipur, Rajasthan', Phone__c='+91 141 2211 919', Email__c='rambagh.jaipur@tajhotels.com', Is_Active__c=true, Description__c='Former Maharaja residence and premier luxury palace hotel.'));
}
if (!hotelMap.containsKey('The Leela Palace Bengaluru')) {
    hotels.add(new Hotel__c(Name='The Leela Palace Bengaluru', Star_Rating__c='5 Star', Location__c='Old Airport Road, Kodihalli, Bengaluru', Phone__c='+91 80 2521 1234', Email__c='reservations.blr@theleela.com', Is_Active__c=true, Description__c='Grand palace hotel surrounded by seven acres of landscaped gardens.'));
}
if (!hotelMap.containsKey('W Goa Coastal Retreat')) {
    hotels.add(new Hotel__c(Name='W Goa Coastal Retreat', Star_Rating__c='5 Star', Location__c='Vagator Beach, Bardez, North Goa', Phone__c='+91 832 671 8888', Email__c='whotels.goa@marriott.com', Is_Active__c=true, Description__c='Beachfront luxury resort overlooking Vagator cliffs and waters.'));
}
if (!hotelMap.containsKey('Trident Hotel Hyderabad')) {
    hotels.add(new Hotel__c(Name='Trident Hotel Hyderabad', Star_Rating__c='5 Star', Location__c='Hitec City, Near Cyber Towers, Hyderabad', Phone__c='+91 40 6623 2323', Email__c='contact@tridenthyderabad.com', Is_Active__c=true, Description__c='Contemporary five-star hospitality in Cyberabad.'));
}
if (!hotels.isEmpty()) {
    insert hotels;
    for (Hotel__c h : hotels) hotelMap.put(h.Name, h);
}

// Rooms
Map<String, Room__c> roomMap = new Map<String, Room__c>();
for (Room__c r : [SELECT Id, Name FROM Room__c]) {
    roomMap.put(r.Name, r);
}
List<Room__c> rooms = new List<Room__c>();
for (String hName : hotelMap.keySet()) {
    Id hId = hotelMap.get(hName).Id;
    String pfx = hName.substring(0, 3).toUpperCase();
    String r1 = pfx + '-101 (Deluxe)';
    String r2 = pfx + '-201 (Suite)';
    String r3 = pfx + '-301 (Family)';
    String r4 = pfx + '-401 (Standard)';
    if (!roomMap.containsKey(r1)) rooms.add(new Room__c(Name=r1, Hotel__c=hId, Room_Type__c='Deluxe', Floor__c=1, Price_Per_Night__c=8500, Max_Guests__c=2, Is_Available__c=true));
    if (!roomMap.containsKey(r2)) rooms.add(new Room__c(Name=r2, Hotel__c=hId, Room_Type__c='Suite', Floor__c=2, Price_Per_Night__c=18000, Max_Guests__c=3, Is_Available__c=true));
    if (!roomMap.containsKey(r3)) rooms.add(new Room__c(Name=r3, Hotel__c=hId, Room_Type__c='Family', Floor__c=3, Price_Per_Night__c=24000, Max_Guests__c=4, Is_Available__c=true));
    if (!roomMap.containsKey(r4)) rooms.add(new Room__c(Name=r4, Hotel__c=hId, Room_Type__c='Standard', Floor__c=4, Price_Per_Night__c=5500, Max_Guests__c=2, Is_Available__c=true));
}
if (!rooms.isEmpty()) {
    insert rooms;
}
System.debug('Part 1 completed! Destinations, Attractions, Hotels, Rooms seeded.');
