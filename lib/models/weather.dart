import 'package:equatable/equatable.dart';

class Weather extends Equatable {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final DateTime dateTime;
  final String location;

  const Weather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.dateTime,
    required this.location,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    // Parse the timestamp - OpenWeather API returns Unix timestamp in seconds
    final int? timestamp = json['dt'] as int?;
    DateTime dateTime;
    
    if (timestamp != null) {
      // Convert seconds to milliseconds for DateTime.fromMillisecondsSinceEpoch
      dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    } else {
      dateTime = DateTime.now();
    }
    
    return Weather(
      temperature: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['main']?['feels_like'] as num?)?.toDouble() ?? 0.0,
      humidity: json['main']?['humidity'] as int? ?? 0,
      windSpeed: (json['wind']?['speed'] as num?)?.toDouble() ?? 0.0,
      description: json['weather']?[0]?['description'] as String? ?? 'Unknown',
      icon: json['weather']?[0]?['icon'] as String? ?? '01d',
      dateTime: dateTime,
      location: json['name'] as String? ?? 'Unknown Location',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'humidity': humidity,
      },
      'wind': {
        'speed': windSpeed,
      },
      'weather': [
        {
          'description': description,
          'icon': icon,
        }
      ],
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000, // Convert to seconds for API compatibility
      'name': location,
    };
  }

  @override
  List<Object?> get props => [
        temperature,
        feelsLike,
        humidity,
        windSpeed,
        description,
        icon,
        dateTime,
        location,
      ];
}

class WeatherForecast extends Equatable {
  final List<Weather> dailyForecast;
  final List<Weather> hourlyForecast;

  const WeatherForecast({
    required this.dailyForecast,
    required this.hourlyForecast,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dailyList = json['daily'] as List? ?? [];
    final List<dynamic> hourlyList = json['hourly'] as List? ?? [];

    return WeatherForecast(
      dailyForecast: dailyList
          .map((item) => Weather.fromJson(item as Map<String, dynamic>))
          .toList(),
      hourlyForecast: hourlyList
          .map((item) => Weather.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'daily': dailyForecast.map((weather) => weather.toJson()).toList(),
      'hourly': hourlyForecast.map((weather) => weather.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [dailyForecast, hourlyForecast];
}

class Location {
  final double latitude;
  final double longitude;
  final String? cityName;

  const Location({
    required this.latitude,
    required this.longitude,
    this.cityName,
  });

  @override
  String toString() {
    return 'Location(latitude: $latitude, longitude: $longitude, cityName: $cityName)';
  }
} 