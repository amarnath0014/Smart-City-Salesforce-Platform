import { LightningElement, track } from 'lwc';
import getWeather from '@salesforce/apex/SmartCityWeatherService.getWeather';
import generateSmartItinerary from '@salesforce/apex/SmartCityGuest360Controller.generateSmartItinerary';
import getExplorerItems from '@salesforce/apex/SmartCityExplorerController.getExplorerItems';

export default class SmartCityAiConcierge extends LightningElement {
    @track userInput = '';
    @track isThinking = false;
    @track messages = [
        {
            id: 'init-1',
            sender: 'Agentforce Concierge',
            text: 'Hello! I am your autonomous Smart City & Resort Concierge, powered by Agentforce 2.0 reasoning. How may I assist your travel, luxury stay, or transit planning today?',
            time: 'Just now',
            containerClass: 'msg-row bot',
            bubbleClass: 'msg-bubble bot'
        }
    ];

    get isSendDisabled() {
        return this.isThinking || !this.userInput.trim();
    }

    handleInputChange(event) {
        this.userInput = event.target.value;
    }

    handleSendMessage() {
        const text = this.userInput.trim();
        if (!text || this.isThinking) return;

        this.addMessage('You', text, 'user');
        this.userInput = '';
        this.processQuery(text);
    }

    handleWeatherChip() {
        this.addMessage('You', 'What is the weather and travel forecast in Goa?', 'user');
        this.processWeather('Goa');
    }

    handleItineraryChip() {
        this.addMessage('You', 'Please generate a personalized 2-Day itinerary for Hyderabad.', 'user');
        this.processItinerary('Hyderabad', 2);
    }

    handleHotelsChip() {
        this.addMessage('You', 'Show me the top 5-star luxury heritage resorts.', 'user');
        this.processHotels();
    }

    handleTransitChip() {
        this.addMessage('You', 'How do I dispatch an airport EV transfer?', 'user');
        this.processTransit();
    }

    processQuery(query) {
        const lower = query.toLowerCase();
        if (lower.includes('weather') || lower.includes('climate') || lower.includes('temperature') || lower.includes('rain')) {
            let city = 'Hyderabad';
            if (lower.includes('goa')) city = 'Goa';
            else if (lower.includes('jaipur')) city = 'Jaipur';
            else if (lower.includes('bengaluru') || lower.includes('bangalore')) city = 'Bengaluru';
            this.processWeather(city);
        } else if (lower.includes('itinerary') || lower.includes('plan') || lower.includes('trip') || lower.includes('schedule')) {
            let city = 'Hyderabad';
            if (lower.includes('jaipur')) city = 'Jaipur';
            else if (lower.includes('goa')) city = 'Goa';
            this.processItinerary(city, 2);
        } else if (lower.includes('hotel') || lower.includes('stay') || lower.includes('room') || lower.includes('resort')) {
            this.processHotels();
        } else if (lower.includes('transit') || lower.includes('car') || lower.includes('cab') || lower.includes('driver') || lower.includes('transport')) {
            this.processTransit();
        } else {
            this.isThinking = true;
            setTimeout(() => {
                this.isThinking = false;
                this.addMessage(
                    'Agentforce Concierge',
                    `I have analyzed your request: "${query}". You can query live weather telemetry, generate AI multi-day itineraries, explore luxury hotel suites, or schedule EV fleet transit. Click any quick action above to explore!`,
                    'bot'
                );
            }, 700);
        }
    }

    processWeather(city) {
        this.isThinking = true;
        getWeather({ cityName: city })
            .then(result => {
                this.isThinking = false;
                const text = `Current weather in ${result.cityName} is ${result.tempC}°C (${result.tempF}°F) with ${result.condition}. Humidity is ${result.humidity}% with wind at ${result.windKm} km/h.`;
                this.addMessage('Agentforce Concierge', text, 'bot', result.travelAdvisory);
            })
            .catch(error => {
                this.isThinking = false;
                this.addMessage('Agentforce Concierge', 'Telemetry service temporarily unavailable for this destination.', 'bot');
            });
    }

    processItinerary(city, days) {
        this.isThinking = true;
        generateSmartItinerary({ contactId: null, destinationName: city, numDays: days })
            .then(itineraryText => {
                this.isThinking = false;
                this.addMessage('Agentforce Concierge', itineraryText, 'bot');
            })
            .catch(error => {
                this.isThinking = false;
                this.addMessage('Agentforce Concierge', 'Could not generate itinerary at this time.', 'bot');
            });
    }

    processHotels() {
        this.isThinking = true;
        getExplorerItems({ itemType: 'Hotels', searchTerm: '', category: '', maxPrice: 50000 })
            .then(hotels => {
                this.isThinking = false;
                if (hotels && hotels.length > 0) {
                    let hotelNames = hotels.slice(0, 3).map(h => `• ${h.name} (${h.category}) - ₹${h.price.toLocaleString('en-IN')}/night`).join('\n');
                    this.addMessage(
                        'Agentforce Concierge',
                        `Here are the premier verified luxury properties in our database:\n\n${hotelNames}\n\nAll properties feature guaranteed non-overlapping room availability and VIP concierge access.`,
                        'bot'
                    );
                } else {
                    this.addMessage('Agentforce Concierge', 'No hotels currently matched the query filter.', 'bot');
                }
            })
            .catch(error => {
                this.isThinking = false;
                this.addMessage('Agentforce Concierge', 'Unable to retrieve hotel inventory.', 'bot');
            });
    }

    processTransit() {
        this.isThinking = true;
        setTimeout(() => {
            this.isThinking = false;
            this.addMessage(
                'Agentforce Concierge',
                'To dispatch an EV Airport Transit:\n1. Choose your pick-up terminal and hotel destination.\n2. Our automated dispatch flow verifies vehicle capacity and driver license availability.\n3. A certified chauffeur (e.g. Master Chauffeur Rajiv, 5.0★) will be assigned with real-time SMS/telemetry notification.',
                'bot'
            );
        }, 600);
    }

    addMessage(sender, text, type, advisory = null) {
        const now = new Date();
        const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
        this.messages = [
            ...this.messages,
            {
                id: `msg-${Date.now()}-${Math.random()}`,
                sender,
                text,
                time: timeStr,
                containerClass: type === 'user' ? 'msg-row user' : 'msg-row bot',
                bubbleClass: type === 'user' ? 'msg-bubble user' : 'msg-bubble bot',
                hasAdvisory: !!advisory,
                advisory
            }
        ];
    }

    resetChat() {
        this.messages = [
            {
                id: 'init-1',
                sender: 'Agentforce Concierge',
                text: 'Conversation reset. How can I assist you with your Smart City travel, luxury lodging, dining, or fleet dispatch today?',
                time: 'Just now',
                containerClass: 'msg-row bot',
                bubbleClass: 'msg-bubble bot'
            }
        ];
    }
}
