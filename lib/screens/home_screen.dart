import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_widgets.dart';
import '../models/activity_model.dart';
// import 'search_screen.dart';
// import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          if (weatherProvider.isLoading && weatherProvider.currentWeather == null) {
            return Container(
              decoration: _getBackgroundGradient(null),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            );
          }

          if (weatherProvider.error != null && weatherProvider.currentWeather == null) {
            return Container(
              decoration: _getBackgroundGradient(null),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.white,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading weather data',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      weatherProvider.error ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => weatherProvider.refreshWeather(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final weather = weatherProvider.currentWeather;
          final condition = weather?.mainCondition.toLowerCase() ?? 'clear';

          return Container(
            decoration: _getBackgroundGradient(condition),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context, weatherProvider),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: weatherProvider.refreshWeather,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            if (weather != null) ...[
                              _buildCurrentWeather(context, weather, weatherProvider),
                              _buildTabBar(),
                              _buildTabContent(weatherProvider),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, WeatherProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              // TODO: Navigate to settings screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings coming soon!')),
              );
            },
          ),
          Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    provider.currentCity,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                DateFormat('EEEE, MMM d').format(DateTime.now()),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.my_location, color: Colors.white),
                onPressed: () => provider.loadWeatherByLocation(),
              ),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  // TODO: Navigate to search screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Search coming soon!')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeather(BuildContext context, weather, WeatherProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            provider.getWeatherIcon(weather.mainCondition),
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 8),
          Text(
            weather.temperatureInCelsius,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            weather.description.toUpperCase(),
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Feels like ${weather.feelsLikeInCelsius}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'H: ${weather.maxTemp.round()}° L: ${weather.minTemp.round()}°',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (provider.healthAdvice != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.health_and_safety, color: Colors.white70),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.healthAdvice!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        tabs: const [
          Tab(text: 'Details'),
          Tab(text: 'Forecast'),
          Tab(text: 'Activities'),
        ],
      ),
    );
  }

  Widget _buildTabContent(WeatherProvider provider) {
    return SizedBox(
      height: 400,
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(provider),
          _buildForecastTab(provider),
          _buildActivitiesTab(provider),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(WeatherProvider provider) {
    final weather = provider.currentWeather;
    if (weather == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Wind Speed',
                  value: '${weather.windSpeed} m/s',
                  icon: Icons.air,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Humidity',
                  value: '${weather.humidity}%',
                  icon: Icons.water_drop,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Pressure',
                  value: '${weather.pressure} hPa',
                  icon: Icons.compress,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Visibility',
                  value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                  icon: Icons.visibility,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Sunrise',
                  value: DateFormat('HH:mm').format(weather.sunrise),
                  icon: Icons.wb_sunny,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WeatherDetailCard(
                  title: 'Sunset',
                  value: DateFormat('HH:mm').format(weather.sunset),
                  icon: Icons.nights_stay,
                ),
              ),
            ],
          ),
          if (provider.clothingAdvice != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.checkroom, color: Colors.white70),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.clothingAdvice!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildForecastTab(WeatherProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (provider.hourlyForecast != null)
            HourlyForecastCard(hourlyForecast: provider.hourlyForecast!),
          const SizedBox(height: 16),
          if (provider.dailyForecast != null)
            DailyForecastCard(dailyForecast: provider.dailyForecast!),
        ],
      ),
    );
  }

  Widget _buildActivitiesTab(WeatherProvider provider) {
    if (provider.recommendations == null || provider.recommendations!.isEmpty) {
      return const Center(
        child: Text(
          'No activity recommendations available',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.recommendations!.length,
      itemBuilder: (context, index) {
        final activity = provider.recommendations![index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ActivitySuggestionCard(activity: activity),
        );
      },
    );
  }

  BoxDecoration _getBackgroundGradient(String? condition) {
    List<Color> colors;
    
    switch (condition?.toLowerCase()) {
      case 'clear':
        colors = [const Color(0xFF1E88E5), const Color(0xFF64B5F6)];
        break;
      case 'clouds':
        colors = [const Color(0xFF546E7A), const Color(0xFF90A4AE)];
        break;
      case 'rain':
      case 'drizzle':
        colors = [const Color(0xFF37474F), const Color(0xFF607D8B)];
        break;
      case 'thunderstorm':
        colors = [const Color(0xFF263238), const Color(0xFF37474F)];
        break;
      case 'snow':
        colors = [const Color(0xFF90CAF9), const Color(0xFFE1F5FE)];
        break;
      default:
        colors = [const Color(0xFF42A5F5), const Color(0xFF90CAF9)];
    }
    
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ),
    );
  }
}

// Simple weather detail card widget
class _WeatherDetailCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _WeatherDetailCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 24),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
