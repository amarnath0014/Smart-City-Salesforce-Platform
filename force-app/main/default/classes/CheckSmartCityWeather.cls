public with sharing class CheckSmartCityWeather {

    public class WeatherRequest {
        @InvocableVariable(label='City Name' description='Destination city name: Hyderabad, Jaipur, Goa, or Bengaluru' required=true)
        public String cityName;

        @InvocableVariable(label='Date to Check' description='Date for tourist visit or activity')
        public Date dateToCheck;
    }

    public class WeatherResult {
        @InvocableVariable(label='City Name' description='Name of the city')
        public String cityName;

        @InvocableVariable(label='Temperature (°C)' description='Temperature in Celsius')
        public Decimal temperatureC;

        @InvocableVariable(label='Temperature (°F)' description='Temperature in Fahrenheit')
        public Decimal temperatureF;

        @InvocableVariable(label='Condition' description='Weather condition summary')
        public String condition;

        @InvocableVariable(label='Travel Advisory' description='Smart concierge recommendation for outdoor/indoor activities')
        public String travelAdvisory;
    }

    @InvocableMethod(
        label='Check Smart City Weather'
        description='Fetches current weather and smart concierge recommendations for Hyderabad, Jaipur, Goa, or Bengaluru.'
        category='Smart City AI'
    )
    public static List<WeatherResult> getWeatherForecast(List<WeatherRequest> requests) {
        List<WeatherResult> results = new List<WeatherResult>();
        if (requests == null || requests.isEmpty()) {
            return results;
        }

        for (WeatherRequest req : requests) {
            SmartCityWeatherService.WeatherData data = SmartCityWeatherService.getWeather(req.cityName);
            WeatherResult res = new WeatherResult();
            res.cityName = data.cityName;
            res.temperatureC = data.tempC;
            res.temperatureF = data.tempF;
            res.condition = data.condition;
            res.travelAdvisory = data.travelAdvisory;
            results.add(res);
        }
        return results;
    }
}
