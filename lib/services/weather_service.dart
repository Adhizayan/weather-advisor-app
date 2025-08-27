import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class WeatherService {
  // Use OpenWeatherMap API - You need to get your own API key from https://openweathermap.org/api
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your actual API key
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const Duration _cacheTimeout = Duration(minutes: 30);

  Future<Weather> getCurrentWeather(String cityName) async {
    try {
      // Check cache first
      final cachedWeather = await _getCachedWeather(cityName);
      if (cachedWeather != null) {
        return cachedWeather;
      }

      final url = Uri.parse(
          '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric');
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Connection timeout'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final weather = Weather.fromJson(data);
        await _cacheWeather(cityName, weather);
        return weather;
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else {
        throw Exception('Failed to load weather data (${response.statusCode})');
      }
    } catch (e) {
      if (e.toString().contains('City not found') || 
          e.toString().contains('Invalid API key') ||
          e.toString().contains('Connection timeout')) {
        rethrow;
      }
      throw Exception('Network error: Please check your connection');
    }
  }

  Future<Weather> getCurrentWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
          '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric');
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Weather.fromJson(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error getting weather data: $e');
    }
  }

  Future<List<WeatherForecast>> getWeatherForecast(String cityName) async {
    try {
      final url = Uri.parse(
          '$_baseUrl/forecast?q=$cityName&appid=$_apiKey&units=metric');
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> forecastList = data['list'];
        
        return forecastList
            .map((item) => WeatherForecast.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error getting forecast data: $e');
    }
  }

  Future<List<WeatherForecast>> getWeatherForecastByCoordinates(
      double lat, double lon) async {
    try {
      final url = Uri.parse(
          '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric');
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> forecastList = data['list'];
        
        return forecastList
            .map((item) => WeatherForecast.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error getting forecast data: $e');
    }
  }

  List<DailyForecast> processDailyForecasts(List<WeatherForecast> forecasts) {
    Map<String, List<WeatherForecast>> groupedByDay = {};
    
    for (var forecast in forecasts) {
      String dateKey = '${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}';
      if (!groupedByDay.containsKey(dateKey)) {
        groupedByDay[dateKey] = [];
      }
      groupedByDay[dateKey]!.add(forecast);
    }

    List<DailyForecast> dailyForecasts = [];
    
    groupedByDay.forEach((dateKey, dayForecasts) {
      if (dayForecasts.isNotEmpty) {
        double minTemp = dayForecasts
            .map((f) => f.minTemp)
            .reduce((a, b) => a < b ? a : b);
        double maxTemp = dayForecasts
            .map((f) => f.maxTemp)
            .reduce((a, b) => a > b ? a : b);
        
        // Get the most common weather condition for the day
        Map<String, int> conditionCount = {};
        for (var forecast in dayForecasts) {
          conditionCount[forecast.mainCondition] = 
              (conditionCount[forecast.mainCondition] ?? 0) + 1;
        }
        
        String mainCondition = conditionCount.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key;
        
        // Find forecast matching main condition for icon and description
        var representativeForecast = dayForecasts.firstWhere(
          (f) => f.mainCondition == mainCondition,
          orElse: () => dayForecasts.first,
        );
        
        double avgPop = dayForecasts
            .map((f) => f.pop)
            .reduce((a, b) => a + b) / dayForecasts.length;
        
        dailyForecasts.add(DailyForecast(
          date: dayForecasts.first.dateTime,
          minTemp: minTemp,
          maxTemp: maxTemp,
          description: representativeForecast.description,
          mainCondition: mainCondition,
          icon: representativeForecast.icon,
          pop: avgPop,
          hourlyForecasts: dayForecasts,
        ));
      }
    });
    
    dailyForecasts.sort((a, b) => a.date.compareTo(b.date));
    return dailyForecasts.take(5).toList(); // Return 5-day forecast
  }

  // Cache management methods
  Future<void> _cacheWeather(String cityName, Weather weather) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'weather_$cityName';
      final timestampKey = 'weather_timestamp_$cityName';
      
      await prefs.setString(cacheKey, jsonEncode(weather.toJson()));
      await prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Ignore cache errors, just log them
      print('Failed to cache weather data: $e');
    }
  }

  Future<Weather?> _getCachedWeather(String cityName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'weather_$cityName';
      final timestampKey = 'weather_timestamp_$cityName';
      
      final cachedData = prefs.getString(cacheKey);
      final timestamp = prefs.getInt(timestampKey);
      
      if (cachedData != null && timestamp != null) {
        final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final now = DateTime.now();
        
        if (now.difference(cacheTime) < _cacheTimeout) {
          final data = jsonDecode(cachedData);
          return Weather.fromJson(data);
        }
      }
      
      return null;
    } catch (e) {
      // If there's any error with cache, return null to fetch fresh data
      return null;
    }
  }

  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('weather_'));
      for (final key in keys) {
        await prefs.remove(key);
      }
    } catch (e) {
      print('Failed to clear weather cache: $e');
    }
  }

  // Check if API key is configured
  bool get isApiKeyConfigured => _apiKey != 'YOUR_API_KEY_HERE';
}
