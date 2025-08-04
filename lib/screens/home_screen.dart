import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weathor/blocs/auth/auth_bloc.dart';
import 'package:weathor/blocs/weather/weather_bloc.dart';
import 'package:weathor/models/weather.dart';
import 'package:weathor/screens/login_screen.dart';
import 'package:weathor/screens/profile_screen.dart';
import 'package:weathor/screens/location_search_screen.dart';
import 'package:weathor/utils/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _sunController;
  late AnimationController _cloudController;
  late AnimationController _rainController;
  late AnimationController _snowController;
  late AnimationController _thunderController;
  late AnimationController _mistController;
  late AnimationController _fadeController;
  late AnimationController _slideController;

  late Animation<double> _sunRotation;
  late Animation<double> _cloudFloat;
  late Animation<double> _rainFall;
  late Animation<double> _snowFall;
  late Animation<double> _thunderFlash;
  late Animation<double> _mistOpacity;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    
    // Check current weather state
    final weatherState = context.read<WeatherBloc>().state;
    print('=== HOME SCREEN INIT DEBUG ===');
    print('Current weather state: ${weatherState.runtimeType}');
    
    // Only fetch weather data if there's no existing data
    if (weatherState is! WeatherLoaded) {
      print('No weather data loaded, using saved location or getting current location');
      context.read<WeatherBloc>().add(UseSavedLocation());
    } else {
      print('Weather data already loaded: ${weatherState.location.latitude}, ${weatherState.location.longitude}');
    }
    print('=== END HOME SCREEN INIT DEBUG ===');
  }

  void _initializeAnimations() {
    // Sun rotation animation
    _sunController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    _sunRotation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _sunController,
      curve: Curves.linear,
    ));

    // Cloud floating animation
    _cloudController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _cloudFloat = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _cloudController,
      curve: Curves.easeInOut,
    ));

    // Rain falling animation
    _rainController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _rainFall = Tween<double>(
      begin: -20,
      end: 20,
    ).animate(CurvedAnimation(
      parent: _rainController,
      curve: Curves.linear,
    ));

    // Snow falling animation
    _snowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _snowFall = Tween<double>(
      begin: -15,
      end: 15,
    ).animate(CurvedAnimation(
      parent: _snowController,
      curve: Curves.easeInOut,
    ));

    // Thunder flash animation
    _thunderController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _thunderFlash = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _thunderController,
      curve: Curves.easeInOut,
    ));

    // Mist opacity animation
    _mistController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _mistOpacity = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _mistController,
      curve: Curves.easeInOut,
    ));

    // Fade animation for cards
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));

    // Slide animation for cards
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations
    _sunController.repeat();
    _cloudController.repeat(reverse: true);
    _rainController.repeat();
    _snowController.repeat(reverse: true);
    _thunderController.repeat(reverse: true);
    _mistController.repeat(reverse: true);
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _sunController.dispose();
    _cloudController.dispose();
    _rainController.dispose();
    _snowController.dispose();
    _thunderController.dispose();
    _mistController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _logout() {
    context.read<AuthBloc>().add(SignOut());
  }

  void _refreshWeather() {
    final weatherState = context.read<WeatherBloc>().state;
    if (weatherState is WeatherLoaded) {
      context.read<WeatherBloc>().add(
        RefreshWeather(
          latitude: weatherState.location.latitude,
          longitude: weatherState.location.longitude,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    final backgroundColor = isDarkMode 
        ? const Color(0xFF121212) 
        : const Color(0xFF4A90E2);
    final secondaryColor = isDarkMode 
        ? const Color(0xFF1E1E1E) 
        : const Color(0xFF87CEEB);
    
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          }
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                backgroundColor,
                secondaryColor,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Modern App Bar
                _buildModernAppBar(isDarkMode),
                
                // Weather Content
                Expanded(
                  child: BlocBuilder<WeatherBloc, WeatherState>(
                    builder: (context, state) {
                      if (state is WeatherLoading) {
                        return _buildLoadingWidget(isDarkMode);
                      } else if (state is WeatherLoaded) {
                        return _buildWeatherContent(state, isDarkMode);
                      } else if (state is WeatherError) {
                        return _buildErrorWidget(state.message, isDarkMode);
                      } else if (state is LocationError) {
                        return _buildLocationErrorWidget(state.message, isDarkMode);
                      } else {
                        return _buildEmptyWidget(isDarkMode);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernAppBar(bool isDarkMode) {
    final iconColor = isDarkMode ? Colors.white : Colors.white;
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App Title with Thor's Hammer
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Mini lightning effects
                    ...List.generate(4, (index) {
                      return Transform.rotate(
                        angle: (index * 90) * (3.14159 / 180),
                        child: Container(
                          width: 1,
                          height: 25,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.withOpacity(0.6),
                                Colors.white.withOpacity(0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    
                    // Mini Thor's Hammer
                    Container(
                      width: 25,
                      height: 25,
                      child: CustomPaint(
                        painter: MiniThorHammerPainter(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Weathor',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Inter',
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'Thor\'s Weather Realm',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withOpacity(0.7),
                      fontFamily: 'Inter',
                        ),
                      ),
                ],
              ),
            ],
          ),
          
          // Action buttons with modern styling
                      Row(
                        children: [
              Container(
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.refresh, color: iconColor, size: 20),
                            onPressed: _refreshWeather,
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(12),
                          ),
                child: IconButton(
                  icon: Icon(Icons.person, color: iconColor, size: 20),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => const ProfileScreen()),
                              );
                            },
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                  ),
                ),
                          ),
                        ],
                      ),
                    ],
                  ),
    );
  }

  Widget _buildLoadingWidget(bool isDarkMode) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Thor's Hammer Container
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Lightning effects
                ...List.generate(8, (index) {
                  return AnimatedBuilder(
                    animation: _thunderController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: (index * 45) * (3.14159 / 180),
                        child: Container(
                          width: 2,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.withOpacity(_thunderFlash.value * 0.8),
                                Colors.white.withOpacity(_thunderFlash.value * 0.6),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
                
                // Thor's Hammer
                AnimatedBuilder(
                  animation: _sunRotation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _sunRotation.value * 2 * 3.14159,
                      child: Container(
                        width: 80,
                        height: 80,
                        child: CustomPaint(
                          painter: ThorHammerPainter(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          
          // Loading Text with Thor theme
          Column(
            children: [
              Text(
                'Summoning Weather Data',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mjölnir is gathering storm information...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontFamily: 'Inter',
                  ),
                textAlign: TextAlign.center,
                ),
              ],
            ),
          
          const SizedBox(height: 20),
          
          // Lightning bolt loading indicator
          SizedBox(
            width: 40,
            height: 40,
            child: AnimatedBuilder(
              animation: _thunderController,
              builder: (context, child) {
                return Icon(
                  Icons.flash_on,
                  size: 30,
                  color: Colors.blue.withOpacity(_thunderFlash.value),
                );
              },
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(bool isDarkMode) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.cloud_off,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No weather data available',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(WeatherLoaded state, bool isDarkMode) {
    print('=== WEATHER CONTENT DEBUG ===');
    print('Current weather: ${state.currentWeather.location} - ${state.currentWeather.temperature.round()}°C');
    print('Forecast is null: ${state.forecast == null}');
    if (state.forecast != null) {
      print('Forecast daily count: ${state.forecast!.dailyForecast.length}');
      print('Forecast daily dates: ${state.forecast!.dailyForecast.map((w) => '${w.dateTime.day}/${w.dateTime.month}').toList()}');
    }
    print('=== END WEATHER CONTENT DEBUG ===');
    
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Current Weather Card - Modern Design
              _buildModernCurrentWeatherCard(state.currentWeather, isDarkMode),
              const SizedBox(height: 24),
              
              // Weather Details - Modern Grid Layout
              _buildModernWeatherDetails(state.currentWeather, isDarkMode),
              const SizedBox(height: 24),
          
              // Forecast Card - Modern Design
              if (state.forecast != null) _buildModernForecastCard(state.forecast!, isDarkMode),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernCurrentWeatherCard(Weather weather, bool isDarkMode) {
    final cardColor = isDarkMode 
        ? Colors.white.withOpacity(0.15) 
        : Colors.white.withOpacity(0.25);
    final borderColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    final timeContainerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cardColor,
            isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Location and Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const LocationSearchScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
              weather.location,
                                  style: const TextStyle(
                fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
              ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.location_on,
                                color: Colors.blue,
                                size: 16,
                              ),
                            ],
            ),
                          const SizedBox(height: 4),
            Text(
                            DateFormat('EEEE, MMMM d').format(DateTime.now()),
              style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: timeContainerColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    DateFormat('HH:mm').format(DateTime.now()),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
              ),
            ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Temperature and Weather Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.temperature.round()}°',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
            Text(
              weather.description.toUpperCase(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.9),
                        letterSpacing: 1,
              ),
            ),
                  ],
                ),
            _buildAnimatedWeatherIcon(weather.icon, 80),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernWeatherDetails(Weather weather, bool isDarkMode) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.05) 
        : Colors.white.withOpacity(0.1);
    final borderColor = isDarkMode 
        ? Colors.white.withOpacity(0.05) 
        : Colors.white.withOpacity(0.1);
    
    return Container(
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Weather Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            
            // Modern Grid Layout
            Row(
              children: [
                Expanded(
                  child: _buildModernDetailItem(
                  icon: Icons.thermostat,
                  label: 'Feels Like',
                  value: '${weather.feelsLike.round()}°C',
                    color: Colors.orange,
                    isDarkMode: isDarkMode,
                ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernDetailItem(
                  icon: Icons.water_drop,
                  label: 'Humidity',
                  value: '${weather.humidity}%',
                    color: Colors.blue,
                    isDarkMode: isDarkMode,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildModernDetailItem(
                  icon: Icons.air,
                  label: 'Wind Speed',
                  value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                    color: Colors.green,
                    isDarkMode: isDarkMode,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernDetailItem(
                    icon: Icons.visibility,
                    label: 'Visibility',
                    value: 'Good',
                    color: Colors.purple,
                    isDarkMode: isDarkMode,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDarkMode,
  }) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.05) 
        : Colors.white.withOpacity(0.1);
    final borderColor = isDarkMode 
        ? Colors.white.withOpacity(0.05) 
        : Colors.white.withOpacity(0.1);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Column(
      children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
              color: Colors.white.withOpacity(0.7),
              fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
            style: const TextStyle(
              fontSize: 16,
            fontWeight: FontWeight.bold,
              color: Colors.white,
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildModernForecastCard(WeatherForecast forecast, bool isDarkMode) {
    print('=== FORECAST CARD DEBUG ===');
    print('Forecast daily count: ${forecast.dailyForecast.length}');
    print('Forecast daily dates: ${forecast.dailyForecast.map((w) => '${w.dateTime.day}/${w.dateTime.month}').toList()}');
    print('Forecast daily temps: ${forecast.dailyForecast.map((w) => '${w.temperature.round()}°C').toList()}');
    print('=== END FORECAST CARD DEBUG ===');
    
    final cardColor = isDarkMode 
        ? Colors.white.withOpacity(0.15) 
        : Colors.white.withOpacity(0.25);
    final borderColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cardColor,
            isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
              '5-Day Forecast',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                    color: Colors.white,
              ),
            ),
              ],
            ),
            const SizedBox(height: 20),
            
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: forecast.dailyForecast.length,
                itemBuilder: (context, index) {
                  final weather = forecast.dailyForecast[index];
                  final itemColor = isDarkMode 
                      ? Colors.white.withOpacity(0.05) 
                      : Colors.white.withOpacity(0.1);
                  final itemBorderColor = isDarkMode 
                      ? Colors.white.withOpacity(0.05) 
                      : Colors.white.withOpacity(0.1);
                  
                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: itemColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: itemBorderColor,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('E').format(weather.dateTime),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildAnimatedWeatherIcon(weather.icon, 30),
                        const SizedBox(height: 8),
                        Text(
                          '${weather.temperature.round()}°',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message, bool isDarkMode) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    final buttonColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
            Icons.error_outline,
              size: 50,
              color: Colors.white,
          ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Error loading weather data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Container(
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextButton(
            onPressed: () {
              context.read<WeatherBloc>().add(GetCurrentLocation());
            },
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationErrorWidget(String message, bool isDarkMode) {
    final containerColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    final buttonColor = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : Colors.white.withOpacity(0.2);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
            Icons.location_off,
              size: 50,
              color: Colors.white,
          ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Location Access Required',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Container(
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextButton(
            onPressed: () {
              context.read<WeatherBloc>().add(GetCurrentLocation());
            },
              child: const Text(
                'Enable Location',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedWeatherIcon(String iconCode, double size) {
    final iconColor = Colors.white; // Always use white for better visibility

    switch (iconCode) {
      case '01d':
        return _buildAnimatedSun(size, iconColor);
      case '01n':
        return _buildAnimatedMoon(size, iconColor);
      case '02d':
      case '02n':
        return _buildAnimatedCloud(size, iconColor);
      case '03d':
      case '03n':
        return _buildAnimatedCloud(size, iconColor);
      case '04d':
      case '04n':
        return _buildAnimatedCloud(size, iconColor);
      case '09d':
      case '09n':
        return _buildAnimatedRain(size, iconColor);
      case '10d':
        return _buildAnimatedSunWithRain(size, iconColor);
      case '10n':
        return _buildAnimatedMoonWithRain(size, iconColor);
      case '11d':
      case '11n':
        return _buildAnimatedThunder(size, iconColor);
      case '13d':
      case '13n':
        return _buildAnimatedSnow(size, iconColor);
      case '50d':
      case '50n':
        return _buildAnimatedMist(size, iconColor);
      default:
        return _buildAnimatedSun(size, iconColor);
    }
  }

  Widget _buildAnimatedSun(double size, Color color) {
    return AnimatedBuilder(
      animation: _sunRotation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _sunRotation.value * 2 * 3.14159,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.8),
                  color.withOpacity(0.4),
                  color.withOpacity(0.1),
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
            child: Icon(
              Icons.wb_sunny,
              size: size * 0.6,
              color: color,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedMoon(double size, Color color) {
    return AnimatedBuilder(
      animation: _sunRotation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _sunRotation.value * 2 * 3.14159 * 0.5,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.6),
                  color.withOpacity(0.3),
                  color.withOpacity(0.1),
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
            child: Icon(
              Icons.nightlight_round,
              size: size * 0.6,
              color: color,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedCloud(double size, Color color) {
    return AnimatedBuilder(
      animation: _cloudFloat,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_cloudFloat.value, 0),
          child: Container(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.cloud,
                  size: size * 0.8,
                  color: color.withOpacity(0.8),
                ),
                Positioned(
                  top: size * 0.2,
                  left: size * 0.2,
                  child: Icon(
                    Icons.cloud,
                    size: size * 0.4,
                    color: color.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedRain(double size, Color color) {
    return AnimatedBuilder(
      animation: _rainFall,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.cloud,
                size: size * 0.7,
                color: color.withOpacity(0.8),
              ),
              // Rain drops
              ...List.generate(3, (index) {
                return Positioned(
                  bottom: size * 0.1 + (index * size * 0.15),
                  left: size * 0.2 + (index * size * 0.2),
                  child: Transform.translate(
                    offset: Offset(0, _rainFall.value),
                    child: Container(
                      width: 2,
                      height: size * 0.2,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSunWithRain(double size, Color color) {
    return AnimatedBuilder(
      animation: _rainFall,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildAnimatedSun(size * 0.8, color),
              // Rain drops
              ...List.generate(2, (index) {
                return Positioned(
                  bottom: size * 0.05 + (index * size * 0.15),
                  left: size * 0.3 + (index * size * 0.4),
                  child: Transform.translate(
                    offset: Offset(0, _rainFall.value),
                    child: Container(
                      width: 2,
                      height: size * 0.15,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedMoonWithRain(double size, Color color) {
    return AnimatedBuilder(
      animation: _rainFall,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildAnimatedMoon(size * 0.8, color),
              // Rain drops
              ...List.generate(2, (index) {
                return Positioned(
                  bottom: size * 0.05 + (index * size * 0.15),
                  left: size * 0.3 + (index * size * 0.4),
                  child: Transform.translate(
                    offset: Offset(0, _rainFall.value),
                    child: Container(
                      width: 2,
                      height: size * 0.15,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedThunder(double size, Color color) {
    return AnimatedBuilder(
      animation: _thunderFlash,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.cloud,
                size: size * 0.7,
                color: color.withOpacity(0.8),
              ),
              Positioned(
                bottom: size * 0.1,
                child: Icon(
                  Icons.flash_on,
                  size: size * 0.4,
                  color: color.withOpacity(_thunderFlash.value),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSnow(double size, Color color) {
    return AnimatedBuilder(
      animation: _snowFall,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.cloud,
                size: size * 0.7,
                color: color.withOpacity(0.8),
              ),
              // Snow flakes
              ...List.generate(4, (index) {
                return Positioned(
                  bottom: size * 0.1 + (index * size * 0.12),
                  left: size * 0.2 + (index * size * 0.15),
                  child: Transform.translate(
                    offset: Offset(_snowFall.value * 0.5, _snowFall.value),
                    child: Icon(
                      Icons.ac_unit,
                      size: size * 0.1,
                      color: color.withOpacity(0.8),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedMist(double size, Color color) {
    return AnimatedBuilder(
      animation: _mistOpacity,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.cloud,
                size: size * 0.7,
                color: color.withOpacity(0.6),
              ),
              Positioned(
                bottom: size * 0.2,
                child: Icon(
                  Icons.waves,
                  size: size * 0.4,
                  color: color.withOpacity(_mistOpacity.value),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Thor's Hammer (Mjölnir) Custom Painter
class ThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Hammer head (rectangular)
    final hammerHeadWidth = size.width * 0.6;
    final hammerHeadHeight = size.height * 0.3;
    final hammerHeadRect = Rect.fromCenter(
      center: Offset(centerX, centerY - size.height * 0.15),
      width: hammerHeadWidth,
      height: hammerHeadHeight,
    );
    
    // Rounded corners for hammer head
    final hammerHeadRRect = RRect.fromRectAndRadius(
      hammerHeadRect,
      const Radius.circular(8),
    );
    
    // Hammer handle
    final handleWidth = size.width * 0.08;
    final handleHeight = size.height * 0.6;
    final handleRect = Rect.fromCenter(
      center: Offset(centerX, centerY + size.height * 0.2),
      width: handleWidth,
      height: handleHeight,
    );
    
    // Draw hammer head
    canvas.drawRRect(hammerHeadRRect, paint);
    canvas.drawRRect(hammerHeadRRect, strokePaint);
    
    // Draw hammer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(4)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(4)),
      strokePaint,
    );
    
    // Add some metallic shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final shineRect = Rect.fromLTWH(
      hammerHeadRect.left + hammerHeadWidth * 0.1,
      hammerHeadRect.top + hammerHeadHeight * 0.1,
      hammerHeadWidth * 0.3,
      hammerHeadHeight * 0.8,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(shineRect, const Radius.circular(4)),
      shinePaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Mini Thor's Hammer (Mjölnir) Custom Painter for App Bar
class MiniThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Hammer head (rectangular)
    final hammerHeadWidth = size.width * 0.6;
    final hammerHeadHeight = size.height * 0.3;
    final hammerHeadRect = Rect.fromCenter(
      center: Offset(centerX, centerY - size.height * 0.15),
      width: hammerHeadWidth,
      height: hammerHeadHeight,
    );
    
    // Rounded corners for hammer head
    final hammerHeadRRect = RRect.fromRectAndRadius(
      hammerHeadRect,
      const Radius.circular(4),
    );
    
    // Hammer handle
    final handleWidth = size.width * 0.08;
    final handleHeight = size.height * 0.6;
    final handleRect = Rect.fromCenter(
      center: Offset(centerX, centerY + size.height * 0.2),
      width: handleWidth,
      height: handleHeight,
    );
    
    // Draw hammer head
    canvas.drawRRect(hammerHeadRRect, paint);
    canvas.drawRRect(hammerHeadRRect, strokePaint);
    
    // Draw hammer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(2)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(2)),
      strokePaint,
    );
    
    // Add metallic shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final shineRect = Rect.fromLTWH(
      hammerHeadRect.left + hammerHeadWidth * 0.1,
      hammerHeadRect.top + hammerHeadHeight * 0.1,
      hammerHeadWidth * 0.3,
      hammerHeadHeight * 0.8,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(shineRect, const Radius.circular(2)),
      shinePaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 