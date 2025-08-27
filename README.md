# Weather Advisor App 🌤️

A comprehensive Flutter application that provides real-time weather forecasts and intelligent activity suggestions to help users make better daily decisions based on weather conditions.

## 🚀 Features

### Core Weather Features
- **Real-time Weather Data**: Current weather conditions with detailed metrics
- **5-Day Forecast**: Extended weather predictions with daily and hourly breakdowns
- **Location Support**: GPS-based location detection and manual city search
- **Weather Details**: Temperature, humidity, wind speed, pressure, visibility, UV index
- **Sunrise/Sunset Times**: Daily solar schedule information

### Activity Recommendation System
- **Smart Suggestions**: Weather-based activity recommendations
- **Weekend Planning**: Special activity plans for weekends and upcoming days
- **Category-based Activities**: Organized by outdoor, indoor, sports, fitness, social, etc.
- **Seasonal Adaptability**: Activities suitable for different weather conditions
- **Health & Clothing Advice**: Personalized recommendations based on current conditions

### User Experience
- **Beautiful UI**: Modern, weather-adaptive interface with dynamic gradients
- **Responsive Design**: Optimized for different screen sizes
- **Offline Caching**: Smart caching for improved performance
- **Pull-to-Refresh**: Easy data refresh with swipe gesture
- **Error Handling**: Graceful error states with retry options

## 🛠️ Technical Stack

- **Framework**: Flutter 3.8+
- **State Management**: Provider pattern
- **Architecture**: Clean architecture with separation of concerns
- **API**: OpenWeatherMap API for weather data
- **Location**: GPS and geocoding services
- **Storage**: SharedPreferences for caching and user preferences
- **UI**: Material Design with custom theming

## 📂 Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models
│   ├── weather_model.dart            # Weather data structures
│   └── activity_model.dart           # Activity recommendation models
├── services/                          # Business logic
│   ├── weather_service.dart          # Weather API integration
│   ├── location_service.dart         # Location services
│   └── activity_advisor_service.dart # Activity recommendation engine
├── providers/                         # State management
│   └── weather_provider.dart         # Weather state provider
├── screens/                           # UI screens
│   └── home_screen.dart              # Main weather screen
├── widgets/                           # Reusable UI components
│   └── weather_widgets.dart          # Weather-specific widgets
└── utils/                            # Utilities
    └── app_theme.dart                # App theming and styles
```

## 🚦 Getting Started

### Prerequisites
- Flutter SDK 3.8.1 or higher
- Dart SDK 2.19.0 or higher
- Android Studio / VS Code with Flutter plugins
- OpenWeatherMap API key (free registration required)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd weather_advisor_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API Key**
   - Get your free API key from [OpenWeatherMap](https://openweathermap.org/api)
   - Replace `YOUR_API_KEY_HERE` in `lib/services/weather_service.dart` with your actual API key

4. **Run the app**
   ```bash
   flutter run
   ```

### API Key Setup

1. Visit [OpenWeatherMap API](https://openweathermap.org/api)
2. Sign up for a free account
3. Generate an API key
4. Open `lib/services/weather_service.dart`
5. Replace the placeholder with your API key:
   ```dart
   static const String _apiKey = 'your_actual_api_key_here';
   ```

## 🎯 Key Features Implemented

✅ **Weather Data Models** - Comprehensive data structures for weather information
✅ **Activity Recommendation Engine** - Smart activity suggestions based on weather
✅ **Weather Service** - API integration with caching and error handling
✅ **Location Services** - GPS and geocoding with permission handling
✅ **State Management** - Provider pattern for reactive UI
✅ **Custom Widgets** - Reusable weather and activity components
✅ **Responsive UI** - Weather-adaptive themes and layouts
✅ **Weekend Planning** - Special activity recommendations for weekends

## 🎨 UI Components

### Weather Display
- Dynamic background gradients based on weather conditions
- Large temperature display with weather icons
- Detailed metrics in organized cards
- Tabbed interface for Details, Forecast, and Activities

### Activity Suggestions
- Card-based activity recommendations
- Category-based organization
- Helpful tips and safety advice
- Weekend-specific planning

### Forecast Views
- Hourly forecast with horizontal scrolling
- 5-day daily forecast summary
- Temperature ranges and precipitation probability

## 📱 App Usage

1. **First Launch**: The app will request location permission for GPS-based weather
2. **Weather Display**: View current conditions, forecasts, and detailed metrics
3. **Activity Suggestions**: Browse weather-appropriate activity recommendations
4. **Location**: Use GPS or search for cities manually
5. **Refresh**: Pull down to refresh weather data

## 🔧 Configuration

### API Configuration
- Replace the API key in `weather_service.dart`
- The app uses OpenWeatherMap's free tier (60 calls/minute)

### Customization
- Modify activity suggestions in `activity_model.dart`
- Adjust cache timeouts in service files
- Customize themes in `app_theme.dart`

## 🚨 Important Notes

- **API Key Required**: You must obtain and configure your own OpenWeatherMap API key
- **Location Permission**: GPS features require location permission
- **Internet Connection**: Real-time data requires internet connectivity
- **Cache Fallback**: App uses cached data when offline

## 🔄 Future Enhancements

- Search screen for manual city selection
- Settings screen for user preferences
- Weather alerts and notifications
- Extended forecast periods
- User activity preferences
- Social sharing features

## 📄 License

This project is licensed under the MIT License.

---

**Made with ❤️ and Flutter**

*Weather Advisor - Making weather-informed decisions easier, one forecast at a time.*
