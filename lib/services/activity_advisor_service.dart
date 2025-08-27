import '../models/weather_model.dart';
import '../models/activity_model.dart';

class ActivityRecommendation {
  final String title;
  final String description;
  final String icon;
  final String category;

  ActivityRecommendation({
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
  });
}

class ActivityAdvisorService {
  List<ActivitySuggestion> getRecommendations(Weather weather) {
    return ActivityDatabase.activities
        .where((activity) => activity.isSuitableFor(weather))
        .toList();
  }

  List<ActivityRecommendation> getLegacyRecommendations(Weather weather) {
    List<ActivityRecommendation> recommendations = [];
    
    // Temperature-based recommendations
    if (weather.temperature >= 25 && weather.temperature <= 35) {
      recommendations.add(ActivityRecommendation(
        title: 'Beach Day',
        description: 'Perfect weather for swimming or sunbathing at the beach',
        icon: '🏖️',
        category: 'Outdoor',
      ));
      
      recommendations.add(ActivityRecommendation(
        title: 'Outdoor Sports',
        description: 'Great conditions for tennis, golf, or basketball',
        icon: '⚽',
        category: 'Sports',
      ));
    } else if (weather.temperature >= 15 && weather.temperature < 25) {
      recommendations.add(ActivityRecommendation(
        title: 'Hiking',
        description: 'Ideal temperature for hiking or nature walks',
        icon: '🥾',
        category: 'Outdoor',
      ));
      
      recommendations.add(ActivityRecommendation(
        title: 'Cycling',
        description: 'Perfect weather for a bike ride',
        icon: '🚴',
        category: 'Sports',
      ));
      
      recommendations.add(ActivityRecommendation(
        title: 'Picnic',
        description: 'Great day for an outdoor picnic',
        icon: '🧺',
        category: 'Leisure',
      ));
    } else if (weather.temperature >= 5 && weather.temperature < 15) {
      recommendations.add(ActivityRecommendation(
        title: 'Jogging',
        description: 'Cool weather perfect for running',
        icon: '🏃',
        category: 'Sports',
      ));
      
      recommendations.add(ActivityRecommendation(
        title: 'Visit Museums',
        description: 'Good day to explore indoor attractions',
        icon: '🏛️',
        category: 'Indoor',
      ));
    } else if (weather.temperature < 5) {
      recommendations.add(ActivityRecommendation(
        title: 'Indoor Activities',
        description: 'Stay warm with indoor entertainment',
        icon: '🏠',
        category: 'Indoor',
      ));
      
      recommendations.add(ActivityRecommendation(
        title: 'Hot Chocolate',
        description: 'Perfect weather for a warm drink at a café',
        icon: '☕',
        category: 'Leisure',
      ));
    }

    // Weather condition-based recommendations
    switch (weather.mainCondition.toLowerCase()) {
      case 'clear':
        recommendations.add(ActivityRecommendation(
          title: 'Photography',
          description: 'Clear skies perfect for outdoor photography',
          icon: '📸',
          category: 'Hobby',
        ));
        
        recommendations.add(ActivityRecommendation(
          title: 'Stargazing',
          description: 'Clear night sky ideal for astronomy',
          icon: '🌟',
          category: 'Evening',
        ));
        break;
        
      case 'clouds':
        recommendations.add(ActivityRecommendation(
          title: 'Reading in the Park',
          description: 'Cloudy weather is perfect for outdoor reading',
          icon: '📚',
          category: 'Leisure',
        ));
        break;
        
      case 'rain':
      case 'drizzle':
        recommendations.add(ActivityRecommendation(
          title: 'Movie Marathon',
          description: 'Perfect day for watching movies at home',
          icon: '🎬',
          category: 'Indoor',
        ));
        
        recommendations.add(ActivityRecommendation(
          title: 'Indoor Gaming',
          description: 'Great weather for board games or video games',
          icon: '🎮',
          category: 'Indoor',
        ));
        
        recommendations.add(ActivityRecommendation(
          title: 'Cooking',
          description: 'Try new recipes while staying dry indoors',
          icon: '👨‍🍳',
          category: 'Indoor',
        ));
        break;
        
      case 'snow':
        recommendations.add(ActivityRecommendation(
          title: 'Skiing/Snowboarding',
          description: 'Fresh snow perfect for winter sports',
          icon: '⛷️',
          category: 'Winter Sports',
        ));
        
        recommendations.add(ActivityRecommendation(
          title: 'Build a Snowman',
          description: 'Fun snow activity for the family',
          icon: '⛄',
          category: 'Outdoor',
        ));
        break;
        
      case 'thunderstorm':
        recommendations.add(ActivityRecommendation(
          title: 'Stay Indoors',
          description: 'Unsafe weather - enjoy indoor activities',
          icon: '🏠',
          category: 'Safety',
        ));
        
        recommendations.add(ActivityRecommendation(
          title: 'Board Games',
          description: 'Perfect time for family board games',
          icon: '🎲',
          category: 'Indoor',
        ));
        break;
    }

    // Wind-based recommendations
    if (weather.windSpeed > 10) {
      recommendations.add(ActivityRecommendation(
        title: 'Kite Flying',
        description: 'Strong winds perfect for flying kites',
        icon: '🪁',
        category: 'Outdoor',
      ));
      
      if (weather.temperature > 20) {
        recommendations.add(ActivityRecommendation(
          title: 'Windsurfing',
          description: 'Great conditions for water sports',
          icon: '🏄',
          category: 'Water Sports',
        ));
      }
    }

    // UV-based recommendations (assuming high UV during clear, hot days)
    if (weather.mainCondition.toLowerCase() == 'clear' && weather.temperature > 25) {
      recommendations.add(ActivityRecommendation(
        title: 'Sunscreen Alert',
        description: 'Don\'t forget to apply sunscreen for outdoor activities',
        icon: '🧴',
        category: 'Health',
      ));
    }

    // Remove duplicates based on title
    Map<String, ActivityRecommendation> uniqueRecommendations = {};
    for (var rec in recommendations) {
      uniqueRecommendations[rec.title] = rec;
    }
    
    return uniqueRecommendations.values.toList()..sort((a, b) => a.category.compareTo(b.category));
  }

  String getClothingRecommendation(Weather weather) {
    if (weather.temperature > 30) {
      return 'Light, breathable clothing. Stay hydrated!';
    } else if (weather.temperature >= 20) {
      return 'Comfortable t-shirt and shorts or light pants';
    } else if (weather.temperature >= 15) {
      return 'Light jacket or sweater recommended';
    } else if (weather.temperature >= 10) {
      return 'Jacket required. Consider layers';
    } else if (weather.temperature >= 0) {
      return 'Warm coat, gloves, and hat recommended';
    } else {
      return 'Heavy winter clothing essential. Bundle up!';
    }
  }

  String getHealthAdvice(Weather weather) {
    List<String> advice = [];
    
    // Temperature advice
    if (weather.temperature > 35) {
      advice.add('Heat warning: Stay hydrated and avoid prolonged sun exposure');
    } else if (weather.temperature < 0) {
      advice.add('Freezing conditions: Protect exposed skin from frostbite');
    }
    
    // Humidity advice
    if (weather.humidity > 80) {
      advice.add('High humidity: May feel warmer than actual temperature');
    } else if (weather.humidity < 30) {
      advice.add('Low humidity: Use moisturizer and stay hydrated');
    }
    
    // Rain advice
    if (weather.rain != null && weather.rain! > 0) {
      advice.add('Carry an umbrella and wear waterproof shoes');
    }
    
    // Wind advice
    if (weather.windSpeed > 15) {
      advice.add('Strong winds: Secure loose items and be cautious outdoors');
    }
    
    return advice.isNotEmpty ? advice.join('. ') : 'Weather conditions are favorable for outdoor activities';
  }

  // Weekend activity planning
  List<WeekendActivityPlan> getWeekendActivityPlans(
      List<DailyForecast> dailyForecasts) {
    List<WeekendActivityPlan> plans = [];
    
    for (var dailyForecast in dailyForecasts) {
      if (dailyForecast.isWeekend) {
        // Convert DailyForecast to Weather for compatibility
        final weather = _dailyForecastToWeather(dailyForecast);
        final allActivities = getRecommendations(weather);
        
        // Categorize activities by time of day
        final morningActivities = _filterActivitiesByTime(allActivities, 'morning');
        final afternoonActivities = _filterActivitiesByTime(allActivities, 'afternoon');
        final eveningActivities = _filterActivitiesByTime(allActivities, 'evening');
        
        plans.add(WeekendActivityPlan(
          date: dailyForecast.date,
          morningActivities: morningActivities,
          afternoonActivities: afternoonActivities,
          eveningActivities: eveningActivities,
          weatherForecast: weather,
        ));
      }
    }
    
    return plans;
  }

  // Get activities by category
  List<ActivitySuggestion> getActivitiesByCategory(
      Weather weather, ActivityCategory category) {
    return getRecommendations(weather)
        .where((activity) => activity.category == category)
        .toList();
  }

  // Get indoor alternatives for bad weather
  List<ActivitySuggestion> getIndoorAlternatives(Weather weather) {
    return ActivityDatabase.activities
        .where((activity) => activity.indoorAlternative)
        .toList();
  }

  // Helper method to convert DailyForecast to Weather
  Weather _dailyForecastToWeather(DailyForecast dailyForecast) {
    return Weather(
      cityName: '',
      countryCode: '',
      temperature: (dailyForecast.minTemp + dailyForecast.maxTemp) / 2,
      feelsLike: (dailyForecast.minTemp + dailyForecast.maxTemp) / 2,
      minTemp: dailyForecast.minTemp,
      maxTemp: dailyForecast.maxTemp,
      description: dailyForecast.description,
      mainCondition: dailyForecast.mainCondition,
      humidity: dailyForecast.hourlyForecasts.isNotEmpty 
          ? dailyForecast.hourlyForecasts.first.humidity : 50,
      windSpeed: dailyForecast.hourlyForecasts.isNotEmpty 
          ? dailyForecast.hourlyForecasts.first.windSpeed : 0.0,
      pressure: 1013,
      visibility: 10000,
      sunrise: dailyForecast.date.add(const Duration(hours: 6)),
      sunset: dailyForecast.date.add(const Duration(hours: 18)),
      icon: dailyForecast.icon,
      clouds: 0,
      uvIndex: 0.0,
      dateTime: dailyForecast.date,
    );
  }

  // Filter activities by time of day (simplified logic)
  List<ActivitySuggestion> _filterActivitiesByTime(
      List<ActivitySuggestion> activities, String timeOfDay) {
    switch (timeOfDay) {
      case 'morning':
        return activities
            .where((activity) => 
                activity.category == ActivityCategory.fitness ||
                activity.category == ActivityCategory.outdoor)
            .take(3)
            .toList();
      case 'afternoon':
        return activities
            .where((activity) => 
                activity.category == ActivityCategory.social ||
                activity.category == ActivityCategory.sports ||
                activity.category == ActivityCategory.cultural)
            .take(3)
            .toList();
      case 'evening':
        return activities
            .where((activity) => 
                activity.category == ActivityCategory.relaxation ||
                activity.category == ActivityCategory.entertainment ||
                activity.category == ActivityCategory.indoor)
            .take(3)
            .toList();
      default:
        return activities.take(3).toList();
    }
  }
}
