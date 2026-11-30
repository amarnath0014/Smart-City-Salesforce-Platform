import { LightningElement, track, wire } from 'lwc';
import getWeather from '@salesforce/apex/SmartCityWeatherService.getWeather';

export default class SmartCityWeatherCard extends LightningElement {
    @track selectedCity = 'Hyderabad';
    @track unit = 'C'; // 'C' or 'F'
    @track weatherData;
    @track isLoading = false;

    @wire(getWeather, { cityName: '$selectedCity' })
    wiredWeather({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.weatherData = data;
        } else if (error) {
            console.error('Error fetching weather:', error);
        }
    }

    get isCelsius() {
        return this.unit === 'C';
    }

    get currentUnit() {
        return this.isCelsius ? '°C' : '°F';
    }

    get unitToggleLabel() {
        return this.isCelsius ? 'Switch to °F' : 'Switch to °C';
    }

    get displayedTemp() {
        if (!this.weatherData) return '--';
        return this.isCelsius ? this.weatherData.tempC : this.weatherData.tempF;
    }

    get forecastList() {
        if (!this.weatherData || !this.weatherData.forecast) return [];
        return this.weatherData.forecast.map(f => {
            let temp = f.tempC;
            if (!this.isCelsius) {
                temp = ((f.tempC * 9 / 5) + 32).toFixed(1);
            }
            return {
                ...f,
                displayTemp: `${temp}${this.currentUnit}`
            };
        });
    }

    get hyderabadVariant() {
        return this.selectedCity === 'Hyderabad' ? 'brand' : 'neutral';
    }
    get jaipurVariant() {
        return this.selectedCity === 'Jaipur' ? 'brand' : 'neutral';
    }
    get goaVariant() {
        return this.selectedCity === 'Goa' ? 'brand' : 'neutral';
    }
    get blrVariant() {
        return this.selectedCity === 'Bengaluru' ? 'brand' : 'neutral';
    }

    selectHyderabad() {
        this.selectedCity = 'Hyderabad';
        this.isLoading = true;
    }
    selectJaipur() {
        this.selectedCity = 'Jaipur';
        this.isLoading = true;
    }
    selectGoa() {
        this.selectedCity = 'Goa';
        this.isLoading = true;
    }
    selectBengaluru() {
        this.selectedCity = 'Bengaluru';
        this.isLoading = true;
    }

    toggleUnit() {
        this.unit = this.unit === 'C' ? 'F' : 'C';
    }
}
