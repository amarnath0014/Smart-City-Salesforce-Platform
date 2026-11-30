// Comprehensive Smart City Platform Data Seeder
// Safe, idempotent, respects triggers and validation rules

System.debug('Starting Comprehensive Smart City Data Seeding...');

// ==========================================
// 1. TOURISM DESTINATIONS
// ==========================================
Map<String, Tourism_Destination__c> destMap = new Map<String, Tourism_Destination__c>();
for (Tourism_Destination__c d : [SELECT Id, Name FROM Tourism_Destination__c]) {
    destMap.put(d.Name, d);
}

List<Tourism_Destination__c> destToInsert = new List<Tourism_Destination__c>();
if (!destMap.containsKey('Hyderabad')) {
    destToInsert.add(new Tourism_Destination__c(
        Name = 'Hyderabad',
        State__c = 'Telangana',
        Best_Season__c = 'Winter',
        Is_Active__c = true,
        Description__c = 'The City of Pearls, famous for its historic Charminar, Golconda Fort, Nizami cuisine, and thriving technology hubs.'
    ));
}
if (!destMap.containsKey('Jaipur')) {
    destToInsert.add(new Tourism_Destination__c(
        Name = 'Jaipur',
        State__c = 'Rajasthan',
        Best_Season__c = 'Winter',
        Is_Active__c = true,
        Description__c = 'The Pink City, famed for UNESCO World Heritage hill forts, majestic Hawa Mahal, opulent royal palaces, and vibrant bazaars.'
    ));
}
if (!destMap.containsKey('Goa')) {
    destToInsert.add(new Tourism_Destination__c(
        Name = 'Goa',
        State__c = 'Goa',
        Best_Season__c = 'Winter',
        Is_Active__c = true,
        Description__c = 'India premier coastal destination blending Portuguese heritage churches, sun-kissed beaches, and world-class hospitality.'
    ));
}
if (!destMap.containsKey('Bengaluru')) {
    destToInsert.add(new Tourism_Destination__c(
        Name = 'Bengaluru',
        State__c = 'Karnataka',
        Best_Season__c = 'All Year',
        Is_Active__c = true,
        Description__c = 'The Garden City and Silicon Valley of India, known for pleasant climate, Lalbagh botanical gardens, and modern transit.'
    ));
}

if (!destToInsert.isEmpty()) {
    insert destToInsert;
    for (Tourism_Destination__c d : destToInsert) {
        destMap.put(d.Name, d);
    }
}
System.debug('Destinations ready: ' + destMap.size());

// ==========================================
// 2. TOURISM ATTRACTIONS
// ==========================================
Map<String, Tourism_Attraction__c> attrMap = new Map<String, Tourism_Attraction__c>();
for (Tourism_Attraction__c a : [SELECT Id, Name FROM Tourism_Attraction__c]) {
    attrMap.put(a.Name, a);
}

List<Tourism_Attraction__c> attrToInsert = new List<Tourism_Attraction__c>();

// Hyderabad Attractions
if (destMap.containsKey('Hyderabad')) {
    Id hydId = destMap.get('Hyderabad').Id;
    if (!attrMap.containsKey('Charminar Heritage Monument')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Charminar Heritage Monument',
            Tourism_Destination__c = hydId,
            Category__c = 'Historical',
            Entry_Fee__c = 100,
            Opening_Hours__c = '09:00 AM - 05:30 PM',
            Is_Active__c = true,
            Description__c = 'Global icon of Hyderabad built in 1591 CE, featuring four grand minarets and panoramic views of the historic old city.'
        ));
    }
    if (!attrMap.containsKey('Golconda Fort & Sound Show')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Golconda Fort & Sound Show',
            Tourism_Destination__c = hydId,
            Category__c = 'Historical',
            Entry_Fee__c = 250,
            Opening_Hours__c = '09:00 AM - 06:00 PM',
            Is_Active__c = true,
            Description__c = 'Massive acoustic fortress known for the legendary Koh-i-Noor diamond trade and dramatic evening light & sound spectacle.'
        ));
    }
    if (!attrMap.containsKey('Ramoji Film City Wonderland')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Ramoji Film City Wonderland',
            Tourism_Destination__c = hydId,
            Category__c = 'Entertainment',
            Entry_Fee__c = 1500,
            Opening_Hours__c = '09:00 AM - 08:00 PM',
            Is_Active__c = true,
            Description__c = 'World largest integrated film studio complex offering themed sets, adventure parks, live stunts, and family entertainment.'
        ));
    }
}

// Jaipur Attractions
if (destMap.containsKey('Jaipur')) {
    Id jprId = destMap.get('Jaipur').Id;
    if (!attrMap.containsKey('Amber Fort & Palace')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Amber Fort & Palace',
            Tourism_Destination__c = jprId,
            Category__c = 'Historical',
            Entry_Fee__c = 500,
            Opening_Hours__c = '08:00 AM - 06:00 PM',
            Is_Active__c = true,
            Description__c = 'Hilltop Rajput fortress overlooking Maota Lake, famous for intricate Sheesh Mahal (Mirror Palace) and artistic marble architecture.'
        ));
    }
    if (!attrMap.containsKey('Hawa Mahal - Palace of Breeze')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Hawa Mahal - Palace of Breeze',
            Tourism_Destination__c = jprId,
            Category__c = 'Historical',
            Entry_Fee__c = 200,
            Opening_Hours__c = '09:00 AM - 05:00 PM',
            Is_Active__c = true,
            Description__c = 'Stunning five-story pink sandstone honeycomb facade with 953 jharokhas (casements) designed for royal ladies to view street festivals.'
        ));
    }
    if (!attrMap.containsKey('Jantar Mantar Royal Observatory')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Jantar Mantar Royal Observatory',
            Tourism_Destination__c = jprId,
            Category__c = 'Historical',
            Entry_Fee__c = 200,
            Opening_Hours__c = '09:00 AM - 05:00 PM',
            Is_Active__c = true,
            Description__c = 'UNESCO World Heritage collection of nineteen architectural astronomical instruments built by Rajput King Sawai Jai Singh II.'
        ));
    }
}

// Goa Attractions
if (destMap.containsKey('Goa')) {
    Id goaId = destMap.get('Goa').Id;
    if (!attrMap.containsKey('Dudhsagar Waterfalls Eco Safari')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Dudhsagar Waterfalls Eco Safari',
            Tourism_Destination__c = goaId,
            Category__c = 'Adventure',
            Entry_Fee__c = 750,
            Opening_Hours__c = '06:00 AM - 04:00 PM',
            Is_Active__c = true,
            Description__c = 'Four-tiered cascading waterfall towering 310m amidst lush Western Ghats jungles, accessible via guided 4x4 jungle jeep safari.'
        ));
    }
    if (!attrMap.containsKey('Basilica of Bom Jesus Heritage')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Basilica of Bom Jesus Heritage',
            Tourism_Destination__c = goaId,
            Category__c = 'Cultural',
            Entry_Fee__c = 50,
            Opening_Hours__c = '09:00 AM - 06:30 PM',
            Is_Active__c = true,
            Description__c = '16th century UNESCO Baroque church holding the mortal remains of St. Francis Xavier, a masterpiece of Portuguese architecture.'
        ));
    }
}

// Bengaluru Attractions
if (destMap.containsKey('Bengaluru')) {
    Id blrId = destMap.get('Bengaluru').Id;
    if (!attrMap.containsKey('Lalbagh Botanical Gardens')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Lalbagh Botanical Gardens',
            Tourism_Destination__c = blrId,
            Category__c = 'Nature',
            Entry_Fee__c = 50,
            Opening_Hours__c = '06:00 AM - 07:00 PM',
            Is_Active__c = true,
            Description__c = 'Historic 240-acre botanical haven founded by Hyder Ali, housing India largest collection of tropical plants and a London Crystal Palace-inspired glass house.'
        ));
    }
    if (!attrMap.containsKey('Bangalore Royal Palace')) {
        attrToInsert.add(new Tourism_Attraction__c(
            Name = 'Bangalore Royal Palace',
            Tourism_Destination__c = blrId,
            Category__c = 'Historical',
            Entry_Fee__c = 450,
            Opening_Hours__c = '10:00 AM - 05:30 PM',
            Is_Active__c = true,
            Description__c = 'Tudor-style royal estate with fortified towers, wood carvings, and ornate ballroom reflecting the heritage of the Wadiyar dynasty.'
        ));
    }
}

if (!attrToInsert.isEmpty()) {
    insert attrToInsert;
    for (Tourism_Attraction__c a : attrToInsert) {
        attrMap.put(a.Name, a);
    }
}
System.debug('Attractions ready: ' + attrMap.size());

// ==========================================
// 3. HOTELS
// ==========================================
Map<String, Hotel__c> hotelMap = new Map<String, Hotel__c>();
for (Hotel__c h : [SELECT Id, Name FROM Hotel__c]) {
    hotelMap.put(h.Name, h);
}

List<Hotel__c> hotelsToInsert = new List<Hotel__c>();
if (!hotelMap.containsKey('Taj Falaknuma Palace')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'Taj Falaknuma Palace',
        Star_Rating__c = '5 Star',
        Location__c = 'Engine Bowli, Falaknuma, Hyderabad',
        Phone__c = '+91 40 6629 8585',
        Email__c = 'falaknuma.palace@tajhotels.com',
        Is_Active__c = true,
        Description__c = 'A restored 1893 royal residence standing 2,000 feet above Hyderabad, featuring Italian marble staircases and jade collections.'
    ));
}
if (!hotelMap.containsKey('ITC Kohenur Luxury Collection')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'ITC Kohenur Luxury Collection',
        Star_Rating__c = '5 Star',
        Location__c = 'HITEC City, Madhapur, Hyderabad',
        Phone__c = '+91 40 6766 0101',
        Email__c = 'reservations@itckohenur.com',
        Is_Active__c = true,
        Description__c = 'Ultra-modern luxury eco-hotel overlooking Durgam Cheruvu lake, celebrated for sustainable luxury and state-of-the-art amenities.'
    ));
}
if (!hotelMap.containsKey('The Rambagh Palace Jaipur')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'The Rambagh Palace Jaipur',
        Star_Rating__c = '5 Star',
        Location__c = 'Bhawani Singh Road, Jaipur, Rajasthan',
        Phone__c = '+91 141 2211 919',
        Email__c = 'rambagh.jaipur@tajhotels.com',
        Is_Active__c = true,
        Description__c = 'Former residence of the Maharaja of Jaipur, ranked consistently among the finest luxury palace hotels in the world.'
    ));
}
if (!hotelMap.containsKey('The Leela Palace Bengaluru')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'The Leela Palace Bengaluru',
        Star_Rating__c = '5 Star',
        Location__c = 'Old Airport Road, Kodihalli, Bengaluru',
        Phone__c = '+91 80 2521 1234',
        Email__c = 'reservations.blr@theleela.com',
        Is_Active__c = true,
        Description__c = 'Modern palace hotel influenced by Vijayanagara architectural grandeur, surrounded by seven acres of lush landscaped gardens.'
    ));
}
if (!hotelMap.containsKey('W Goa Coastal Retreat')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'W Goa Coastal Retreat',
        Star_Rating__c = '5 Star',
        Location__c = 'Vagator Beach, Bardez, North Goa',
        Phone__c = '+91 832 671 8888',
        Email__c = 'whotels.goa@marriott.com',
        Is_Active__c = true,
        Description__c = 'Vibrant beachfront resort on the dramatic cliffs of Vagator Beach, offering private chalets, infinity pools, and sunset lounges.'
    ));
}
if (!hotelMap.containsKey('Trident Hotel Hyderabad')) {
    hotelsToInsert.add(new Hotel__c(
        Name = 'Trident Hotel Hyderabad',
        Star_Rating__c = '5 Star',
        Location__c = 'Hitec City, Near Cyber Towers, Hyderabad',
        Phone__c = '+91 40 6623 2323',
        Email__c = 'contact@tridenthyderabad.com',
        Is_Active__c = true,
        Description__c = 'Sophisticated business and leisure destination in Hyderabad technology hub with award-winning dining and wellness spas.'
    ));
}

if (!hotelsToInsert.isEmpty()) {
    insert hotelsToInsert;
    for (Hotel__c h : hotelsToInsert) {
        hotelMap.put(h.Name, h);
    }
}
System.debug('Hotels ready: ' + hotelMap.size());

// ==========================================
// 4. ROOMS
// ==========================================
Map<String, Room__c> roomMap = new Map<String, Room__c>();
for (Room__c r : [SELECT Id, Name, Hotel__c FROM Room__c]) {
    roomMap.put(r.Name, r);
}

List<Room__c> roomsToInsert = new List<Room__c>();

// Helper room generator
for (String hName : hotelMap.keySet()) {
    Hotel__c h = hotelMap.get(hName);
    String prefix = hName.substring(0, 3).toUpperCase();
    
    // Deluxe Room
    String r1 = prefix + '-101 (Deluxe)';
    if (!roomMap.containsKey(r1)) {
        roomsToInsert.add(new Room__c(
            Name = r1,
            Hotel__c = h.Id,
            Room_Type__c = 'Deluxe',
            Floor__c = 1,
            Price_Per_Night__c = 8500,
            Max_Guests__c = 2,
            Is_Available__c = true
        ));
    }
    // Executive Suite
    String r2 = prefix + '-201 (Suite)';
    if (!roomMap.containsKey(r2)) {
        roomsToInsert.add(new Room__c(
            Name = r2,
            Hotel__c = h.Id,
            Room_Type__c = 'Suite',
            Floor__c = 2,
            Price_Per_Night__c = 18000,
            Max_Guests__c = 3,
            Is_Available__c = true
        ));
    }
    // Family Suite
    String r3 = prefix + '-301 (Family)';
    if (!roomMap.containsKey(r3)) {
        roomsToInsert.add(new Room__c(
            Name = r3,
            Hotel__c = h.Id,
            Room_Type__c = 'Family',
            Floor__c = 3,
            Price_Per_Night__c = 24000,
            Max_Guests__c = 4,
            Is_Available__c = true
        ));
    }
    // Presidential Standard
    String r4 = prefix + '-401 (Standard)';
    if (!roomMap.containsKey(r4)) {
        roomsToInsert.add(new Room__c(
            Name = r4,
            Hotel__c = h.Id,
            Room_Type__c = 'Standard',
            Floor__c = 4,
            Price_Per_Night__c = 5500,
            Max_Guests__c = 2,
            Is_Available__c = true
        ));
    }
}

if (!roomsToInsert.isEmpty()) {
    insert roomsToInsert;
    for (Room__c r : roomsToInsert) {
        roomMap.put(r.Name, r);
    }
}
System.debug('Rooms ready: ' + roomMap.size());

// ==========================================
// 5. RESTAURANTS
// ==========================================
Map<String, Restaurant__c> restMap = new Map<String, Restaurant__c>();
for (Restaurant__c r : [SELECT Id, Name FROM Restaurant__c]) {
    restMap.put(r.Name, r);
}

List<Restaurant__c> restToInsert = new List<Restaurant__c>();
if (!restMap.containsKey('Bawarchi Royal Biryani House')) {
    restToInsert.add(new Restaurant__c(
        Name = 'Bawarchi Royal Biryani House',
        Cuisine_Type__c = 'Indian',
        Price_Range__c = 'Mid-Range',
        Location__c = 'RTC X Roads, Musheerabad, Hyderabad',
        Phone__c = '+91 40 2760 0303',
        Opening_Hours__c = '11:00 AM - 11:30 PM',
        Is_Active__c = true,
        Description__c = 'Legendary culinary institution revered across India for traditional slow-cooked Hyderabadi Dum Biryani and tender kebabs.'
    ));
}
if (!restMap.containsKey('Peshawri at ITC Rajputana')) {
    restToInsert.add(new Restaurant__c(
        Name = 'Peshawri at ITC Rajputana',
        Cuisine_Type__c = 'Indian',
        Price_Range__c = 'Fine Dining',
        Location__c = 'Gopalbari, Station Road, Jaipur',
        Phone__c = '+91 141 510 0100',
        Opening_Hours__c = '12:30 PM - 03:00 PM, 07:00 PM - 11:30 PM',
        Is_Active__c = true,
        Description__c = 'World-famous North-West Frontier cuisine featuring legendary Dal Bukhara simmered overnight in traditional clay tandoors.'
    ));
}
if (!restMap.containsKey('Fisherman Wharf Goa Waterfront')) {
    restToInsert.add(new Restaurant__c(
        Name = 'Fisherman Wharf Goa Waterfront',
        Cuisine_Type__c = 'Multi-Cuisine',
        Price_Range__c = 'Mid-Range',
        Location__c = 'Cavelossim Riverside, Salcette, South Goa',
        Phone__c = '+91 832 287 1317',
        Opening_Hours__c = '12:00 PM - 11:00 PM',
        Is_Active__c = true,
        Description__c = 'Picturesque riverfront open-air dining offering fresh seafood, Goan fish curry, prawn balchao, and live music.'
    ));
}
if (!restMap.containsKey('Chianti Italian Ristorante')) {
    restToInsert.add(new Restaurant__c(
        Name = 'Chianti Italian Ristorante',
        Cuisine_Type__c = 'Italian',
        Price_Range__c = 'Fine Dining',
        Location__c = '12th Main Road, Indiranagar, Bengaluru',
        Phone__c = '+91 80 4126 5000',
        Opening_Hours__c = '12:00 PM - 11:00 PM',
        Is_Active__c = true,
        Description__c = 'Authentic Tuscan dining experience serving wood-fired artisanal pizzas, handmade ravioli, and curated wines.'
    ));
}
if (!restMap.containsKey('Golden Dragon Chinese Bistro')) {
    restToInsert.add(new Restaurant__c(
        Name = 'Golden Dragon Chinese Bistro',
        Cuisine_Type__c = 'Chinese',
        Price_Range__c = 'Fine Dining',
        Location__c = 'Road No 1, Banjara Hills, Hyderabad',
        Phone__c = '+91 40 2330 4500',
        Opening_Hours__c = '12:30 PM - 03:30 PM, 07:30 PM - 11:30 PM',
        Is_Active__c = true,
        Description__c = 'Pioneering Sichuan and Cantonese fine dining renowned for Peking duck, steamed dim sums, and wok specialties.'
    ));
}

if (!restToInsert.isEmpty()) {
    insert restToInsert;
    for (Restaurant__c r : restToInsert) {
        restMap.put(r.Name, r);
    }
}
System.debug('Restaurants ready: ' + restMap.size());

// ==========================================
// 6. MENU ITEMS
// ==========================================
Map<String, Menu_Item__c> menuMap = new Map<String, Menu_Item__c>();
for (Menu_Item__c m : [SELECT Id, Name, Restaurant__c FROM Menu_Item__c]) {
    menuMap.put(m.Name + '-' + m.Restaurant__c, m);
}

List<Menu_Item__c> menuToInsert = new List<Menu_Item__c>();

// Bawarchi dishes
if (restMap.containsKey('Bawarchi Royal Biryani House')) {
    Id rId = restMap.get('Bawarchi Royal Biryani House').Id;
    String key1 = 'Special Mutton Dum Biryani-' + rId;
    if (!menuMap.containsKey(key1)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Special Mutton Dum Biryani',
            Restaurant__c = rId,
            Category__c = 'Main Course',
            Price__c = 420,
            Is_Vegetarian__c = false,
            Is_Available__c = true,
            Description__c = 'Aromatic basmati rice cooked on dum with tender mutton cuts, saffron, fried onions, and rich spices.'
        ));
    }
    String key2 = 'Hyderabadi Chicken 65-' + rId;
    if (!menuMap.containsKey(key2)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Hyderabadi Chicken 65',
            Restaurant__c = rId,
            Category__c = 'Starter',
            Price__c = 340,
            Is_Vegetarian__c = false,
            Is_Available__c = true,
            Description__c = 'Crispy spicy chicken tossed with curry leaves, crushed garlic, and red chili peppers.'
        ));
    }
    String key3 = 'Royal Shahi Tukda Dessert-' + rId;
    if (!menuMap.containsKey(key3)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Royal Shahi Tukda Dessert',
            Restaurant__c = rId,
            Category__c = 'Dessert',
            Price__c = 180,
            Is_Vegetarian__c = true,
            Is_Available__c = true,
            Description__c = 'Crisp golden bread fried in pure ghee, soaked in saffron syrup, and topped with rich rabri and pistachios.'
        ));
    }
}

// Peshawri dishes
if (restMap.containsKey('Peshawri at ITC Rajputana')) {
    Id rId = restMap.get('Peshawri at ITC Rajputana').Id;
    String key1 = 'Signature Dal Bukhara-' + rId;
    if (!menuMap.containsKey(key1)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Signature Dal Bukhara',
            Restaurant__c = rId,
            Category__c = 'Main Course',
            Price__c = 850,
            Is_Vegetarian__c = true,
            Is_Available__c = true,
            Description__c = 'Black lentils cooked slowly overnight for 18 hours with tomatoes, cream, and organic butter.'
        ));
    }
    String key2 = 'Murgh Malai Kebab-' + rId;
    if (!menuMap.containsKey(key2)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Murgh Malai Kebab',
            Restaurant__c = rId,
            Category__c = 'Starter',
            Price__c = 950,
            Is_Vegetarian__c = false,
            Is_Available__c = true,
            Description__c = 'Boneless chicken marinated in cream cheese, malt vinegar, green coriander, and roasted over charcoal.'
        ));
    }
}

// Fisherman Wharf dishes
if (restMap.containsKey('Fisherman Wharf Goa Waterfront')) {
    Id rId = restMap.get('Fisherman Wharf Goa Waterfront').Id;
    String key1 = 'Goan Kingfish Curry with Rice-' + rId;
    if (!menuMap.containsKey(key1)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Goan Kingfish Curry with Rice',
            Restaurant__c = rId,
            Category__c = 'Main Course',
            Price__c = 680,
            Is_Vegetarian__c = false,
            Is_Available__c = true,
            Description__c = 'Fresh catch kingfish simmered in spicy and tangy coconut gravy with dried kokum berries.'
        ));
    }
    String key2 = 'Crispy Butter Garlic Calamari-' + rId;
    if (!menuMap.containsKey(key2)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Crispy Butter Garlic Calamari',
            Restaurant__c = rId,
            Category__c = 'Starter',
            Price__c = 520,
            Is_Vegetarian__c = false,
            Is_Available__c = true,
            Description__c = 'Tender squid rings sauteed with crushed garlic, aromatic butter, and spring onions.'
        ));
    }
    String key3 = 'Traditional Goan Bebinca-' + rId;
    if (!menuMap.containsKey(key3)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Traditional Goan Bebinca',
            Restaurant__c = rId,
            Category__c = 'Dessert',
            Price__c = 260,
            Is_Vegetarian__c = true,
            Is_Available__c = true,
            Description__c = 'Famous multi-layered Goan cake made from coconut milk, ghee, sugar, and nutmeg.'
        ));
    }
}

// Chianti Italian dishes
if (restMap.containsKey('Chianti Italian Ristorante')) {
    Id rId = restMap.get('Chianti Italian Ristorante').Id;
    String key1 = 'Artisanal Margherita Pizza-' + rId;
    if (!menuMap.containsKey(key1)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Artisanal Margherita Pizza',
            Restaurant__c = rId,
            Category__c = 'Main Course',
            Price__c = 580,
            Is_Vegetarian__c = true,
            Is_Available__c = true,
            Description__c = 'San Marzano tomato sauce, fresh mozzarella fior di latte, extra virgin olive oil, and fresh basil.'
        ));
    }
    String key2 = 'Classic Italian Tiramisu-' + rId;
    if (!menuMap.containsKey(key2)) {
        menuToInsert.add(new Menu_Item__c(
            Name = 'Classic Italian Tiramisu',
            Restaurant__c = rId,
            Category__c = 'Dessert',
            Price__c = 340,
            Is_Vegetarian__c = true,
            Is_Available__c = true,
            Description__c = 'Savoiardi ladyfingers dipped in rich espresso layered with whipped mascarpone and dusted with cocoa.'
        ));
    }
}

if (!menuToInsert.isEmpty()) {
    insert menuToInsert;
}
System.debug('Menu items inserted');

// ==========================================
// 7. VEHICLES
// ==========================================
Map<String, Vehicle__c> vehMap = new Map<String, Vehicle__c>();
for (Vehicle__c v : [SELECT Id, Registration_Number__c, Name FROM Vehicle__c]) {
    vehMap.put(v.Registration_Number__c, v);
}

List<Vehicle__c> vehToInsert = new List<Vehicle__c>();
if (!vehMap.containsKey('TS-09-EV-1001')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Smart EV Sedan - TS 1001',
        Registration_Number__c = 'TS-09-EV-1001',
        Vehicle_Type__c = 'Sedan',
        Capacity__c = 4,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}
if (!vehMap.containsKey('TS-09-EV-1002')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Smart EV Sedan - TS 1002',
        Registration_Number__c = 'TS-09-EV-1002',
        Vehicle_Type__c = 'Sedan',
        Capacity__c = 4,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}
if (!vehMap.containsKey('RJ-14-SU-2001')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Royal SUV Cruiser - RJ 2001',
        Registration_Number__c = 'RJ-14-SU-2001',
        Vehicle_Type__c = 'SUV',
        Capacity__c = 6,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}
if (!vehMap.containsKey('GA-01-VN-3001')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Coastal Group Van - GA 3001',
        Registration_Number__c = 'GA-01-VN-3001',
        Vehicle_Type__c = 'Van',
        Capacity__c = 10,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}
if (!vehMap.containsKey('KA-03-AR-4001')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Green Smart Auto - KA 4001',
        Registration_Number__c = 'KA-03-AR-4001',
        Vehicle_Type__c = 'Auto-Rickshaw',
        Capacity__c = 3,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}
if (!vehMap.containsKey('TS-09-SU-2002')) {
    vehToInsert.add(new Vehicle__c(
        Name = 'Executive SUV - TS 2002',
        Registration_Number__c = 'TS-09-SU-2002',
        Vehicle_Type__c = 'SUV',
        Capacity__c = 6,
        Is_Available__c = true,
        Status__c = 'Active'
    ));
}

if (!vehToInsert.isEmpty()) {
    insert vehToInsert;
    for (Vehicle__c v : vehToInsert) {
        vehMap.put(v.Registration_Number__c, v);
    }
}
System.debug('Vehicles ready: ' + vehMap.size());

// ==========================================
// 8. DRIVERS
// ==========================================
Map<String, Driver__c> driverMap = new Map<String, Driver__c>();
for (Driver__c d : [SELECT Id, License_Number__c, Name FROM Driver__c]) {
    driverMap.put(d.License_Number__c, d);
}

List<Driver__c> driversToInsert = new List<Driver__c>();
if (!driverMap.containsKey('DL-TS-2024-00101')) {
    driversToInsert.add(new Driver__c(
        Name = 'Rajesh Sharma',
        License_Number__c = 'DL-TS-2024-00101',
        Phone__c = '+91 98490 12345',
        Rating__c = 4.9,
        Status__c = 'Active',
        Is_Available__c = true
    ));
}
if (!driverMap.containsKey('DL-RJ-2024-00202')) {
    driversToInsert.add(new Driver__c(
        Name = 'Vikram Singh Rathore',
        License_Number__c = 'DL-RJ-2024-00202',
        Phone__c = '+91 94140 54321',
        Rating__c = 5.0,
        Status__c = 'Active',
        Is_Available__c = true
    ));
}
if (!driverMap.containsKey('DL-GA-2024-00303')) {
    driversToInsert.add(new Driver__c(
        Name = 'Anthony Fernandes',
        License_Number__c = 'DL-GA-2024-00303',
        Phone__c = '+91 98221 87654',
        Rating__c = 4.8,
        Status__c = 'Active',
        Is_Available__c = true
    ));
}
if (!driverMap.containsKey('DL-KA-2024-00404')) {
    driversToInsert.add(new Driver__c(
        Name = 'Kiran Gowda',
        License_Number__c = 'DL-KA-2024-00404',
        Phone__c = '+91 97410 99887',
        Rating__c = 4.9,
        Status__c = 'Active',
        Is_Available__c = true
    ));
}
if (!driverMap.containsKey('DL-TS-2024-00505')) {
    driversToInsert.add(new Driver__c(
        Name = 'Mohammed Imran',
        License_Number__c = 'DL-TS-2024-00505',
        Phone__c = '+91 98480 33445',
        Rating__c = 4.7,
        Status__c = 'Active',
        Is_Available__c = true
    ));
}

if (!driversToInsert.isEmpty()) {
    insert driversToInsert;
    for (Driver__c d : driversToInsert) {
        driverMap.put(d.License_Number__c, d);
    }
}
System.debug('Drivers ready: ' + driverMap.size());

// ==========================================
// 9. TOURISTS (CONTACTS)
// ==========================================
Map<String, Contact> touristMap = new Map<String, Contact>();
for (Contact c : [SELECT Id, Name, Email FROM Contact WHERE Tourist_Type__c != null]) {
    touristMap.put(c.Email, c);
}

List<Contact> touristsToInsert = new List<Contact>();
if (!touristMap.containsKey('sarah.jenkins@example.com')) {
    touristsToInsert.add(new Contact(
        FirstName = 'Sarah',
        LastName = 'Jenkins',
        Email = 'sarah.jenkins@example.com',
        Phone = '+1 415 555 2671',
        Tourist_Type__c = 'International',
        Preferred_Language__c = 'English',
        City_of_Origin__c = 'San Francisco, USA'
    ));
}
if (!touristMap.containsKey('arjun.mehta@example.com')) {
    touristsToInsert.add(new Contact(
        FirstName = 'Arjun',
        LastName = 'Mehta',
        Email = 'arjun.mehta@example.com',
        Phone = '+91 98200 44556',
        Tourist_Type__c = 'Domestic',
        Preferred_Language__c = 'Hindi',
        City_of_Origin__c = 'Mumbai, India'
    ));
}
if (!touristMap.containsKey('david.miller@example.com')) {
    touristsToInsert.add(new Contact(
        FirstName = 'David',
        LastName = 'Miller',
        Email = 'david.miller@example.com',
        Phone = '+44 20 7946 0912',
        Tourist_Type__c = 'International',
        Preferred_Language__c = 'English',
        City_of_Origin__c = 'London, UK'
    ));
}
if (!touristMap.containsKey('priya.reddy@example.com')) {
    touristsToInsert.add(new Contact(
        FirstName = 'Priya',
        LastName = 'Reddy',
        Email = 'priya.reddy@example.com',
        Phone = '+91 98490 88776',
        Tourist_Type__c = 'Domestic',
        Preferred_Language__c = 'Telugu',
        City_of_Origin__c = 'Visakhapatnam, India'
    ));
}
if (!touristMap.containsKey('kenji.sato@example.com')) {
    touristsToInsert.add(new Contact(
        FirstName = 'Kenji',
        LastName = 'Sato',
        Email = 'kenji.sato@example.com',
        Phone = '+81 3 5555 0143',
        Tourist_Type__c = 'International',
        Preferred_Language__c = 'English',
        City_of_Origin__c = 'Tokyo, Japan'
    ));
}

if (!touristsToInsert.isEmpty()) {
    insert touristsToInsert;
    for (Contact c : touristsToInsert) {
        touristMap.put(c.Email, c);
    }
}
System.debug('Tourists ready: ' + touristMap.size());

// Retrieve one tourist id for relations
List<Contact> allTourists = [SELECT Id FROM Contact WHERE Tourist_Type__c != null LIMIT 10];
List<Tourism_Attraction__c> allAttrs = [SELECT Id FROM Tourism_Attraction__c LIMIT 10];
List<Hotel__c> allHotels = [SELECT Id FROM Hotel__c LIMIT 10];
List<Room__c> allRooms = [SELECT Id FROM Room__c LIMIT 20];
List<Restaurant__c> allRests = [SELECT Id FROM Restaurant__c LIMIT 10];
List<Vehicle__c> allVehs = [SELECT Id FROM Vehicle__c LIMIT 10];
List<Driver__c> allDrivers = [SELECT Id FROM Driver__c LIMIT 10];

// ==========================================
// 10. TOURISM BOOKINGS
// ==========================================
List<Tourism_Booking__c> bookingsToInsert = new List<Tourism_Booking__c>();
if (allTourists.size() >= 3 && allAttrs.size() >= 3) {
    bookingsToInsert.add(new Tourism_Booking__c(
        Tourist__c = allTourists[0].Id,
        Attraction__c = allAttrs[0].Id,
        Visit_Date__c = Date.today().addDays(5),
        Number_of_Visitors__c = 2,
        Status__c = 'Confirmed',
        Booking_Date__c = Date.today().addDays(-2)
    ));
    bookingsToInsert.add(new Tourism_Booking__c(
        Tourist__c = allTourists[1].Id,
        Attraction__c = allAttrs[1].Id,
        Visit_Date__c = Date.today().addDays(8),
        Number_of_Visitors__c = 4,
        Status__c = 'Planned',
        Booking_Date__c = Date.today()
    ));
    bookingsToInsert.add(new Tourism_Booking__c(
        Tourist__c = allTourists[2].Id,
        Attraction__c = allAttrs[2].Id,
        Visit_Date__c = Date.today().addDays(12),
        Number_of_Visitors__c = 3,
        Status__c = 'Confirmed',
        Booking_Date__c = Date.today().addDays(-1)
    ));
}
if (!bookingsToInsert.isEmpty()) {
    insert bookingsToInsert;
}
System.debug('Tourism bookings inserted: ' + bookingsToInsert.size());

// ==========================================
// 11. HOTEL RESERVATIONS (With unique dates to avoid trigger collisions)
// ==========================================
List<Hotel_Reservation__c> resToInsert = new List<Hotel_Reservation__c>();
if (allTourists.size() >= 3 && allRooms.size() >= 4 && allHotels.size() >= 2) {
    resToInsert.add(new Hotel_Reservation__c(
        Guest__c = allTourists[0].Id,
        Hotel__c = allHotels[0].Id,
        Room__c = allRooms[0].Id,
        Check_In_Date__c = Date.today().addDays(40),
        Check_Out_Date__c = Date.today().addDays(44),
        Number_of_Guests__c = 2,
        Status__c = 'Confirmed',
        Special_Requests__c = 'High floor room with sunrise view, non-feather pillows.'
    ));
    resToInsert.add(new Hotel_Reservation__c(
        Guest__c = allTourists[1].Id,
        Hotel__c = allHotels[0].Id,
        Room__c = allRooms[1].Id,
        Check_In_Date__c = Date.today().addDays(45),
        Check_Out_Date__c = Date.today().addDays(48),
        Number_of_Guests__c = 1,
        Status__c = 'Pending',
        Special_Requests__c = 'Late airport check-in at 11:00 PM.'
    ));
    resToInsert.add(new Hotel_Reservation__c(
        Guest__c = allTourists[2].Id,
        Hotel__c = allHotels[1].Id,
        Room__c = allRooms[2].Id,
        Check_In_Date__c = Date.today().addDays(50),
        Check_Out_Date__c = Date.today().addDays(55),
        Number_of_Guests__c = 3,
        Status__c = 'Confirmed',
        Special_Requests__c = 'Honeymoon welcome amenities with traditional floral garlands.'
    ));
    if (allRooms.size() >= 4) {
        resToInsert.add(new Hotel_Reservation__c(
            Guest__c = allTourists[0].Id,
            Hotel__c = allHotels[1].Id,
            Room__c = allRooms[3].Id,
            Check_In_Date__c = Date.today().addDays(60),
            Check_Out_Date__c = Date.today().addDays(64),
            Number_of_Guests__c = 2,
            Status__c = 'Pending',
            Special_Requests__c = 'Early breakfast basket for early morning palace excursion.'
        ));
    }
}
if (!resToInsert.isEmpty()) {
    insert resToInsert;
}
System.debug('Hotel reservations inserted: ' + resToInsert.size());

// ==========================================
// 12. RESTAURANT RESERVATIONS
// ==========================================
List<Restaurant_Reservation__c> restResToInsert = new List<Restaurant_Reservation__c>();
if (allTourists.size() >= 2 && allRests.size() >= 2) {
    restResToInsert.add(new Restaurant_Reservation__c(
        Guest__c = allTourists[0].Id,
        Restaurant__c = allRests[0].Id,
        Reservation_Date__c = Date.today().addDays(3),
        Reservation_Time__c = '08:00 PM',
        Number_of_Guests__c = 2,
        Status__c = 'Confirmed',
        Special_Requests__c = 'Quiet corner table for anniversary celebration.'
    ));
    restResToInsert.add(new Restaurant_Reservation__c(
        Guest__c = allTourists[1].Id,
        Restaurant__c = allRests[1].Id,
        Reservation_Date__c = Date.today().addDays(5),
        Reservation_Time__c = '07:30 PM',
        Number_of_Guests__c = 4,
        Status__c = 'Confirmed',
        Special_Requests__c = 'Vegetarian menu preference, high-chair needed.'
    ));
    restResToInsert.add(new Restaurant_Reservation__c(
        Guest__c = allTourists[2].Id,
        Restaurant__c = allRests[0].Id,
        Reservation_Date__c = Date.today().addDays(6),
        Reservation_Time__c = '01:00 PM',
        Number_of_Guests__c = 3,
        Status__c = 'Requested',
        Special_Requests__c = 'Window seating overlooking courtyard fountain.'
    ));
}
if (!restResToInsert.isEmpty()) {
    insert restResToInsert;
}
System.debug('Restaurant reservations inserted: ' + restResToInsert.size());

// ==========================================
// 13. TRANSPORT REQUESTS (Assigned requires driver)
// ==========================================
List<Transport_Request__c> transToInsert = new List<Transport_Request__c>();
if (allTourists.size() >= 3 && allVehs.size() >= 2 && allDrivers.size() >= 2) {
    transToInsert.add(new Transport_Request__c(
        Tourist__c = allTourists[0].Id,
        Vehicle_Type_Requested__c = 'Sedan',
        Pickup_Location__c = 'Rajiv Gandhi International Airport (HYD)',
        Drop_Location__c = 'Taj Falaknuma Palace, Engine Bowli',
        Pickup_Date_Time__c = DateTime.now().addDays(2),
        Number_of_Passengers__c = 2,
        Assigned_Vehicle__c = allVehs[0].Id,
        Assigned_Driver__c = allDrivers[0].Id,
        Status__c = 'Assigned',
        Estimated_Fare__c = 1450,
        Special_Instructions__c = 'Tourist arriving on British Airways flight BA-277. Driver holding name board.'
    ));
    transToInsert.add(new Transport_Request__c(
        Tourist__c = allTourists[1].Id,
        Vehicle_Type_Requested__c = 'SUV',
        Pickup_Location__c = 'ITC Kohenur, HITEC City',
        Drop_Location__c = 'Golconda Fort Sound & Light Arena',
        Pickup_Date_Time__c = DateTime.now().addDays(3),
        Number_of_Passengers__c = 4,
        Assigned_Vehicle__c = allVehs[1].Id,
        Assigned_Driver__c = allDrivers[1].Id,
        Status__c = 'Assigned',
        Estimated_Fare__c = 950,
        Special_Instructions__c = 'Family with photography equipment, extra boot space requested.'
    ));
    transToInsert.add(new Transport_Request__c(
        Tourist__c = allTourists[2].Id,
        Vehicle_Type_Requested__c = 'Van',
        Pickup_Location__c = 'Goa Dabolim Airport (GOI)',
        Drop_Location__c = 'W Goa Retreat, Vagator',
        Pickup_Date_Time__c = DateTime.now().addDays(6),
        Number_of_Passengers__c = 6,
        Status__c = 'Requested',
        Estimated_Fare__c = 2800,
        Special_Instructions__c = 'Group luggage with surfboards, air-conditioned luxury van requested.'
    ));
}
if (!transToInsert.isEmpty()) {
    insert transToInsert;
}
System.debug('Transport requests inserted: ' + transToInsert.size());

// ==========================================
// 14. GUEST SERVICE REQUESTS (Resolved requires resolution)
// ==========================================
List<Guest_Service_Request__c> gsToInsert = new List<Guest_Service_Request__c>();
if (allTourists.size() >= 3) {
    gsToInsert.add(new Guest_Service_Request__c(
        Guest__c = allTourists[0].Id,
        Category__c = 'Room Service',
        Priority__c = 'High',
        Status__c = 'Resolved',
        Description__c = 'Requested extra hypoallergenic towels, herbal bath kit, and fresh mineral water.',
        Resolution__c = 'Housekeeping delivered deluxe herbal amenity kit and fresh Egyptian cotton linens within 15 minutes.'
    ));
    gsToInsert.add(new Guest_Service_Request__c(
        Guest__c = allTourists[1].Id,
        Category__c = 'Information',
        Priority__c = 'Medium',
        Status__c = 'New',
        Description__c = 'Tourist inquired about best sunset photography spots near Amber Fort and light show timings.',
        Resolution__c = ''
    ));
    gsToInsert.add(new Guest_Service_Request__c(
        Guest__c = allTourists[2].Id,
        Category__c = 'Maintenance',
        Priority__c = 'Urgent',
        Status__c = 'In Progress',
        Description__c = 'Air conditioner thermostat in suite displaying error code E-04 and fan running at low speed.',
        Resolution__c = ''
    ));
}
if (!gsToInsert.isEmpty()) {
    insert gsToInsert;
}
System.debug('Guest service requests inserted: ' + gsToInsert.size());

System.debug('COMPREHENSIVE DATA SEEDING COMPLETED SUCCESSFULLY!');
