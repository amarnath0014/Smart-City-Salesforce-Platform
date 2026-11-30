// Part 2: Restaurants, Menu Items, Vehicles, Drivers, Tourists
System.debug('--- Seeding Part 2: Dining, Fleet, Drivers, Tourists ---');

// Restaurants
Map<String, Restaurant__c> restMap = new Map<String, Restaurant__c>();
for (Restaurant__c r : [SELECT Id, Name FROM Restaurant__c]) {
    restMap.put(r.Name, r);
}
List<Restaurant__c> rests = new List<Restaurant__c>();
if (!restMap.containsKey('Bawarchi Royal Biryani House')) {
    rests.add(new Restaurant__c(Name='Bawarchi Royal Biryani House', Cuisine_Type__c='Indian', Price_Range__c='Mid-Range', Location__c='RTC X Roads, Musheerabad, Hyderabad', Phone__c='+91 40 2760 0303', Opening_Hours__c='11:00 AM - 11:30 PM', Is_Active__c=true, Description__c='Traditional slow-cooked Hyderabadi Dum Biryani and tender kebabs.'));
}
if (!restMap.containsKey('Peshawri at ITC Rajputana')) {
    rests.add(new Restaurant__c(Name='Peshawri at ITC Rajputana', Cuisine_Type__c='Indian', Price_Range__c='Fine Dining', Location__c='Gopalbari, Station Road, Jaipur', Phone__c='+91 141 510 0100', Opening_Hours__c='12:30 PM - 03:00 PM, 07:00 PM - 11:30 PM', Is_Active__c=true, Description__c='North-West Frontier cuisine featuring legendary Dal Bukhara simmered overnight.'));
}
if (!restMap.containsKey('Fisherman Wharf Goa Waterfront')) {
    rests.add(new Restaurant__c(Name='Fisherman Wharf Goa Waterfront', Cuisine_Type__c='Multi-Cuisine', Price_Range__c='Mid-Range', Location__c='Cavelossim Riverside, South Goa', Phone__c='+91 832 287 1317', Opening_Hours__c='12:00 PM - 11:00 PM', Is_Active__c=true, Description__c='Riverfront dining offering fresh Goan seafood, curry, and live music.'));
}
if (!restMap.containsKey('Chianti Italian Ristorante')) {
    rests.add(new Restaurant__c(Name='Chianti Italian Ristorante', Cuisine_Type__c='Italian', Price_Range__c='Fine Dining', Location__c='12th Main Road, Indiranagar, Bengaluru', Phone__c='+91 80 4126 5000', Opening_Hours__c='12:00 PM - 11:00 PM', Is_Active__c=true, Description__c='Authentic Tuscan dining serving artisanal wood-fired pizzas and pasta.'));
}
if (!restMap.containsKey('Golden Dragon Chinese Bistro')) {
    rests.add(new Restaurant__c(Name='Golden Dragon Chinese Bistro', Cuisine_Type__c='Chinese', Price_Range__c='Fine Dining', Location__c='Road No 1, Banjara Hills, Hyderabad', Phone__c='+91 40 2330 4500', Opening_Hours__c='12:30 PM - 03:30 PM, 07:30 PM - 11:30 PM', Is_Active__c=true, Description__c='Sichuan and Cantonese fine dining with dim sums and wok dishes.'));
}
if (!rests.isEmpty()) {
    insert rests;
    for (Restaurant__c r : rests) restMap.put(r.Name, r);
}

// Menu Items
Map<String, Menu_Item__c> menuMap = new Map<String, Menu_Item__c>();
for (Menu_Item__c m : [SELECT Id, Name, Restaurant__c FROM Menu_Item__c]) {
    menuMap.put(m.Name + '-' + m.Restaurant__c, m);
}
List<Menu_Item__c> menus = new List<Menu_Item__c>();
if (restMap.containsKey('Bawarchi Royal Biryani House')) {
    Id rId = restMap.get('Bawarchi Royal Biryani House').Id;
    if (!menuMap.containsKey('Special Mutton Dum Biryani-' + rId)) menus.add(new Menu_Item__c(Name='Special Mutton Dum Biryani', Restaurant__c=rId, Category__c='Main Course', Price__c=420, Is_Vegetarian__c=false, Is_Available__c=true, Description__c='Aromatic basmati rice cooked on dum with tender mutton cuts.'));
    if (!menuMap.containsKey('Hyderabadi Chicken 65-' + rId)) menus.add(new Menu_Item__c(Name='Hyderabadi Chicken 65', Restaurant__c=rId, Category__c='Starter', Price__c=340, Is_Vegetarian__c=false, Is_Available__c=true, Description__c='Crispy spicy chicken tossed with curry leaves and red chilies.'));
    if (!menuMap.containsKey('Royal Shahi Tukda Dessert-' + rId)) menus.add(new Menu_Item__c(Name='Royal Shahi Tukda Dessert', Restaurant__c=rId, Category__c='Dessert', Price__c=180, Is_Vegetarian__c=true, Is_Available__c=true, Description__c='Crisp bread fried in ghee soaked in saffron syrup with rabri.'));
}
if (restMap.containsKey('Peshawri at ITC Rajputana')) {
    Id rId = restMap.get('Peshawri at ITC Rajputana').Id;
    if (!menuMap.containsKey('Signature Dal Bukhara-' + rId)) menus.add(new Menu_Item__c(Name='Signature Dal Bukhara', Restaurant__c=rId, Category__c='Main Course', Price__c=850, Is_Vegetarian__c=true, Is_Available__c=true, Description__c='Black lentils slow cooked overnight for 18 hours with organic butter.'));
    if (!menuMap.containsKey('Murgh Malai Kebab-' + rId)) menus.add(new Menu_Item__c(Name='Murgh Malai Kebab', Restaurant__c=rId, Category__c='Starter', Price__c=950, Is_Vegetarian__c=false, Is_Available__c=true, Description__c='Boneless chicken in cream cheese and malt vinegar roasted over coals.'));
}
if (restMap.containsKey('Fisherman Wharf Goa Waterfront')) {
    Id rId = restMap.get('Fisherman Wharf Goa Waterfront').Id;
    if (!menuMap.containsKey('Goan Kingfish Curry-' + rId)) menus.add(new Menu_Item__c(Name='Goan Kingfish Curry', Restaurant__c=rId, Category__c='Main Course', Price__c=680, Is_Vegetarian__c=false, Is_Available__c=true, Description__c='Fresh kingfish simmered in spicy coconut gravy with dried kokum.'));
    if (!menuMap.containsKey('Crispy Butter Calamari-' + rId)) menus.add(new Menu_Item__c(Name='Crispy Butter Calamari', Restaurant__c=rId, Category__c='Starter', Price__c=520, Is_Vegetarian__c=false, Is_Available__c=true, Description__c='Squid rings sauteed with crushed garlic and aromatic butter.'));
    if (!menuMap.containsKey('Traditional Goan Bebinca-' + rId)) menus.add(new Menu_Item__c(Name='Traditional Goan Bebinca', Restaurant__c=rId, Category__c='Dessert', Price__c=260, Is_Vegetarian__c=true, Is_Available__c=true, Description__c='Multi-layered Goan cake with coconut milk and nutmeg.'));
}
if (restMap.containsKey('Chianti Italian Ristorante')) {
    Id rId = restMap.get('Chianti Italian Ristorante').Id;
    if (!menuMap.containsKey('Artisanal Margherita Pizza-' + rId)) menus.add(new Menu_Item__c(Name='Artisanal Margherita Pizza', Restaurant__c=rId, Category__c='Main Course', Price__c=580, Is_Vegetarian__c=true, Is_Available__c=true, Description__c='San Marzano tomatoes, fresh mozzarella, extra virgin olive oil, basil.'));
    if (!menuMap.containsKey('Classic Italian Tiramisu-' + rId)) menus.add(new Menu_Item__c(Name='Classic Italian Tiramisu', Restaurant__c=rId, Category__c='Dessert', Price__c=340, Is_Vegetarian__c=true, Is_Available__c=true, Description__c='Savoiardi ladyfingers in espresso with whipped mascarpone.'));
}
if (!menus.isEmpty()) {
    insert menus;
}

// Vehicles
Map<String, Vehicle__c> vehMap = new Map<String, Vehicle__c>();
for (Vehicle__c v : [SELECT Id, Registration_Number__c FROM Vehicle__c]) {
    vehMap.put(v.Registration_Number__c, v);
}
List<Vehicle__c> vehs = new List<Vehicle__c>();
if (!vehMap.containsKey('TS-09-EV-1001')) vehs.add(new Vehicle__c(Name='Smart EV Sedan - TS 1001', Registration_Number__c='TS-09-EV-1001', Vehicle_Type__c='Sedan', Capacity__c=4, Is_Available__c=true, Status__c='Active'));
if (!vehMap.containsKey('TS-09-EV-1002')) vehs.add(new Vehicle__c(Name='Smart EV Sedan - TS 1002', Registration_Number__c='TS-09-EV-1002', Vehicle_Type__c='Sedan', Capacity__c=4, Is_Available__c=true, Status__c='Active'));
if (!vehMap.containsKey('RJ-14-SU-2001')) vehs.add(new Vehicle__c(Name='Royal SUV Cruiser - RJ 2001', Registration_Number__c='RJ-14-SU-2001', Vehicle_Type__c='SUV', Capacity__c=6, Is_Available__c=true, Status__c='Active'));
if (!vehMap.containsKey('GA-01-VN-3001')) vehs.add(new Vehicle__c(Name='Coastal Group Van - GA 3001', Registration_Number__c='GA-01-VN-3001', Vehicle_Type__c='Van', Capacity__c=10, Is_Available__c=true, Status__c='Active'));
if (!vehMap.containsKey('KA-03-AR-4001')) vehs.add(new Vehicle__c(Name='Green Smart Auto - KA 4001', Registration_Number__c='KA-03-AR-4001', Vehicle_Type__c='Auto-Rickshaw', Capacity__c=3, Is_Available__c=true, Status__c='Active'));
if (!vehs.isEmpty()) {
    insert vehs;
}

// Drivers
Map<String, Driver__c> driverMap = new Map<String, Driver__c>();
for (Driver__c d : [SELECT Id, License_Number__c FROM Driver__c]) {
    driverMap.put(d.License_Number__c, d);
}
List<Driver__c> drivers = new List<Driver__c>();
if (!driverMap.containsKey('DL-TS-2024-00101')) drivers.add(new Driver__c(Name='Rajesh Sharma', License_Number__c='DL-TS-2024-00101', Phone__c='+91 98490 12345', Rating__c=4.9, Status__c='Active', Is_Available__c=true));
if (!driverMap.containsKey('DL-RJ-2024-00202')) drivers.add(new Driver__c(Name='Vikram Singh Rathore', License_Number__c='DL-RJ-2024-00202', Phone__c='+91 94140 54321', Rating__c=5.0, Status__c='Active', Is_Available__c=true));
if (!driverMap.containsKey('DL-GA-2024-00303')) drivers.add(new Driver__c(Name='Anthony Fernandes', License_Number__c='DL-GA-2024-00303', Phone__c='+91 98221 87654', Rating__c=4.8, Status__c='Active', Is_Available__c=true));
if (!driverMap.containsKey('DL-KA-2024-00404')) drivers.add(new Driver__c(Name='Kiran Gowda', License_Number__c='DL-KA-2024-00404', Phone__c='+91 97410 99887', Rating__c=4.9, Status__c='Active', Is_Available__c=true));
if (!driverMap.containsKey('DL-TS-2024-00505')) drivers.add(new Driver__c(Name='Mohammed Imran', License_Number__c='DL-TS-2024-00505', Phone__c='+91 98480 33445', Rating__c=4.7, Status__c='Active', Is_Available__c=true));
if (!drivers.isEmpty()) {
    insert drivers;
}

// Tourists
Map<String, Contact> touristMap = new Map<String, Contact>();
for (Contact c : [SELECT Id, Email FROM Contact WHERE Tourist_Type__c != null]) {
    touristMap.put(c.Email, c);
}
List<Contact> tourists = new List<Contact>();
if (!touristMap.containsKey('sarah.jenkins@example.com')) tourists.add(new Contact(FirstName='Sarah', LastName='Jenkins', Email='sarah.jenkins@example.com', Phone='+1 415 555 2671', Tourist_Type__c='International', Preferred_Language__c='English', City_of_Origin__c='San Francisco, USA'));
if (!touristMap.containsKey('arjun.mehta@example.com')) tourists.add(new Contact(FirstName='Arjun', LastName='Mehta', Email='arjun.mehta@example.com', Phone='+91 98200 44556', Tourist_Type__c='Domestic', Preferred_Language__c='Hindi', City_of_Origin__c='Mumbai, India'));
if (!touristMap.containsKey('david.miller@example.com')) tourists.add(new Contact(FirstName='David', LastName='Miller', Email='david.miller@example.com', Phone='+44 20 7946 0912', Tourist_Type__c='International', Preferred_Language__c='English', City_of_Origin__c='London, UK'));
if (!touristMap.containsKey('priya.reddy@example.com')) tourists.add(new Contact(FirstName='Priya', LastName='Reddy', Email='priya.reddy@example.com', Phone='+91 98490 88776', Tourist_Type__c='Domestic', Preferred_Language__c='Telugu', City_of_Origin__c='Visakhapatnam, India'));
if (!touristMap.containsKey('kenji.sato@example.com')) tourists.add(new Contact(FirstName='Kenji', LastName='Sato', Email='kenji.sato@example.com', Phone='+81 3 5555 0143', Tourist_Type__c='International', Preferred_Language__c='English', City_of_Origin__c='Tokyo, Japan'));
if (!tourists.isEmpty()) {
    insert tourists;
}

System.debug('Part 2 completed! Restaurants, Menus, Vehicles, Drivers, Tourists seeded.');
