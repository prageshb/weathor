// Copy this file to secrets.dart and fill in your actual API keys
class Secrets {
  // OpenWeatherMap API Key - Replace with your actual API key
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
  
  // OpenWeatherMap API Base URL
  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  
  // Firebase Configuration - Replace with your actual Firebase config
  static const String firebaseProjectId = 'your-firebase-project-id';
  static const String firebaseApiKey = 'your-firebase-api-key';
  static const String firebaseAppId = 'your-firebase-app-id';
  static const String firebaseMessagingSenderId = 'your-sender-id';
  
  // App Configuration
  static const String appName = 'Weathor';
  static const String appVersion = '1.0.0';
  
  // Cache Configuration
  static const String weatherCacheBox = 'weather_cache';
  static const String userPreferencesBox = 'user_preferences';
  static const Duration cacheExpiration = Duration(minutes: 30);
} 