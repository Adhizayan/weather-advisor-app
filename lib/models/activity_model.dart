import 'weather_model.dart';

class ActivitySuggestion {
  final String title;
  final String description;
  final String icon;
  final ActivityCategory category;
  final List<WeatherCondition> suitableConditions;
  final TemperatureRange? temperatureRange;
  final double? maxWindSpeed;
  final int? maxHumidity;
  final bool indoorAlternative;
  final String? tips;

  ActivitySuggestion({
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.suitableConditions,
    this.temperatureRange,
    this.maxWindSpeed,
    this.maxHumidity,
    this.indoorAlternative = false,
    this.tips,
  });

  bool isSuitableFor(Weather weather) {
    // Check weather condition
    if (!suitableConditions.contains(weather.weatherCondition)) {
      return false;
    }

    // Check temperature range if specified
    if (temperatureRange != null) {
      if (weather.temperature < temperatureRange!.min || 
          weather.temperature > temperatureRange!.max) {
        return false;
      }
    }

    // Check wind speed if specified
    if (maxWindSpeed != null && weather.windSpeed > maxWindSpeed!) {
      return false;
    }

    // Check humidity if specified
    if (maxHumidity != null && weather.humidity > maxHumidity!) {
      return false;
    }

    return true;
  }
}

class TemperatureRange {
  final double min;
  final double max;

  TemperatureRange({required this.min, required this.max});
}

enum ActivityCategory {
  outdoor,
  indoor,
  sports,
  relaxation,
  social,
  fitness,
  entertainment,
  cultural,
}

extension ActivityCategoryExtension on ActivityCategory {
  String get displayName {
    switch (this) {
      case ActivityCategory.outdoor:
        return 'Outdoor Activities';
      case ActivityCategory.indoor:
        return 'Indoor Activities';
      case ActivityCategory.sports:
        return 'Sports';
      case ActivityCategory.relaxation:
        return 'Relaxation';
      case ActivityCategory.social:
        return 'Social Activities';
      case ActivityCategory.fitness:
        return 'Fitness';
      case ActivityCategory.entertainment:
        return 'Entertainment';
      case ActivityCategory.cultural:
        return 'Cultural Activities';
    }
  }

  String get emoji {
    switch (this) {
      case ActivityCategory.outdoor:
        return '🌲';
      case ActivityCategory.indoor:
        return '🏠';
      case ActivityCategory.sports:
        return '⚽';
      case ActivityCategory.relaxation:
        return '🧘';
      case ActivityCategory.social:
        return '👥';
      case ActivityCategory.fitness:
        return '💪';
      case ActivityCategory.entertainment:
        return '🎬';
      case ActivityCategory.cultural:
        return '🎨';
    }
  }
}

class WeekendActivityPlan {
  final DateTime date;
  final List<ActivitySuggestion> morningActivities;
  final List<ActivitySuggestion> afternoonActivities;
  final List<ActivitySuggestion> eveningActivities;
  final Weather weatherForecast;

  WeekendActivityPlan({
    required this.date,
    required this.morningActivities,
    required this.afternoonActivities,
    required this.eveningActivities,
    required this.weatherForecast,
  });

  List<ActivitySuggestion> get allActivities {
    return [...morningActivities, ...afternoonActivities, ...eveningActivities];
  }

  bool get isWeekend => date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  
  String get dayName {
    switch (date.weekday) {
      case DateTime.monday: return 'Monday';
      case DateTime.tuesday: return 'Tuesday';
      case DateTime.wednesday: return 'Wednesday';
      case DateTime.thursday: return 'Thursday';
      case DateTime.friday: return 'Friday';
      case DateTime.saturday: return 'Saturday';
      case DateTime.sunday: return 'Sunday';
      default: return '';
    }
  }
}

// Predefined activity suggestions
class ActivityDatabase {
  static final List<ActivitySuggestion> activities = [
    // Sunny weather activities
    ActivitySuggestion(
      title: 'Beach Day',
      description: 'Perfect weather for a relaxing day at the beach',
      icon: '🏖️',
      category: ActivityCategory.outdoor,
      suitableConditions: [WeatherCondition.clear],
      temperatureRange: TemperatureRange(min: 20, max: 40),
      maxWindSpeed: 15.0,
      tips: 'Don\'t forget sunscreen and plenty of water!',
    ),
    ActivitySuggestion(
      title: 'Hiking',
      description: 'Great conditions for exploring nature trails',
      icon: '🥾',
      category: ActivityCategory.outdoor,
      suitableConditions: [WeatherCondition.clear, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 10, max: 30),
      maxWindSpeed: 20.0,
      tips: 'Bring extra water and wear comfortable shoes',
    ),
    ActivitySuggestion(
      title: 'Picnic in the Park',
      description: 'Enjoy outdoor dining with beautiful weather',
      icon: '🧺',
      category: ActivityCategory.social,
      suitableConditions: [WeatherCondition.clear, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 15, max: 35),
      maxWindSpeed: 12.0,
      tips: 'Pack some snacks and a blanket for comfort',
    ),
    
    // Rainy weather activities
    ActivitySuggestion(
      title: 'Museum Visit',
      description: 'Perfect indoor activity for a rainy day',
      icon: '🏛️',
      category: ActivityCategory.cultural,
      suitableConditions: [WeatherCondition.rainy, WeatherCondition.stormy],
      indoorAlternative: true,
      tips: 'Check museum hours and special exhibitions',
    ),
    ActivitySuggestion(
      title: 'Movie Marathon',
      description: 'Cozy up indoors with your favorite films',
      icon: '🎬',
      category: ActivityCategory.entertainment,
      suitableConditions: [WeatherCondition.rainy, WeatherCondition.stormy],
      indoorAlternative: true,
      tips: 'Prepare some popcorn and hot cocoa!',
    ),
    ActivitySuggestion(
      title: 'Cooking Workshop',
      description: 'Learn new recipes and cooking techniques',
      icon: '👨‍🍳',
      category: ActivityCategory.indoor,
      suitableConditions: [WeatherCondition.rainy, WeatherCondition.stormy],
      indoorAlternative: true,
      tips: 'Try cooking cuisines from different cultures',
    ),

    // Cloudy weather activities
    ActivitySuggestion(
      title: 'Photography Walk',
      description: 'Cloudy skies provide perfect lighting for photos',
      icon: '📷',
      category: ActivityCategory.outdoor,
      suitableConditions: [WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 5, max: 30),
      maxWindSpeed: 25.0,
      tips: 'Golden hour lighting is perfect for portraits',
    ),
    ActivitySuggestion(
      title: 'Farmers Market',
      description: 'Browse local produce and crafts',
      icon: '🛒',
      category: ActivityCategory.social,
      suitableConditions: [WeatherCondition.clear, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 10, max: 35),
      maxWindSpeed: 20.0,
      tips: 'Bring a reusable bag and cash for vendors',
    ),

    // Cold weather activities
    ActivitySuggestion(
      title: 'Hot Chocolate Café',
      description: 'Warm up with a hot drink and good book',
      icon: '☕',
      category: ActivityCategory.relaxation,
      suitableConditions: [WeatherCondition.snowy, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: -10, max: 15),
      indoorAlternative: true,
      tips: 'Find a cozy spot by the window',
    ),
    ActivitySuggestion(
      title: 'Ice Skating',
      description: 'Embrace the cold weather with winter sports',
      icon: '⛸️',
      category: ActivityCategory.sports,
      suitableConditions: [WeatherCondition.snowy, WeatherCondition.clear],
      temperatureRange: TemperatureRange(min: -10, max: 5),
      tips: 'Wear warm clothing and gloves',
    ),

    // Fitness activities
    ActivitySuggestion(
      title: 'Outdoor Yoga',
      description: 'Practice mindfulness in nature',
      icon: '🧘‍♀️',
      category: ActivityCategory.fitness,
      suitableConditions: [WeatherCondition.clear, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 15, max: 30),
      maxWindSpeed: 10.0,
      tips: 'Bring a yoga mat and water bottle',
    ),
    ActivitySuggestion(
      title: 'Indoor Gym Workout',
      description: 'Stay active regardless of weather',
      icon: '💪',
      category: ActivityCategory.fitness,
      suitableConditions: [
        WeatherCondition.rainy,
        WeatherCondition.stormy,
        WeatherCondition.snowy
      ],
      indoorAlternative: true,
      tips: 'Try a new workout routine or class',
    ),

    // Social activities
    ActivitySuggestion(
      title: 'Outdoor BBQ',
      description: 'Perfect weather for grilling with friends',
      icon: '🔥',
      category: ActivityCategory.social,
      suitableConditions: [WeatherCondition.clear, WeatherCondition.cloudy],
      temperatureRange: TemperatureRange(min: 18, max: 35),
      maxWindSpeed: 15.0,
      tips: 'Check fire safety regulations in your area',
    ),
    ActivitySuggestion(
      title: 'Board Game Night',
      description: 'Indoor fun with family and friends',
      icon: '🎲',
      category: ActivityCategory.social,
      suitableConditions: [
        WeatherCondition.rainy,
        WeatherCondition.stormy,
        WeatherCondition.snowy
      ],
      indoorAlternative: true,
      tips: 'Prepare snacks and drinks for everyone',
    ),
  ];
}
