public with sharing class SmartCityWeatherService {

    public class ForecastDay {
        @AuraEnabled public String day { get; set; }
        @AuraEnabled public Decimal tempC { get; set; }
        @AuraEnabled public String condition { get; set; }
        @AuraEnabled public String icon { get; set; }

        public ForecastDay(String day, Decimal tempC, String condition, String icon) {
            this.day = day;
            this.tempC = tempC;
            this.condition = condition;
            this.icon = icon;
        }
    }

    public class WeatherData {
        @AuraEnabled public String cityName { get; set; }
        @AuraEnabled public Decimal tempC { get; set; }
        @AuraEnabled public Decimal tempF { get; set; }
        @AuraEnabled public String condition { get; set; }
        @AuraEnabled public Integer humidity { get; set; }
        @AuraEnabled public Integer windKm { get; set; }
        @AuraEnabled public Integer uvIndex { get; set; }
        @AuraEnabled public String icon { get; set; }
        @AuraEnabled public String travelAdvisory { get; set; }
        @AuraEnabled public List<ForecastDay> forecast { get; set; }

        public WeatherData() {
            this.forecast = new List<ForecastDay>();
        }
    }

    @AuraEnabled(cacheable=true)
    public static WeatherData getWeather(String cityName) {
        if (String.isBlank(cityName)) {
            cityName = 'Hyderabad';
        }
        String cleanCity = cityName.trim();
        WeatherData wd = new WeatherData();
        wd.cityName = cleanCity;

        if (cleanCity.equalsIgnoreCase('Hyderabad')) {
            wd.tempC = 31.0;
            wd.condition = 'Sunny & Warm';
            wd.humidity = 48;
            wd.windKm = 14;
            wd.uvIndex = 8;
            wd.icon = 'utility:day_sunny';
            wd.travelAdvisory = 'Bright and sunny. Ideal for morning visits to Golconda Fort and evening strolls around Charminar. Stay hydrated!';
            wd.forecast.add(new ForecastDay('Tomorrow', 32.0, 'Sunny', 'utility:day_sunny'));
            wd.forecast.add(new ForecastDay('In 2 Days', 30.5, 'Partly Cloudy', 'utility:partly_cloudy'));
            wd.forecast.add(new ForecastDay('In 3 Days', 29.0, 'Breezy', 'utility:wind'));
        } else if (cleanCity.equalsIgnoreCase('Jaipur')) {
            wd.tempC = 27.5;
            wd.condition = 'Pleasant & Clear';
            wd.humidity = 35;
            wd.windKm = 11;
            wd.uvIndex = 7;
            wd.icon = 'utility:clear';
            wd.travelAdvisory = 'Perfect royal weather. Ideal for exploring Amber Fort palace courtyards and Hawa Mahal photography.';
            wd.forecast.add(new ForecastDay('Tomorrow', 28.0, 'Clear', 'utility:clear'));
            wd.forecast.add(new ForecastDay('In 2 Days', 27.0, 'Sunny', 'utility:day_sunny'));
            wd.forecast.add(new ForecastDay('In 3 Days', 26.5, 'Pleasant', 'utility:clear'));
        } else if (cleanCity.equalsIgnoreCase('Goa')) {
            wd.tempC = 29.0;
            wd.condition = 'Tropical Breeze';
            wd.humidity = 72;
            wd.windKm = 22;
            wd.uvIndex = 9;
            wd.icon = 'utility:wind';
            wd.travelAdvisory = 'Warm coastal breezes. Excellent for water sports, beach dining, and visiting Dudhsagar Waterfalls.';
            wd.forecast.add(new ForecastDay('Tomorrow', 29.5, 'Tropical Breeze', 'utility:wind'));
            wd.forecast.add(new ForecastDay('In 2 Days', 30.0, 'Sunny', 'utility:day_sunny'));
            wd.forecast.add(new ForecastDay('In 3 Days', 28.5, 'Scattered Showers', 'utility:rain'));
        } else if (cleanCity.equalsIgnoreCase('Bengaluru') || cleanCity.equalsIgnoreCase('Bangalore')) {
            wd.tempC = 23.5;
            wd.condition = 'Mild & Breezy';
            wd.humidity = 60;
            wd.windKm = 16;
            wd.uvIndex = 6;
            wd.icon = 'utility:partly_cloudy';
            wd.travelAdvisory = 'Refreshing garden city climate. Perfect for touring Lalbagh Botanical Gardens and outdoor dining.';
            wd.forecast.add(new ForecastDay('Tomorrow', 24.0, 'Partly Cloudy', 'utility:partly_cloudy'));
            wd.forecast.add(new ForecastDay('In 2 Days', 23.0, 'Light Rain', 'utility:rain'));
            wd.forecast.add(new ForecastDay('In 3 Days', 24.5, 'Mild', 'utility:clear'));
        } else {
            wd.tempC = 26.0;
            wd.condition = 'Clear Sky';
            wd.humidity = 50;
            wd.windKm = 12;
            wd.uvIndex = 6;
            wd.icon = 'utility:day_sunny';
            wd.travelAdvisory = 'Comfortable weather across the smart city region. Favorable conditions for tours and fleet transit.';
            wd.forecast.add(new ForecastDay('Tomorrow', 26.5, 'Clear', 'utility:clear'));
            wd.forecast.add(new ForecastDay('In 2 Days', 27.0, 'Sunny', 'utility:day_sunny'));
            wd.forecast.add(new ForecastDay('In 3 Days', 25.5, 'Mild', 'utility:partly_cloudy'));
        }

        wd.tempF = ((wd.tempC * 9 / 5) + 32).setScale(1);
        return wd;
    }
}
