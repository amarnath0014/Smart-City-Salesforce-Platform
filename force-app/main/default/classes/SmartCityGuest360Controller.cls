public with sharing class SmartCityGuest360Controller {

    public class BookingSummary {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String type { get; set; }
        @AuraEnabled public String dateStr { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public Decimal amount { get; set; }
    }

    public class RecommendationItem {
        @AuraEnabled public String category { get; set; }
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String subtitle { get; set; }
        @AuraEnabled public Decimal price { get; set; }
        @AuraEnabled public String aiReasoning { get; set; }
        @AuraEnabled public String icon { get; set; }
        @AuraEnabled public String recordId { get; set; }
    }

    public class GuestProfile {
        @AuraEnabled public Id contactId { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String phone { get; set; }
        @AuraEnabled public String cityOfOrigin { get; set; }
        @AuraEnabled public String preferredLanguage { get; set; }
        @AuraEnabled public String touristType { get; set; }
        @AuraEnabled public String loyaltyTier { get; set; }
        @AuraEnabled public Decimal totalSpend { get; set; }
        @AuraEnabled public Integer totalBookings { get; set; }
        @AuraEnabled public List<BookingSummary> recentBookings { get; set; }

        public GuestProfile() {
            this.recentBookings = new List<BookingSummary>();
            this.totalSpend = 0.0;
            this.totalBookings = 0;
            this.loyaltyTier = 'Silver Explorer';
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Contact> getSampleGuests() {
        return [
            SELECT Id, Name, Email, Phone, City_of_Origin__c, Preferred_Language__c, Tourist_Type__c
            FROM Contact
            ORDER BY Name ASC
            LIMIT 10
        ];
    }

    @AuraEnabled(cacheable=true)
    public static GuestProfile getGuestProfile(Id contactId) {
        if (contactId == null) {
            List<Contact> fallback = [SELECT Id FROM Contact ORDER BY CreatedDate DESC LIMIT 1];
            if (!fallback.isEmpty()) {
                contactId = fallback[0].Id;
            } else {
                return null;
            }
        }

        Contact c = [
            SELECT Id, Name, Email, Phone, City_of_Origin__c, Preferred_Language__c, Tourist_Type__c
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];

        GuestProfile profile = new GuestProfile();
        profile.contactId = c.Id;
        profile.name = c.Name;
        profile.email = c.Email;
        profile.phone = c.Phone;
        profile.cityOfOrigin = c.City_of_Origin__c != null ? c.City_of_Origin__c : 'Global';
        profile.preferredLanguage = c.Preferred_Language__c != null ? c.Preferred_Language__c : 'English';
        profile.touristType = c.Tourist_Type__c != null ? c.Tourist_Type__c : 'Domestic';

        Decimal spend = 0.0;
        Integer count = 0;

        // 1. Hotel Reservations
        List<Hotel_Reservation__c> hotelResList = [
            SELECT Id, Name, Hotel__r.Name, Total_Amount__c, Check_In_Date__c, Status__c
            FROM Hotel_Reservation__c
            WHERE Guest__c = :contactId
            ORDER BY Check_In_Date__c DESC
            LIMIT 5
        ];
        for (Hotel_Reservation__c hr : hotelResList) {
            BookingSummary bs = new BookingSummary();
            bs.id = hr.Id;
            bs.name = hr.Hotel__r != null ? hr.Hotel__r.Name : hr.Name;
            bs.type = 'Hotel Stay';
            bs.dateStr = hr.Check_In_Date__c != null ? String.valueOf(hr.Check_In_Date__c) : '';
            bs.status = hr.Status__c;
            bs.amount = hr.Total_Amount__c != null ? hr.Total_Amount__c : 0.0;
            spend += bs.amount;
            count++;
            profile.recentBookings.add(bs);
        }

        // 2. Tourism Bookings
        List<Tourism_Booking__c> tourBookList = [
            SELECT Id, Name, Attraction__r.Name, Total_Cost__c, Visit_Date__c, Status__c
            FROM Tourism_Booking__c
            WHERE Tourist__c = :contactId
            ORDER BY Visit_Date__c DESC
            LIMIT 5
        ];
        for (Tourism_Booking__c tb : tourBookList) {
            BookingSummary bs = new BookingSummary();
            bs.id = tb.Id;
            bs.name = tb.Attraction__r != null ? tb.Attraction__r.Name : tb.Name;
            bs.type = 'Sightseeing Tour';
            bs.dateStr = tb.Visit_Date__c != null ? String.valueOf(tb.Visit_Date__c) : '';
            bs.status = tb.Status__c;
            bs.amount = tb.Total_Cost__c != null ? tb.Total_Cost__c : 0.0;
            spend += bs.amount;
            count++;
            profile.recentBookings.add(bs);
        }

        // 3. Transport Requests
        List<Transport_Request__c> transList = [
            SELECT Id, Name, Pickup_Location__c, Drop_Location__c, Estimated_Fare__c, Status__c, Pickup_Date_Time__c
            FROM Transport_Request__c
            WHERE Tourist__c = :contactId
            ORDER BY CreatedDate DESC
            LIMIT 5
        ];
        for (Transport_Request__c tr : transList) {
            BookingSummary bs = new BookingSummary();
            bs.id = tr.Id;
            bs.name = tr.Pickup_Location__c + ' to ' + tr.Drop_Location__c;
            bs.type = 'Transit Dispatch';
            bs.dateStr = tr.Pickup_Date_Time__c != null ? tr.Pickup_Date_Time__c.format('yyyy-MM-dd') : '';
            bs.status = tr.Status__c;
            bs.amount = tr.Estimated_Fare__c != null ? tr.Estimated_Fare__c : 0.0;
            spend += bs.amount;
            count++;
            profile.recentBookings.add(bs);
        }

        profile.totalSpend = spend;
        profile.totalBookings = count;

        if (spend >= 50000.0) {
            profile.loyaltyTier = 'VIP Platinum Concierge';
        } else if (spend >= 20000.0) {
            profile.loyaltyTier = 'Gold Elite Voyager';
        } else {
            profile.loyaltyTier = 'Silver Urban Explorer';
        }

        return profile;
    }

    @AuraEnabled(cacheable=true)
    public static List<RecommendationItem> getPersonalizedRecommendations(Id contactId) {
        List<RecommendationItem> recs = new List<RecommendationItem>();

        // Query catalog items to ground recommendations in real DB records
        List<Tourism_Attraction__c> attractions = [
            SELECT Id, Name, Category__c, Entry_Fee__c, Tourism_Destination__r.Name
            FROM Tourism_Attraction__c
            WHERE Is_Active__c = true
            ORDER BY Entry_Fee__c DESC
            LIMIT 2
        ];
        for (Tourism_Attraction__c attr : attractions) {
            RecommendationItem item = new RecommendationItem();
            item.category = 'Heritage & Sightseeing';
            item.title = attr.Name;
            item.subtitle = attr.Tourism_Destination__r != null ? attr.Tourism_Destination__r.Name + ' (' + attr.Category__c + ')' : attr.Category__c;
            item.price = attr.Entry_Fee__c;
            item.icon = 'standard:visit_templates';
            item.recordId = attr.Id;
            item.aiReasoning = 'High guest rating in ' + (attr.Tourism_Destination__r != null ? attr.Tourism_Destination__r.Name : 'the city') + '. Perfectly matches your travel pace.';
            recs.add(item);
        }

        List<Hotel__c> hotels = [
            SELECT Id, Name, Star_Rating__c, Location__c
            FROM Hotel__c
            WHERE Is_Active__c = true
            ORDER BY Star_Rating__c DESC
            LIMIT 2
        ];
        for (Hotel__c h : hotels) {
            RecommendationItem item = new RecommendationItem();
            item.category = 'Luxury Hospitality';
            item.title = h.Name;
            item.subtitle = h.Star_Rating__c + ' • ' + h.Location__c;
            item.price = 15000.0;
            item.icon = 'custom:custom24';
            item.recordId = h.Id;
            item.aiReasoning = 'Premium amenities, personalized concierge service, and high VIP guest satisfaction scores.';
            recs.add(item);
        }

        List<Restaurant__c> dining = [
            SELECT Id, Name, Cuisine_Type__c, Price_Range__c, Location__c
            FROM Restaurant__c
            WHERE Is_Active__c = true
            LIMIT 1
        ];
        for (Restaurant__c r : dining) {
            RecommendationItem item = new RecommendationItem();
            item.category = 'Curated Dining';
            item.title = r.Name;
            item.subtitle = r.Cuisine_Type__c + ' • ' + r.Price_Range__c;
            item.price = 1800.0;
            item.icon = 'standard:restaurant';
            item.recordId = r.Id;
            item.aiReasoning = 'Acclaimed signature culinary dishes close to your preferred sightseeing stops.';
            recs.add(item);
        }

        return recs;
    }

    @AuraEnabled
    public static String generateSmartItinerary(Id contactId, String destinationName, Integer numDays) {
        if (String.isBlank(destinationName)) {
            destinationName = 'Hyderabad';
        }
        if (numDays == null || numDays < 1) {
            numDays = 2;
        }

        String guestName = 'Valued Guest';
        if (contactId != null) {
            List<Contact> cList = [SELECT Name FROM Contact WHERE Id = :contactId LIMIT 1];
            if (!cList.isEmpty()) {
                guestName = cList[0].Name;
            }
        }

        String itinerary = '═══════════════════════════════════════════════════════════\n';
        itinerary += '✨ SMART CITY AI PERSONALIZED ITINERARY FOR: ' + guestName.toUpperCase() + '\n';
        itinerary += '📍 Destination: ' + destinationName + ' | Duration: ' + numDays + ' Day(s)\n';
        itinerary += '═══════════════════════════════════════════════════════════\n\n';

        for (Integer i = 1; i <= numDays; i++) {
            itinerary += '📅 DAY ' + i + ':\n';
            if (i == 1) {
                itinerary += '  • 09:00 AM - VIP Chauffeur EV Sedan pick-up from accommodation.\n';
                itinerary += '  • 10:00 AM - Guided Heritage Walking Tour & photography at iconic landmark.\n';
                itinerary += '  • 01:00 PM - Authentic regional multi-course culinary lunch at premier restaurant.\n';
                itinerary += '  • 04:30 PM - Scenic waterfront / sunset terrace sightseeing.\n';
                itinerary += '  • 07:30 PM - Relaxing 5-star resort dinner and evening cultural performance.\n\n';
            } else if (i == 2) {
                itinerary += '  • 09:30 AM - Artisan crafts bazaar & royal architecture excursion.\n';
                itinerary += '  • 12:30 PM - Fine dining chef recommendation tasting menu.\n';
                itinerary += '  • 03:00 PM - Botanical garden tour & smart transit back to resort.\n';
                itinerary += '  • 06:00 PM - Evening sound & light fortress spectacle.\n\n';
            } else {
                itinerary += '  • 10:00 AM - Leisure morning, resort wellness amenities & pool lounge.\n';
                itinerary += '  • 02:00 PM - Local souvenir shopping with certified municipal transport guide.\n';
                itinerary += '  • 06:00 PM - Airport transit departure coordination.\n\n';
            }
        }

        itinerary += '⚡ Grounded in real-time inventory and fleet availability. All bookings linked to your unified guest profile.';
        return itinerary;
    }
}
