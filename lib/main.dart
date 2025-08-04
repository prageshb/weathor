import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weathor/blocs/auth/auth_bloc.dart';
import 'package:weathor/blocs/weather/weather_bloc.dart';
import 'package:weathor/blocs/theme/theme_bloc.dart';
import 'package:weathor/services/auth_service.dart';
import 'package:weathor/services/weather_service.dart';
import 'package:weathor/screens/splash_screen.dart';
import 'package:weathor/utils/app_theme.dart';
import 'package:weathor/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with error handling
  try {
    print('Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue without Firebase for now
  }
  
  // Initialize Hive
  try {
    await Hive.initFlutter();
    await Hive.openBox('weather_cache');
    await Hive.openBox('user_preferences');
  } catch (e) {
    print('Hive initialization error: $e');
  }
  
  runApp(const WeathorApp());
}

class WeathorApp extends StatelessWidget {
  const WeathorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(
            authService: AuthService(),
          )..add(CheckAuthStatus()),
        ),
        BlocProvider<WeatherBloc>(
          create: (context) => WeatherBloc(
            weatherService: WeatherService(),
          ),
        ),
        BlocProvider<ThemeBloc>(
          create: (context) => ThemeBloc(),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Weathor',
            debugShowCheckedModeBanner: false,
            theme: themeState is ThemeLoaded && themeState.isDarkMode 
                ? AppTheme.darkTheme 
                : AppTheme.lightTheme,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
} 