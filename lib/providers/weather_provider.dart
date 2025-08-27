import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../models/activity_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../services/activity_advisor_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();
  final ActivityAdvisorService _activityService = ActivityAdvisorService();
  
  Weather? _currentWeather;
  List<WeatherForecast>? _hourlyForecast;
  List<DailyForecast>? _dailyForecast;
  List<ActivitySuggestion>? _recommendations;
  List<WeekendActivityPlan>? _weekendPlans;
  String? _clothingAdvice;
  String? _healthAdvice;
  
  bool _isLoading = false;
  String? _error;
  String _currentCity = 'London'; // Default city
  List<String> _savedCities = [];
  
  // Getters
  Weather? get currentWeather => _currentWeather;
  List<WeatherForecast>? get hourlyForecast => _hourlyForecast;
  List<DailyForecast>? get dailyForecast => _dailyForecast;
  List<ActivitySuggestion>? get recommendations => _recommendations;
  List<WeekendActivityPlan>? get weekendPlans => _weekendPlans;
  String? get clothingAdvice => _clothingAdvice;
  String? get healthAdvice => _healthAdvice;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentCity => _currentCity;
  List<String> get savedCities => _savedCities;
  
  WeatherProvider() {
    loadSavedCities();
    loadWeatherData();
  }
  
  Future<void> loadSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    _savedCities = prefs.getStringList('saved_cities') ?? [];
    _currentCity = prefs.getString('current_city') ?? 'London';
    notifyListeners();
  }
  
  Future<void> saveCityToPreferences(String city) async {
    final prefs = await SharedPreferences.getInstance();
    if (!_savedCities.contains(city)) {
      _savedCities.add(city);
      await prefs.setStringList('saved_cities', _savedCities);
    }
    _currentCity = city;
    await prefs.setString('current_city', city);
    notifyListeners();
  }
  
  Future<void> removeCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    _savedCities.remove(city);
    await prefs.setStringList('saved_cities', _savedCities);
    notifyListeners();
  }
  
  Future<void> loadWeatherData({String? city}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      if (city != null) {
        _currentCity = city;
        await saveCityToPreferences(city);
      }
      
      // Get current weather
      _currentWeather = await _weatherService.getCurrentWeather(_currentCity);
      
      // Get forecast
      _hourlyForecast = await _weatherService.getWeatherForecast(_currentCity);
      
      // Process daily forecast
      if (_hourlyForecast != null) {
        _dailyForecast = _weatherService.processDailyForecasts(_hourlyForecast!);
      }
      
      // Get activity recommendations
      if (_currentWeather != null) {
        _recommendations = _activityService.getRecommendations(_currentWeather!);
        _clothingAdvice = _activityService.getClothingRecommendation(_currentWeather!);
        _healthAdvice = _activityService.getHealthAdvice(_currentWeather!);
      }
      
      // Get weekend activity plans
      if (_dailyForecast != null) {
        _weekendPlans = _activityService.getWeekendActivityPlans(_dailyForecast!);
      }
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadWeatherByLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      Position? position = await _locationService.getCurrentLocation();
      
      if (position != null) {
        // Get city name from coordinates
        String? cityName = await _locationService.getCityNameFromCoordinates(
          position.latitude,
          position.longitude,
        );
        
        if (cityName != null) {
          _currentCity = cityName;
          await saveCityToPreferences(cityName);
        }
        
        // Get current weather by coordinates
        _currentWeather = await _weatherService.getCurrentWeatherByCoordinates(
          position.latitude,
          position.longitude,
        );
        
        // Get forecast by coordinates
        _hourlyForecast = await _weatherService.getWeatherForecastByCoordinates(
          position.latitude,
          position.longitude,
        );
        
        // Process daily forecast
        if (_hourlyForecast != null) {
          _dailyForecast = _weatherService.processDailyForecasts(_hourlyForecast!);
        }
        
        // Get activity recommendations
        if (_currentWeather != null) {
          _recommendations = _activityService.getRecommendations(_currentWeather!);
          _clothingAdvice = _activityService.getClothingRecommendation(_currentWeather!);
          _healthAdvice = _activityService.getHealthAdvice(_currentWeather!);
        }
        
        // Get weekend activity plans
        if (_dailyForecast != null) {
          _weekendPlans = _activityService.getWeekendActivityPlans(_dailyForecast!);
        }
      } else {
        _error = 'Unable to get your location. Please enable location services.';
      }
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> refreshWeather() async {
    await loadWeatherData();
  }
  
  String getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
  
  String getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  // Activity helper methods
  List<ActivitySuggestion> getActivitiesByCategory(ActivityCategory category) {
    if (_currentWeather != null) {
      return _activityService.getActivitiesByCategory(_currentWeather!, category);
    }
    return [];
  }

  List<ActivitySuggestion> getIndoorAlternatives() {
    if (_currentWeather != null) {
      return _activityService.getIndoorAlternatives(_currentWeather!);
    }
    return [];
  }

  // Check if API key is configured
  bool get isApiKeyConfigured => _weatherService.isApiKeyConfigured;

  // Clear all caches
  Future<void> clearAllCaches() async {
    await _weatherService.clearCache();
    await _locationService.clearLocationCache();
    notifyListeners();
  }

  // Get weather summary for quick view
  String get weatherSummary {
    if (_currentWeather == null) return 'No weather data';
    
    final weather = _currentWeather!;
    return '${weather.temperatureString} • ${weather.descriptionCapitalized}';
  }

  // Check if weekend plans are available
  bool get hasWeekendPlans => _weekendPlans != null && _weekendPlans!.isNotEmpty;

  // Get next weekend day
  WeekendActivityPlan? get nextWeekendPlan {
    if (_weekendPlans == null || _weekendPlans!.isEmpty) return null;
    
    final now = DateTime.now();
    for (final plan in _weekendPlans!) {
      if (plan.date.isAfter(now) || _isSameDay(plan.date, now)) {
        return plan;
      }
    }
    return _weekendPlans!.first;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}
