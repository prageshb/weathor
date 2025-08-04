import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weathor/models/weather.dart';
import 'package:weathor/services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Events
abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class GetCurrentLocation extends WeatherEvent {}

class UseSavedLocation extends WeatherEvent {}

class RefreshWeather extends WeatherEvent {
  final double latitude;
  final double longitude;

  const RefreshWeather({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

// States
abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final Weather currentWeather;
  final WeatherForecast? forecast;
  final Position location;

  const WeatherLoaded({
    required this.currentWeather,
    this.forecast,
    required this.location,
  });

  @override
  List<Object?> get props => [currentWeather, forecast, location];
}

class WeatherError extends WeatherState {
  final String message;

  const WeatherError({required this.message});

  @override
  List<Object?> get props => [message];
}

class LocationError extends WeatherState {
  final String message;

  const LocationError({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherService _weatherService;

  WeatherBloc({required WeatherService weatherService})
      : _weatherService = weatherService,
        super(WeatherInitial()) {
    on<GetCurrentLocation>(_onGetCurrentLocation);
    on<UseSavedLocation>(_onUseSavedLocation);
    on<RefreshWeather>(_onRefreshWeather);
  }

  // Save location to SharedPreferences
  Future<void> _saveLocation(double latitude, double longitude) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('selected_latitude', latitude);
      await prefs.setDouble('selected_longitude', longitude);
      print('Location saved: $latitude, $longitude');
    } catch (e) {
      print('Error saving location: $e');
    }
  }

  // Load location from SharedPreferences
  Future<Map<String, double>?> _loadLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final latitude = prefs.getDouble('selected_latitude');
      final longitude = prefs.getDouble('selected_longitude');
      
      if (latitude != null && longitude != null) {
        print('Location loaded: $latitude, $longitude');
        return {
          'latitude': latitude,
          'longitude': longitude,
        };
      }
      return null;
    } catch (e) {
      print('Error loading location: $e');
      return null;
    }
  }

  Future<void> _onGetCurrentLocation(GetCurrentLocation event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());

    try {
      // Always get current GPS location
      print('Getting current GPS location');
      final position = await _weatherService.getCurrentLocation();
      
      // Save the current location
      await _saveLocation(position.latitude, position.longitude);
      
      await _fetchWeatherForLocation(position.latitude, position.longitude, emit);
    } catch (e) {
      emit(LocationError(message: e.toString()));
    }
  }

  Future<void> _onUseSavedLocation(UseSavedLocation event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());

    try {
      // Load saved location
      final savedLocation = await _loadLocation();
      
      if (savedLocation != null) {
        // Use saved location
        print('Using saved location: ${savedLocation['latitude']}, ${savedLocation['longitude']}');
        await _fetchWeatherForLocation(
          savedLocation['latitude']!,
          savedLocation['longitude']!,
          emit,
      );
        return;
      }

      // If no saved location, get current GPS location
      print('No saved location found, getting current GPS location');
      final position = await _weatherService.getCurrentLocation();
      
      // Save the current location
      await _saveLocation(position.latitude, position.longitude);
      
      await _fetchWeatherForLocation(position.latitude, position.longitude, emit);
    } catch (e) {
      emit(LocationError(message: e.toString()));
    }
  }

  Future<void> _onRefreshWeather(RefreshWeather event, Emitter<WeatherState> emit) async {
    print('=== WEATHER BLOC DEBUG ===');
    print('RefreshWeather event received');
    print('Coordinates: ${event.latitude}, ${event.longitude}');
    
    emit(WeatherLoading());

    try {
      // Clear cache first to ensure fresh data
      await _weatherService.clearCache();
      print('Cache cleared for fresh data');
      
      // Save the new location
      await _saveLocation(event.latitude, event.longitude);
      print('Location saved successfully');
      
      await _fetchWeatherForLocation(event.latitude, event.longitude, emit);
      print('Weather fetched successfully for coordinates: ${event.latitude}, ${event.longitude}');
    } catch (e) {
      print('Error in _onRefreshWeather: $e');
        emit(WeatherError(message: e.toString()));
      }
    print('=== END WEATHER BLOC DEBUG ===');
  }

  Future<void> _fetchWeatherForLocation(double latitude, double longitude, Emitter<WeatherState> emit) async {
    print('=== FETCH WEATHER DEBUG ===');
    print('Fetching weather for coordinates: $latitude, $longitude');
    
    try {
      final currentWeather = await _weatherService.getCurrentWeather(latitude, longitude);
      print('Current weather fetched: ${currentWeather.location}');
      
      final forecast = await _weatherService.getWeatherForecast(latitude, longitude);
      print('Forecast fetched: ${forecast.dailyForecast.length} daily entries');
      
      // Create a Position object for the location
      final position = Position(
        latitude: latitude,
        longitude: longitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );

      print('Created Position object: ${position.latitude}, ${position.longitude}');
      
      emit(WeatherLoaded(
        currentWeather: currentWeather,
        forecast: forecast,
        location: position,
      ));
      
      print('WeatherLoaded state emitted successfully');
    } catch (e) {
      print('Error in _fetchWeatherForLocation: $e');
      emit(WeatherError(message: e.toString()));
    }
    print('=== END FETCH WEATHER DEBUG ===');
  }
} 