import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Events
abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

class ToggleTheme extends ThemeEvent {}

class SetTheme extends ThemeEvent {
  final bool isDark;

  const SetTheme({required this.isDark});

  @override
  List<Object?> get props => [isDark];
}

class LoadTheme extends ThemeEvent {}

// States
abstract class ThemeState extends Equatable {
  const ThemeState();

  @override
  List<Object?> get props => [];
}

class ThemeInitial extends ThemeState {}

class ThemeLoaded extends ThemeState {
  final bool isDarkMode;

  const ThemeLoaded({required this.isDarkMode});

  @override
  List<Object?> get props => [isDarkMode];
}

// BLoC
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const String _themeKey = 'is_dark_mode';
  SharedPreferences? _prefs;
  bool _inMemoryTheme = false; // In-memory fallback

  ThemeBloc() : super(ThemeInitial()) {
    on<ToggleTheme>(_onToggleTheme);
    on<SetTheme>(_onSetTheme);
    on<LoadTheme>(_onLoadTheme);
  }

  Future<SharedPreferences> get _preferences async {
    if (_prefs == null) {
      try {
        _prefs = await SharedPreferences.getInstance();
        print('SharedPreferences initialized successfully');
      } catch (e) {
        print('Error initializing SharedPreferences: $e');
        // Return a mock instance for testing
        throw Exception('SharedPreferences not available');
      }
    }
    return _prefs!;
  }

  Future<void> _onToggleTheme(ToggleTheme event, Emitter<ThemeState> emit) async {
    try {
      final prefs = await _preferences;
      final currentTheme = prefs.getBool(_themeKey) ?? false;
      final newTheme = !currentTheme;
      
      await prefs.setBool(_themeKey, newTheme);
      emit(ThemeLoaded(isDarkMode: newTheme));
    } catch (e) {
      print('Error toggling theme: $e');
      // Keep current state on error
      emit(ThemeLoaded(isDarkMode: false));
    }
  }

  Future<void> _onSetTheme(SetTheme event, Emitter<ThemeState> emit) async {
    try {
      print('=== THEME DEBUG ===');
      print('Setting theme to: ${event.isDark}');
      
      _inMemoryTheme = event.isDark; // Update in-memory state
      
      try {
        final prefs = await _preferences;
        await prefs.setBool(_themeKey, event.isDark);
        print('Theme saved to SharedPreferences successfully');
      } catch (e) {
        print('SharedPreferences failed, using in-memory storage: $e');
      }
      
      emit(ThemeLoaded(isDarkMode: event.isDark));
      print('=== END THEME DEBUG ===');
    } catch (e) {
      print('=== THEME ERROR ===');
      print('Error setting theme: $e');
      print('Error type: ${e.runtimeType}');
      print('=== END THEME ERROR ===');
      // Use in-memory state as fallback
      _inMemoryTheme = event.isDark;
      emit(ThemeLoaded(isDarkMode: _inMemoryTheme));
    }
  }

  Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit) async {
    try {
      print('=== LOAD THEME DEBUG ===');
      
      try {
        final prefs = await _preferences;
        final isDarkMode = prefs.getBool(_themeKey) ?? false;
        _inMemoryTheme = isDarkMode; // Sync with in-memory state
        print('Loaded theme from SharedPreferences: $isDarkMode');
        emit(ThemeLoaded(isDarkMode: isDarkMode));
      } catch (e) {
        print('SharedPreferences failed, using in-memory theme: $e');
        emit(ThemeLoaded(isDarkMode: _inMemoryTheme));
      }
      
      print('=== END LOAD THEME DEBUG ===');
    } catch (e) {
      print('=== LOAD THEME ERROR ===');
      print('Error loading theme: $e');
      print('Error type: ${e.runtimeType}');
      print('=== END LOAD THEME ERROR ===');
      emit(ThemeLoaded(isDarkMode: _inMemoryTheme));
    }
  }
} 