import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weathor/models/weather.dart';
import 'package:weathor/utils/secrets.dart';

class WeatherService {
  static const String _apiKey = '6d083a253b3b441c86b8090885689545';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  
  // Geocoding API base URL
  static const String _geocodingUrl = 'http://api.openweathermap.org/geo/1.0';

  // Get current weather by coordinates
  Future<Weather> getCurrentWeather(double lat, double lon) async {
    final url = '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
    
    try {
      print('=== CURRENT WEATHER DEBUG ===');
      print('Fetching weather data from: $url');
      print('Coordinates: $lat, $lon');
      
      final response = await http.get(Uri.parse(url));
      
      print('Weather API response status: ${response.statusCode}');
      print('Weather API response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Parsed weather data: $data');
        print('Location name from API: ${data['name']}');
        print('Location coordinates from API: ${data['coord']}');
        
        final weather = Weather.fromJson(data);
        print('Created weather object: $weather');
        print('Weather location: ${weather.location}');
        
        // Clear cache and save new data
        await _clearCache();
        await _cacheWeatherData('current_weather', weather);
        
        print('=== END CURRENT WEATHER DEBUG ===');
        return weather;
      } else {
        throw Exception('Failed to load weather data: HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching weather data: $e');
      // Try to get cached data if API fails
      final cachedData = await _getCachedWeatherData('current_weather');
      if (cachedData != null) {
        print('Returning cached weather data');
        return cachedData;
      }
      throw Exception('Failed to load weather data: $e');
    }
  }

  // Get 5-day forecast by coordinates
  Future<WeatherForecast> getWeatherForecast(double lat, double lon) async {
    final url = '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
    
    try {
      print('=== FORECAST DEBUG ===');
      print('Fetching forecast data from: $url');
      print('Coordinates: $lat, $lon');
      
      final response = await http.get(Uri.parse(url));
      
      print('Forecast API response status: ${response.statusCode}');
      print('Forecast API response body length: ${response.body.length}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Parsed forecast data keys: ${data.keys.toList()}');
        print('City info: ${data['city']}');
        print('List count: ${(data['list'] as List?)?.length ?? 0}');
        
        final forecast = _parseForecastData(data);
        print('Created forecast object with ${forecast.dailyForecast.length} daily and ${forecast.hourlyForecast.length} hourly forecasts');
        
        // Clear cache and save new data
        await _clearCache();
        await _cacheWeatherData('weather_forecast', forecast);
        
        print('=== END FORECAST DEBUG ===');
        return forecast;
      } else {
        throw Exception('Failed to load forecast data: HTTP ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching forecast data: $e');
      // Try to get cached data if API fails
      final cachedData = await _getCachedWeatherData('weather_forecast');
      if (cachedData != null) {
        print('Returning cached forecast data');
        return cachedData as WeatherForecast;
      }
      throw Exception('Failed to load forecast data: $e');
    }
  }

  // Get current location
  Future<Position> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return position;
    } catch (e) {
      throw Exception('Failed to get location: $e');
    }
  }

  // New method: Search locations using OpenWeatherMap Geocoding API
  Future<List<Map<String, dynamic>>> searchLocations(String query) async {
    if (query.isEmpty) {
      return [];
    }

    final url = Uri.parse(
      '$_geocodingUrl/direct?q=${Uri.encodeComponent(query)}&limit=10&appid=$_apiKey',
    );

    try {
      final response = await http.get(url);
      print('Geocoding response: ${response.statusCode}');
      print('Geocoding data: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        return data.map((location) {
          return {
            'name': location['name'] ?? '',
            'lat': location['lat']?.toDouble() ?? 0.0,
            'lon': location['lon']?.toDouble() ?? 0.0,
            'country': location['country'] ?? '',
            'state': location['state'] ?? '',
            'displayName': _buildDisplayName(location),
          };
        }).toList();
      } else {
        print('Geocoding API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching locations: $e');
      return [];
    }
  }

  // Helper method to build a nice display name
  String _buildDisplayName(Map<String, dynamic> location) {
    final name = location['name'] ?? '';
    final state = location['state'] ?? '';
    final country = location['country'] ?? '';
    
    if (state.isNotEmpty && country.isNotEmpty) {
      return '$name, $state, $country';
    } else if (state.isNotEmpty) {
      return '$name, $state';
    } else if (country.isNotEmpty) {
      return '$name, $country';
    } else {
      return name;
    }
  }

  // Parse forecast data from API response
  WeatherForecast _parseForecastData(Map<String, dynamic> data) {
    final List<dynamic> list = data['list'] as List? ?? [];
    final List<Weather> hourlyForecast = [];
    final List<Weather> dailyForecast = [];

    print('=== FORECAST DEBUG ===');
    print('Total forecast entries: ${list.length}');
    print('Current time: ${DateTime.now()}');
    print('Today: ${DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)}');
    print('First few entries:');
    for (int i = 0; i < (list.length > 3 ? 3 : list.length); i++) {
      print('Entry $i: ${list[i]}');
    }

    // Group by day for daily forecast
    final Map<String, List<Weather>> dailyGroups = {};
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    for (var item in list) {
      try {
        final weather = Weather.fromJson(item as Map<String, dynamic>);
        final dateKey = '${weather.dateTime.year}-${weather.dateTime.month.toString().padLeft(2, '0')}-${weather.dateTime.day.toString().padLeft(2, '0')}';
        
        // Include today and future days for daily forecast
        final weatherDate = DateTime(weather.dateTime.year, weather.dateTime.month, weather.dateTime.day);
        print('Processing weather for date: $weatherDate, isAfterToday: ${!weatherDate.isBefore(today)}');
        
        if (!weatherDate.isBefore(today)) {
          if (!dailyGroups.containsKey(dateKey)) {
            dailyGroups[dateKey] = [];
          }
          dailyGroups[dateKey]!.add(weather);
        }
        
        // Add to hourly forecast (include all entries)
        hourlyForecast.add(weather);
      } catch (e) {
        print('Error parsing weather item: $e');
        print('Item data: $item');
        // Skip this item and continue
        continue;
      }
    }

    print('Daily groups: ${dailyGroups.keys.toList()}');
    dailyGroups.forEach((dateKey, weathers) {
      print('Date $dateKey: ${weathers.length} entries');
      weathers.forEach((w) => print('  - ${w.dateTime} (${w.temperature}°C)'));
    });

    // Get representative weather for each day (preferably around noon)
    final List<String> sortedDates = dailyGroups.keys.toList()..sort();
    
    for (String dateKey in sortedDates) {
      final weathers = dailyGroups[dateKey]!;
      if (weathers.isNotEmpty) {
        // Try to find weather around noon (12:00-14:00)
        Weather? noonWeather = weathers.where((w) {
          final hour = w.dateTime.hour;
          return hour >= 12 && hour <= 14;
        }).firstOrNull;
        
        // If no noon weather, try to find weather in the afternoon (12:00-18:00)
        if (noonWeather == null) {
          noonWeather = weathers.where((w) {
            final hour = w.dateTime.hour;
            return hour >= 12 && hour <= 18;
          }).firstOrNull;
        }
        
        // If still no afternoon weather, try morning (6:00-12:00)
        if (noonWeather == null) {
          noonWeather = weathers.where((w) {
            final hour = w.dateTime.hour;
            return hour >= 6 && hour <= 12;
          }).firstOrNull;
        }
        
        // If still no morning weather, take the middle entry
        if (noonWeather == null && weathers.length > 1) {
          noonWeather = weathers[weathers.length ~/ 2];
        }
        
        // Fallback to first entry
        noonWeather ??= weathers.first;
        
        print('Selected weather for $dateKey: ${noonWeather.dateTime} (${noonWeather.temperature}°C)');
        dailyForecast.add(noonWeather);
      }
    }

    print('Final daily forecast count: ${dailyForecast.length}');
    print('Daily forecast dates: ${dailyForecast.map((w) => '${w.dateTime.day}/${w.dateTime.month}').toList()}');
    print('=== END FORECAST DEBUG ===');

    return WeatherForecast(
      dailyForecast: dailyForecast.take(5).toList(),
      hourlyForecast: hourlyForecast.take(24).toList(),
    );
  }

  // Cache weather data
  Future<void> _cacheWeatherData(String key, dynamic data) async {
    final box = Hive.box(Secrets.weatherCacheBox);
    final cacheData = {
      'data': data.toJson(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await box.put(key, cacheData);
  }

  // Get cached weather data
  Future<dynamic> _getCachedWeatherData(String key) async {
    final box = Hive.box(Secrets.weatherCacheBox);
    final cacheData = box.get(key);
    
    if (cacheData != null) {
      final timestamp = cacheData['timestamp'] as int;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      
      // Check if cache is still valid (30 minutes)
      if (now.difference(cacheTime).inMinutes < 30) {
        final data = cacheData['data'];
        if (key == 'current_weather') {
          return Weather.fromJson(data);
        } else if (key == 'weather_forecast') {
          return WeatherForecast.fromJson(data);
        }
      }
    }
    
    return null;
  }

  // Clear cache
  Future<void> clearCache() async {
    final box = Hive.box(Secrets.weatherCacheBox);
    await box.clear();
  }

  // Clear specific cache keys
  Future<void> _clearCache() async {
    final box = Hive.box(Secrets.weatherCacheBox);
    await box.delete('current_weather');
    await box.delete('weather_forecast');
  }
} 