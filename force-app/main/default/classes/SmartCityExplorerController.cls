/**
 * @description Controller for Smart City Explorer Lightning Web Components.
 * Supports Attractions and Hotels browsing, filtering, search, and direct bookings.
 */
public with sharing class SmartCityExplorerController {

    public class ExplorerItem {
        @AuraEnabled public Id id { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public String itemType { get; set; } // 'Attraction' or 'Hotel'
        @AuraEnabled public String subtitle { get; set; } // Destination Name or City
        @AuraEnabled public String category { get; set; } // Historical / 5 Star
        @AuraEnabled public Decimal price { get; set; } // Entry Fee or Room Starting Price
        @AuraEnabled public String rating { get; set; }
        @AuraEnabled public String location { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String operatingHoursOrPhone { get; set; }
        @AuraEnabled public String badgeColor { get; set; }
        @AuraEnabled public String iconName { get; set; }
    }

    public class QuickBookingResult {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String bookingId { get; set; }
        @AuraEnabled public String bookingNumber { get; set; }
        @AuraEnabled public String message { get; set; }
    }

    /**
     * @description Retrieves attractions or hotels filtered by search term, category, and max price.
     */
    @AuraEnabled(cacheable=true)
    public static List<ExplorerItem> getExplorerItems(String itemType, String searchKey, String category, Decimal maxPrice) {
        List<ExplorerItem> items = new List<ExplorerItem>();
        String searchFilter = String.isNotBlank(searchKey) ? '%' + searchKey.trim() + '%' : null;
        String typeFilter = String.isNotBlank(itemType) ? itemType : 'Attraction';

        if (typeFilter == 'Hotel') {
            String query = 'SELECT Id, Name, Star_Rating__c, Location__c, Phone__c, Email__c, Description__c, Is_Active__c ' +
                           'FROM Hotel__c WHERE Is_Active__c = true ';
            if (String.isNotBlank(searchFilter)) {
                query += 'AND (Name LIKE :searchFilter OR Location__c LIKE :searchFilter) ';
            }
            if (String.isNotBlank(category) && category != 'All') {
                query += 'AND Star_Rating__c = :category ';
            }
            query += 'ORDER BY Star_Rating__c DESC, Name ASC LIMIT 50';

            for (Hotel__c h : Database.query(query)) {
                ExplorerItem item = new ExplorerItem();
                item.id = h.Id;
                item.name = h.Name;
                item.itemType = 'Hotel';
                item.subtitle = String.isNotBlank(h.Location__c) ? h.Location__c : 'Smart City Hospitality';
                item.category = String.isNotBlank(h.Star_Rating__c) ? h.Star_Rating__c : 'Luxury Property';
                item.price = 5500; // Starting baseline
                item.rating = h.Star_Rating__c;
                item.location = h.Location__c;
                item.description = h.Description__c;
                item.operatingHoursOrPhone = h.Phone__c;
                item.badgeColor = 'slds-badge_inverse';
                item.iconName = 'standard:household';
                items.add(item);
            }
        } else {
            // Default: Attractions
            String query = 'SELECT Id, Name, Tourism_Destination__r.Name, Category__c, Entry_Fee__c, Opening_Hours__c, Description__c, Is_Active__c ' +
                           'FROM Tourism_Attraction__c WHERE Is_Active__c = true ';
            if (String.isNotBlank(searchFilter)) {
                query += 'AND (Name LIKE :searchFilter OR Tourism_Destination__r.Name LIKE :searchFilter) ';
            }
            if (String.isNotBlank(category) && category != 'All') {
                query += 'AND Category__c = :category ';
            }
            if (maxPrice != null && maxPrice > 0) {
                query += 'AND Entry_Fee__c <= :maxPrice ';
            }
            query += 'ORDER BY Name ASC LIMIT 50';

            for (Tourism_Attraction__c a : Database.query(query)) {
                ExplorerItem item = new ExplorerItem();
                item.id = a.Id;
                item.name = a.Name;
                item.itemType = 'Attraction';
                item.subtitle = a.Tourism_Destination__r != null ? a.Tourism_Destination__r.Name : 'Smart City Landmark';
                item.category = String.isNotBlank(a.Category__c) ? a.Category__c : 'Sightseeing';
                item.price = a.Entry_Fee__c != null ? a.Entry_Fee__c : 0;
                item.rating = '4.9';
                item.location = a.Tourism_Destination__r != null ? a.Tourism_Destination__r.Name : 'City Center';
                item.description = a.Description__c;
                item.operatingHoursOrPhone = a.Opening_Hours__c;
                item.badgeColor = 'slds-theme_success';
                item.iconName = 'standard:channel_programs';
                items.add(item);
            }
        }

        return items;
    }

    /**
     * @description Quick book attraction tour directly from the LWC card.
     */
    @AuraEnabled
    public static QuickBookingResult quickBookAttraction(Id touristId, Id attractionId, Date visitDate, Integer visitors) {
        QuickBookingResult res = new QuickBookingResult();
        try {
            if (touristId == null) {
                // Find or use first active tourist Contact
                List<Contact> defaultTourists = [SELECT Id FROM Contact WHERE Tourist_Type__c != null LIMIT 1];
                if (!defaultTourists.isEmpty()) {
                    touristId = defaultTourists[0].Id;
                }
            }
            if (attractionId == null || visitDate == null || visitors == null || visitors < 1) {
                res.isSuccess = false;
                res.message = 'Please provide valid visit date and at least 1 visitor.';
                return res;
            }

            Tourism_Booking__c tb = new Tourism_Booking__c(
                Tourist__c = touristId,
                Attraction__c = attractionId,
                Visit_Date__c = visitDate,
                Number_of_Visitors__c = visitors,
                Status__c = 'Confirmed',
                Booking_Date__c = Date.today()
            );
            insert tb;

            Tourism_Booking__c insertedBooking = [SELECT Id, Name FROM Tourism_Booking__c WHERE Id = :tb.Id];
            res.isSuccess = true;
            res.bookingId = tb.Id;
            res.bookingNumber = insertedBooking.Name;
            res.message = 'Tour booking confirmed! Booking Ref: ' + insertedBooking.Name;
        } catch (Exception ex) {
            res.isSuccess = false;
            res.message = 'Error creating booking: ' + ex.getMessage();
        }
        return res;
    }
}
