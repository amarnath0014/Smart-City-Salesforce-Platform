@IsTest
private class SmartCityWeatherServiceTest {

    @IsTest
    static void testGetWeatherCities() {
        Test.startTest();
        SmartCityWeatherService.WeatherData hyd = SmartCityWeatherService.getWeather('Hyderabad');
        System.assertEquals('Hyderabad', hyd.cityName);
        System.assertEquals(31.0, hyd.tempC);
        System.assertNotEquals(null, hyd.travelAdvisory);
        System.assertEquals(3, hyd.forecast.size());

        SmartCityWeatherService.WeatherData jpr = SmartCityWeatherService.getWeather('Jaipur');
        System.assertEquals('Jaipur', jpr.cityName);
        System.assertEquals(27.5, jpr.tempC);

        SmartCityWeatherService.WeatherData goa = SmartCityWeatherService.getWeather('Goa');
        System.assertEquals('Goa', goa.cityName);
        System.assertEquals(29.0, goa.tempC);

        SmartCityWeatherService.WeatherData blr = SmartCityWeatherService.getWeather('Bengaluru');
        System.assertEquals('Bengaluru', blr.cityName);
        System.assertEquals(23.5, blr.tempC);

        SmartCityWeatherService.WeatherData def = SmartCityWeatherService.getWeather(null);
        System.assertEquals('Hyderabad', def.cityName);

        SmartCityWeatherService.WeatherData other = SmartCityWeatherService.getWeather('Delhi');
        System.assertEquals('Delhi', other.cityName);
        Test.stopTest();
    }

    @IsTest
    static void testCheckSmartCityWeatherInvocable() {
        CheckSmartCityWeather.WeatherRequest req = new CheckSmartCityWeather.WeatherRequest();
        req.cityName = 'Hyderabad';
        req.dateToCheck = Date.today().addDays(1);

        Test.startTest();
        List<CheckSmartCityWeather.WeatherResult> results = CheckSmartCityWeather.getWeatherForecast(
            new List<CheckSmartCityWeather.WeatherRequest>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Hyderabad', results[0].cityName);
        System.assertEquals(31.0, results[0].temperatureC);
        System.assert(results[0].travelAdvisory.contains('Charminar'));

        List<CheckSmartCityWeather.WeatherResult> emptyRes = CheckSmartCityWeather.getWeatherForecast(null);
        System.assertEquals(0, emptyRes.size());
    }
}
