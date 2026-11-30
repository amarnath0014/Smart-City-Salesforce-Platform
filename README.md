# 🏙️ Smart City Tourism, Hotel, Food, Transport & Guest Service Platform
### *A Unified Full-Stack Hospitality & Municipal Ecosystem on Salesforce*
**Developed by Amarnath Reddy**

<p align="center">
  <img src="assets/logo.jpg" alt="Smart City Logo" width="220" style="border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Salesforce%20DX%20v60.0-blue.svg?logo=salesforce" alt="Salesforce DX" />
  <img src="https://img.shields.io/badge/AI%20Engine-Agentforce%202.0-orange.svg?logo=salesforce" alt="Agentforce 2.0" />
  <img src="https://img.shields.io/badge/Tests-35%2F35%20Passed%20(100%25)-brightgreen.svg" alt="Tests 100% Pass" />
  <img src="https://img.shields.io/badge/Coverage-92%25%20Org--Wide-green.svg" alt="Code Coverage" />
  <img src="https://img.shields.io/badge/Front--End-100%25%20Native%20LWC-purple.svg" alt="Native LWC" />
  <img src="https://img.shields.io/badge/Messaging-Lightning%20Message%20Service-informational.svg" alt="LMS" />
</p>

---

## 🌟 Why I Built This

Whenever you travel to major cultural and tourist hubs like Hyderabad, Jaipur, Goa, or Bengaluru, the experience is often frustratingly fragmented. Tourists juggle four or five different apps—one for monument tickets, another for hotel reservations, a third for local cabs, and another for finding good food. Meanwhile, city tourism boards and hospitality providers operate in complete silos with disconnected spreadsheets and legacy databases.

I built this project to prove that an entire municipal and hospitality ecosystem can run seamlessly under one unified, real-time operating hub on Salesforce.

The platform unites **five core domains**:
1. 🏛️ **Tourism & Sights**: Landmark cataloging, scheduled visitor capacity, and instant ticketing across 4 smart cities (*Hyderabad, Jaipur, Goa, Bengaluru*).
2. 🏨 **Hospitality & Resorts**: Multi-property management, room inventory, non-overlapping reservation engine with mathematical collision prevention, and VIP high-value approvals.
3. 🍽️ **Culinary & Fine Dining**: Restaurant discovery, multi-course regional menus, dietary preferences, and automated table bookings.
4. 🚗 **Smart Fleet Transit**: On-demand and pre-scheduled transfers with electric sedans, luxury cruisers, and certified chauffeur assignments.
5. 🛎️ **Omnichannel Guest Care**: 360-degree guest profiles, dynamic loyalty tier computing, automated triage, and event-driven urgent alerting via Salesforce Platform Events.
6. 🤖 **Autonomous AI Concierge**: Built with Salesforce's latest **Agentforce 2.0**, featuring grounded reasoning, destination weather telemetry, and deterministic safety guardrails.

---

## 🎥 Live Platform Demo Walkthrough

Watch the full **1080p Full HD walkthrough** recorded directly inside the live Salesforce org (covering the 100% Native LWC Explorer, exact GPS mapping, Quick Tour Booking, Destination Weather Radar, Guest 360 Loyalty, Agentforce AI Concierge, and the Live Executive Command Center Dashboard):

- 🎬 **Subtitled Screen Recording (MP4)**: [`demo/Smart_City_Demo_Subtitled.mp4`](demo/Smart_City_Demo_Subtitled.mp4) *(1m 45s, 1080p HD)*
- 💻 **Interactive Feature Simulator**: [`demo/Smart_City_Demo_Simulator.html`](demo/Smart_City_Demo_Simulator.html)

---

## 🏆 Benchmark Reference Parity

To ensure this project reflects modern, production-grade Salesforce patterns, I benchmarked it against Salesforce's two flagship developer reference applications:

### 1. **Coral Cloud Resorts Parity** ([trailheadapps/coral-cloud](https://github.com/trailheadapps/coral-cloud.git))
- **Destination Weather Radar**: Multi-city live meteorological telemetry with Celsius/Fahrenheit toggle and contextual AI travel advisories (`SmartCityWeatherService.cls`).
- **Agentforce Invocable Actions**: Invocable methods for weather forecasting, room availability checks, and tour bookings (`CheckSmartCityWeather.cls`, `TouristServiceAction.cls`).
- **Guest 360 & Loyalty Engine**: Computes VIP Platinum, Gold, and Silver loyalty tiers, tracks lifetime spend, and generates personalized cross-domain recommendations (`SmartCityGuest360Controller.cls`).
- **Autonomous AI Concierge Assistant**: Interactive conversational chat widget with prompt chips and simulated reasoning indicators (`smartCityAiConcierge`).

### 2. **Dreamhouse LWC Parity** ([trailheadapps/dreamhouse-lwc](https://github.com/trailheadapps/dreamhouse-lwc.git))
- **100% Native LWC Architecture**: Zero legacy Aura wrappers; future-proof Shadow DOM implementation.
- **Lightning Message Service (LMS)**: Decoupled client-side pub/sub message channel (`SmartCityMessageChannel`).
- **Interactive Geolocation Map**: Real-time geolocation coordinates plotted via `lightning-map` with dynamic pin re-centering.
- **Live Tour Booking Modal**: Instant ticket reservation modal with live total cost computation ($Visitors \times Entry\ Fee$) and Toast alerts.

---

## 📐 System Architecture

```mermaid
graph TD
    subgraph UI["Presentation & Experience Layer (LWC + LMS)"]
        Hub["Smart City Experience Hub (Lightning App)"]
        Explorer["smartCityExplorerApp (Master Scoped Tabset)"]
        Filter["smartCityFilter"]
        TileList["smartCityTileList"]
        Detail["smartCityDetailSummary (Booking Modal)"]
        Map["smartCityMap (Interactive Geolocation)"]
        Weather["smartCityWeatherCard (Meteorological Radar)"]
        GuestCard["smartCityGuestProfileCard (Guest 360)"]
        Concierge["smartCityAiConcierge (Autonomous Agent)"]
    end

    subgraph LMS_BUS["Client-Side Message Bus"]
        LMC["SmartCityMessageChannel (LMS)"]
    end

    subgraph AI["Agentforce 2.0 Autonomous AI Layer"]
        Atlas["Atlas-Style Grounded Reasoning Engine"]
        ConciergeTopic["Tourism Concierge Topic"]
        HotelTopic["Hotel Booking Topic"]
        TransitTopic["Transport Dispatch Topic"]
        Guardrails["Date Sanity & Capacity Guardrails"]
        Invocables["Invocable Actions (@InvocableMethod)"]
    end

    subgraph Apex["Core Business Logic & Computation Engine"]
        WeatherSvc["SmartCityWeatherService.cls"]
        GuestSvc["SmartCityGuest360Controller.cls"]
        ExplorerCtrl["SmartCityExplorerController.cls"]
        AvailSvc["RoomAvailabilityService.cls"]
        Handler["HotelReservationTriggerHandler.cls"]
        Trigger["HotelReservationTrigger.trigger"]
        Approval["VIP High-Value Approval (>= ₹50,000)"]
    end

    subgraph Automation["Event-Driven & Declarative Automations"]
        PE["Smart_City_Alert__e (Platform Event)"]
        Flow1["Transport Auto-Assign Flow"]
        Flow2["Urgent Alert Publisher Flow"]
        Flow3["Alert Subscriber Task Flow"]
        Flow4["Reservation Auto-Status Flow"]
    end

    subgraph Data["Relational Data Architecture (13 Custom + 2 Extended Standard)"]
        Dest["Tourism_Destination__c"]
        Attr["Tourism_Attraction__c"]
        TBook["Tourism_Booking__c"]
        Hotel["Hotel__c"]
        Room["Room__c"]
        HRes["Hotel_Reservation__c"]
        Rest["Restaurant__c"]
        Menu["Menu_Item__c"]
        RRes["Restaurant_Reservation__c"]
        Veh["Vehicle__c"]
        Driver["Driver__c"]
        TReq["Transport_Request__c"]
        GSR["Guest_Service_Request__c"]
        Contact["Contact (Tourists)"]
        CaseObj["Case (Incidents)"]
    end

    UI --> LMS_BUS
    LMS_BUS --> UI
    UI --> Apex
    AI --> Invocables
    Invocables --> Apex
    Apex --> Automation
    Automation --> Data
    Data --> Apex
```

---

## 🗄️ Relational Data Schema

The platform implements **13 Custom Objects** and extends **2 Standard Objects** with strict master-detail containment and relational audit integrity:

| # | Object API Name | Type | Key Relationships / Purpose |
| :-: | :--- | :--- | :--- |
| **1** | `Tourism_Destination__c` | Catalog Parent | Destination hubs (Hyderabad, Jaipur, Goa, Bengaluru) |
| **2** | `Tourism_Attraction__c` | Master-Detail Child | Sights and monuments; roll-up metrics to Destination |
| **3** | `Tourism_Booking__c` | Transaction (AutoNumber) | Lookup to `Contact` & `Attraction`; formula total cost |
| **4** | `Hotel__c` | Catalog Parent | Multi-star luxury hotels, resorts, and palatial stays |
| **5** | `Room__c` | Master-Detail Child | Property-to-room containment; nightly rates & guest capacity |
| **6** | `Hotel_Reservation__c` | Transaction (AutoNumber) | Guarded by mathematical collision prevention trigger |
| **7** | `Restaurant__c` | Catalog Parent | Fine dining and regional culinary catalog |
| **8** | `Menu_Item__c` | Master-Detail Child | Restaurant-to-dish catalog with dietary tags & pricing |
| **9** | `Restaurant_Reservation__c`| Transaction (AutoNumber) | Table bookings with guest counts & dietary notes |
| **10**| `Vehicle__c` | Fleet Catalog | EV sedans, royal SUV cruisers, coastal vans |
| **11**| `Driver__c` | Staff Catalog | Chauffeur ratings, licensing status, and assignments |
| **12**| `Transport_Request__c` | Transaction (AutoNumber) | Auto-dispatched transit with capacity validation |
| **13**| `Guest_Service_Request__c`| Support Transaction | Service requests; triggers `Smart_City_Alert__e` on urgent priority |
| **14**| `Contact` *(Extended)* | Standard Object | Custom fields: `Tourist_Type__c`, `City_of_Origin__c`, `Preferred_Language__c` |
| **15**| `Case` *(Extended)* | Standard Object | Custom fields: `Service_Area__c`, `Related_Hotel_Reservation__c`, `Related_Transport_Request__c` |

---

## 💻 Lightning Web Components (LWC) Directory

| Component Name | Purpose & Capabilities |
| :--- | :--- |
| **`smartCityExplorerApp`** | Master scoped tabset composite orchestrating the Explorer Gallery, Weather Radar, Guest 360, and AI Concierge. |
| **`smartCityFilter`** | Dual-domain toggle (Attractions vs. Hotels), keyword search with debounce, category picklist, and currency slider in ₹. Publishes to LMS. |
| **`smartCityTileList`** | Reactive wire consumer subscribed to LMS filter events; renders responsive card grid and auto-primes the detail spotlight. |
| **`smartCityTile`** | Presentation card rendering experience icons, ₹ pricing badges, star ratings, and city tags. Emits selection DOM event. |
| **`smartCityDetailSummary`** | Record spotlight view with instant record navigation and a **Quick Book Tour** modal with live cost calculation and Toast alerts. |
| **`smartCityMap`** | Dynamic geolocation locator using `<lightning-map>`; automatically re-centers and pins locations upon tile selection. |
| **`smartCityWeatherCard`** | Live meteorological radar with °C/°F toggle, humidity, wind velocity, UV index, 3-day forecast, and Agentforce Travel Advisories. |
| **`smartCityGuestProfileCard`** | Unified Guest 360 card computing VIP Platinum/Gold/Silver loyalty tiers, total spend in ₹, and personalized experience recommendations. |
| **`smartCityAiConcierge`** | Conversational Agentforce AI assistant with quick action prompt chips and real-time reasoning feedback. |

---

## 🧪 Verification & Unit Test Suite

The platform adheres to strict test-driven development with **100% Pass Rate** across all business, UI, and AI domains:

```
=== Test Summary
Outcome:              Passed
Tests Ran:            35
Pass Rate:            100%
Fail Rate:            0%
Org-Wide Coverage:    92%

=== Test Classes Breakdown
• SmartCityWeatherServiceTest:        100% Coverage (Passed 2/2)
• SmartCityGuest360ControllerTest:    95% Coverage  (Passed 5/5)
• SmartCityExplorerControllerTest:    100% Coverage (Passed 4/4)
• RoomAvailabilityServiceTest:        100% Coverage (Passed 3/3)
• HotelReservationTriggerTest:        100% Trigger, 95% Handler (Passed 5/5)
• TouristServiceActionTest:           84% Coverage  (Passed 5/5)
• AgentforceReasoningServiceTest:     90% Coverage  (Passed 5/5)
```

---

## 🚀 Quick Start / Deployment Instructions

### Prerequisites
- [Salesforce CLI (`sf`)](https://developer.salesforce.com/tools/salesforcecli) installed (`sf --version` $\ge$ 2.50.0).
- An authorized Salesforce Developer Edition or Scratch Org.

### 1. Clone the Repository
```bash
git clone https://github.com/amarnath0014/Smart-City-Salesforce-Platform.git
cd Smart-City-Salesforce-Platform
```

### 2. Authorize Your Salesforce Org
```bash
sf org login web -a SmartCity
```

### 3. Deploy Source Metadata
```bash
sf project deploy start -o SmartCity
```

### 4. Assign the Administrator Permission Set
```bash
sf org assign permset -n Smart_City_Admin_Access -o SmartCity
```

### 5. Seed Comprehensive Sample Data
```bash
sf apex run -f scratch/seed_comprehensive_smart_city_data.apex -o SmartCity
```

### 6. Run the Unit Test Suite
```bash
sf apex test run -l RunLocalTests -o SmartCity --wait 10
```

### 7. Open the Application
```bash
sf org open -p /lightning/app/c__Smart_City_Experience_Hub -o SmartCity
```

---

## 📚 Complete Project Documentation

- 📖 **Full Engineering Walkthrough (Markdown)**: [`DOCUMENTATION.md`](DOCUMENTATION.md) *(Detailed narrative covering why I built it, how the schema evolved, collision algorithms, Agentforce guardrails, and technical viva defense)*
- 📄 **Master Engineering Manual (Word Document)**: [`Smart_City_Platform_Master_Manual.docx`](Smart_City_Platform_Master_Manual.docx) *(480 KB formatted document with embedded branding, data tables, code listings, and interview Q&A)*

---

## 📄 License
This project is open-source and available under the MIT License.
