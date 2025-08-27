class Weather {
  final String cityName;
  final String countryCode;
  final double temperature;
  final double feelsLike;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String mainCondition;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final int visibility;
  final DateTime sunrise;
  final DateTime sunset;
  final String icon;
  final int clouds;
  final double? rain;
  final double? snow;
  final double uvIndex;
  final DateTime dateTime;

  Weather({
    required this.cityName,
    required this.countryCode,
    required this.temperature,
    required this.feelsLike,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.mainCondition,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.icon,
    required this.clouds,
    required this.uvIndex,
    required this.dateTime,
    this.rain,
    this.snow,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? '',
      countryCode: json['sys']['country'] ?? '',
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      minTemp: (json['main']['temp_min'] ?? 0).toDouble(),
      maxTemp: (json['main']['temp_max'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      mainCondition: json['weather'][0]['main'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      pressure: json['main']['pressure'] ?? 0,
      visibility: json['visibility'] ?? 0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
          (json['sys']['sunrise'] ?? 0) * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch(
          (json['sys']['sunset'] ?? 0) * 1000),
      icon: json['weather'][0]['icon'] ?? '',
      clouds: json['clouds']['all'] ?? 0,
      uvIndex: (json['current']?['uvi'] as num?)?.toDouble() ?? 0.0,
      dateTime: DateTime.fromMillisecondsSinceEpoch((json['dt'] ?? 0) * 1000),
      rain: json['rain'] != null ? (json['rain']['1h'] ?? 0).toDouble() : null,
      snow: json['snow'] != null ? (json['snow']['1h'] ?? 0).toDouble() : null,
    );
  }

  String get temperatureInCelsius => '${temperature.round()}°C';
  String get feelsLikeInCelsius => '${feelsLike.round()}°C';
  String get temperatureString => '${temperature.round()}°';
  String get feelsLikeString => 'Feels like ${feelsLike.round()}°';
  String get humidityString => '$humidity%';
  String get windSpeedString => '${windSpeed.toStringAsFixed(1)} m/s';
  String get visibilityString => '${(visibility / 1000).toStringAsFixed(1)} km';
  String get pressureString => '$pressure hPa';
  String get uvIndexString => uvIndex.toStringAsFixed(1);
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
  
  String get descriptionCapitalized => 
    description.split(' ').map((word) => 
      word.isEmpty ? word : word[0].toUpperCase() + word.substring(1)
    ).join(' ');

  // Check if current time is day or night
  bool get isDayTime {
    final now = DateTime.now();
    return now.isAfter(sunrise) && now.isBefore(sunset);
  }

  // Get weather condition category for activity recommendations
  WeatherCondition get weatherCondition {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return WeatherCondition.clear;
      case 'clouds':
        return WeatherCondition.cloudy;
      case 'rain':
      case 'drizzle':
        return WeatherCondition.rainy;
      case 'snow':
        return WeatherCondition.snowy;
      case 'thunderstorm':
        return WeatherCondition.stormy;
      case 'mist':
      case 'fog':
      case 'haze':
        return WeatherCondition.foggy;
      default:
        return WeatherCondition.unknown;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'sys': {'country': countryCode, 'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000, 'sunset': sunset.millisecondsSinceEpoch ~/ 1000},
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'temp_min': minTemp,
        'temp_max': maxTemp,
        'humidity': humidity,
        'pressure': pressure,
      },
      'weather': [{
        'main': mainCondition,
        'description': description,
        'icon': icon,
      }],
      'wind': {'speed': windSpeed},
      'visibility': visibility,
      'clouds': {'all': clouds},
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'current': {'uvi': uvIndex},
      if (rain != null) 'rain': {'1h': rain},
      if (snow != null) 'snow': {'1h': snow},
    };
  }
}

class WeatherForecast {
  final DateTime dateTime;
  final double temperature;
  final double feelsLike;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String mainCondition;
  final int humidity;
  final double windSpeed;
  final String icon;
  final int clouds;
  final double? rain;
  final double? snow;
  final double pop; // Probability of precipitation

  WeatherForecast({
    required this.dateTime,
    required this.temperature,
    required this.feelsLike,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.mainCondition,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
    required this.clouds,
    required this.pop,
    this.rain,
    this.snow,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(
          (json['dt'] ?? 0) * 1000),
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      minTemp: (json['main']['temp_min'] ?? 0).toDouble(),
      maxTemp: (json['main']['temp_max'] ?? 0).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      mainCondition: json['weather'][0]['main'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      icon: json['weather'][0]['icon'] ?? '',
      clouds: json['clouds']['all'] ?? 0,
      pop: (json['pop'] ?? 0).toDouble(),
      rain: json['rain'] != null ? (json['rain']['3h'] ?? 0).toDouble() : null,
      snow: json['snow'] != null ? (json['snow']['3h'] ?? 0).toDouble() : null,
    );
  }

  String get temperatureInCelsius => '${temperature.round()}°C';
  String get temperatureString => '${temperature.round()}°';
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
  String get precipitationString => '${(pop * 100).round()}%';
  
  WeatherCondition get weatherCondition {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return WeatherCondition.clear;
      case 'clouds':
        return WeatherCondition.cloudy;
      case 'rain':
      case 'drizzle':
        return WeatherCondition.rainy;
      case 'snow':
        return WeatherCondition.snowy;
      case 'thunderstorm':
        return WeatherCondition.stormy;
      case 'mist':
      case 'fog':
      case 'haze':
        return WeatherCondition.foggy;
      default:
        return WeatherCondition.unknown;
    }
  }
}

class DailyForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String mainCondition;
  final String icon;
  final double pop;
  final List<WeatherForecast> hourlyForecasts;

  DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.mainCondition,
    required this.icon,
    required this.pop,
    required this.hourlyForecasts,
  });

  String get minTempInCelsius => '${minTemp.round()}°';
  String get maxTempInCelsius => '${maxTemp.round()}°';
  String get tempRangeString => '${minTemp.round()}° - ${maxTemp.round()}°';
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
  String get precipitationString => '${(pop * 100).round()}%';
  
  WeatherCondition get weatherCondition {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return WeatherCondition.clear;
      case 'clouds':
        return WeatherCondition.cloudy;
      case 'rain':
      case 'drizzle':
        return WeatherCondition.rainy;
      case 'snow':
        return WeatherCondition.snowy;
      case 'thunderstorm':
        return WeatherCondition.stormy;
      case 'mist':
      case 'fog':
      case 'haze':
        return WeatherCondition.foggy;
      default:
        return WeatherCondition.unknown;
    }
  }

  // Check if it's a weekend day
  bool get isWeekend => date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
}

enum WeatherCondition {
  clear,
  cloudy,
  rainy,
  snowy,
  stormy,
  foggy,
  unknown,
}

extension WeatherConditionExtension on WeatherCondition {
  String get displayName {
    switch (this) {
      case WeatherCondition.clear:
        return 'Clear';
      case WeatherCondition.cloudy:
        return 'Cloudy';
      case WeatherCondition.rainy:
        return 'Rainy';
      case WeatherCondition.snowy:
        return 'Snowy';
      case WeatherCondition.stormy:
        return 'Stormy';
      case WeatherCondition.foggy:
        return 'Foggy';
      case WeatherCondition.unknown:
        return 'Unknown';
    }
  }

  String get emoji {
    switch (this) {
      case WeatherCondition.clear:
        return '☀️';
      case WeatherCondition.cloudy:
        return '☁️';
      case WeatherCondition.rainy:
        return '🌧️';
      case WeatherCondition.snowy:
        return '❄️';
      case WeatherCondition.stormy:
        return '⛈️';
      case WeatherCondition.foggy:
        return '🌫️';
      case WeatherCondition.unknown:
        return '❓';
    }
  }
}
