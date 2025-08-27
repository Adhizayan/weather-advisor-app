import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocationService {
  static const String _lastLocationKey = 'last_location';
  static const String _lastCityKey = 'last_city';
  static const Duration _locationCacheTimeout = Duration(hours: 1);

  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location permission is granted
      var status = await Permission.location.status;
      
      if (!status.isGranted) {
        status = await Permission.location.request();
        if (!status.isGranted) {
          throw LocationException('Location permission denied');
        }
      }

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw LocationException('Location service is disabled');
      }

      // Get current position with timeout
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      // Cache the location
      await _cacheLocation(position);
      return position;
    } on TimeoutException {
      throw LocationException('Location request timeout');
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException('Failed to get location: ${e.toString()}');
    }
  }

  Future<String?> getCityNameFromCoordinates(double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return place.locality ?? place.administrativeArea ?? place.country;
      }
      
      return null;
    } catch (e) {
      print('Error getting city name: $e');
      return null;
    }
  }

  Future<Map<String, double>?> getCoordinatesFromCityName(String cityName) async {
    try {
      List<Location> locations = await locationFromAddress(cityName);
      
      if (locations.isNotEmpty) {
        return {
          'latitude': locations[0].latitude,
          'longitude': locations[0].longitude,
        };
      }
      
      return null;
    } catch (e) {
      print('Error getting coordinates: $e');
      return null;
    }
  }

  // Get last known location from cache
  Future<Position?> getLastKnownLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationData = prefs.getString(_lastLocationKey);
      
      if (locationData != null) {
        final data = jsonDecode(locationData);
        final timestamp = DateTime.fromMillisecondsSinceEpoch(data['timestamp']);
        
        if (DateTime.now().difference(timestamp) < _locationCacheTimeout) {
          return Position(
            longitude: data['longitude'],
            latitude: data['latitude'],
            timestamp: timestamp,
            accuracy: data['accuracy'] ?? 0.0,
            altitude: data['altitude'] ?? 0.0,
            heading: data['heading'] ?? 0.0,
            speed: data['speed'] ?? 0.0,
            speedAccuracy: data['speedAccuracy'] ?? 0.0,
          );
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get last searched city from cache
  Future<String?> getLastSearchedCity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_lastCityKey);
    } catch (e) {
      return null;
    }
  }

  // Save last searched city
  Future<void> saveLastSearchedCity(String cityName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastCityKey, cityName);
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Cache location data
  Future<void> _cacheLocation(Position position) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationData = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'heading': position.heading,
        'speed': position.speed,
        'speedAccuracy': position.speedAccuracy,
        'timestamp': position.timestamp.millisecondsSinceEpoch,
      };
      
      await prefs.setString(_lastLocationKey, jsonEncode(locationData));
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Check location permissions
  Future<bool> hasLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  // Check if location service is enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Clear location cache
  Future<void> clearLocationCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastLocationKey);
      await prefs.remove(_lastCityKey);
    } catch (e) {
      // Ignore errors
    }
  }
}

// Custom exception for location-related errors
class LocationException implements Exception {
  final String message;
  LocationException(this.message);
  
  @override
  String toString() => 'LocationException: $message';
}
