# 🌩️ Weathor - Thor's Weather Realm

A beautiful, modern weather app built with Flutter, featuring Thor-themed design, Firebase authentication, and OpenWeatherMap API integration.

## 📱 App Overview

Weathor is a feature-rich weather application that combines modern UI/UX with powerful weather forecasting capabilities. The app features a unique Thor-themed design with custom animations, dark/light theme support, and comprehensive weather data.

### 🎨 Key Features

- **Thor-themed Design**: Custom Thor's hammer animations and lightning effects
- **Real-time Weather**: Current weather and 5-day forecasts
- **Location Search**: Search and select any location worldwide
- **Dark/Light Theme**: Seamless theme switching with persistence
- **Firebase Authentication**: Secure user registration and login
- **Profile Management**: User profiles with image upload capabilities
- **Session Persistence**: Users stay logged in across app restarts
- **Offline Support**: Cached weather data for offline viewing
- **GPS Integration**: Automatic location detection
- **Password Reset**: Forgot password functionality

## 🏗️ Project Structure

```
weathor/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── firebase_options.dart     # Firebase configuration
│   ├── blocs/                    # State management
│   │   ├── auth/
│   │   │   └── auth_bloc.dart   # Authentication state management
│   │   ├── weather/
│   │   │   └── weather_bloc.dart # Weather data state management
│   │   └── theme/
│   │       └── theme_bloc.dart  # Theme state management
│   ├── screens/                  # UI screens
│   │   ├── splash_screen.dart    # App loading screen
│   │   ├── login_screen.dart     # User login
│   │   ├── register_screen.dart  # User registration
│   │   ├── home_screen.dart      # Main weather display
│   │   ├── location_search_screen.dart # Location search
│   │   └── profile_screen.dart   # User profile management
│   ├── services/                 # Business logic
│   │   ├── auth_service.dart     # Firebase authentication
│   │   ├── weather_service.dart  # OpenWeatherMap API
│   │   └── profile_service.dart  # User profile management
│   ├── models/                   # Data models
│   │   ├── weather.dart          # Weather data models
│   │   └── user_profile.dart     # User profile model
│   ├── widgets/                  # Reusable widgets
│   │   └── theme_switcher.dart   # Theme toggle widget
│   └── utils/                    # Utilities
│       ├── app_theme.dart        # App theming
│       ├── secrets.dart          # API keys and secrets
│       └── secrets_template.dart # Template for secrets
├── assets/                       # App assets
│   ├── fonts/                    # Custom fonts
│   └── app_icon/                 # App icons
├── android/                      # Android configuration
├── ios/                          # iOS configuration
└── pubspec.yaml                  # Dependencies
```

## 🔧 Dependencies

### Core Dependencies
```yaml
# Firebase
firebase_core: ^2.24.2
firebase_auth: ^4.15.3

# State Management
flutter_bloc: ^8.1.3
equatable: ^2.0.5

# Location & Permissions
geolocator: ^10.1.0
permission_handler: ^11.1.0

# HTTP & API
http: ^1.1.0
dio: ^5.4.0

# Local Storage
hive: ^2.2.3
hive_flutter: ^1.1.0
shared_preferences: ^2.2.2

# UI & Media
flutter_svg: ^2.0.9
lottie: ^2.7.0
image_picker: ^1.0.7

# Utilities
intl: ^0.19.0
weather_icons: ^3.0.0
```

### Dev Dependencies
```yaml
flutter_test: sdk: flutter
flutter_lints: ^3.0.0
flutter_launcher_icons: ^0.13.1
hive_generator: ^2.0.1
build_runner: ^2.4.7
```

## 🔐 Android Permissions

### Location Permissions
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

### Camera & Storage Permissions
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="29" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

### Internet Permission
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

## 🎭 BLoC Architecture

### Authentication BLoC (`lib/blocs/auth/auth_bloc.dart`)

#### Events
- `CheckAuthStatus`: Check current authentication status
- `SignInWithEmailAndPassword`: Sign in with email/password
- `RegisterWithEmailAndPassword`: Register new user
- `SignOut`: Sign out current user
- `SendEmailVerification`: Send email verification
- `ResetPassword`: Send password reset email

#### States
- `AuthInitial`: Initial state
- `AuthLoading`: Loading state
- `Authenticated`: User is authenticated
- `Unauthenticated`: User is not authenticated
- `AuthError`: Authentication error
- `EmailVerificationSent`: Email verification sent
- `PasswordResetSent`: Password reset email sent

#### Key Methods
```dart
void _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit)
Future<void> _onSignInWithEmailAndPassword(SignInWithEmailAndPassword event, Emitter<AuthState> emit)
Future<void> _onRegisterWithEmailAndPassword(RegisterWithEmailAndPassword event, Emitter<AuthState> emit)
Future<void> _onSignOut(SignOut event, Emitter<AuthState> emit)
Future<void> _onResetPassword(ResetPassword event, Emitter<AuthState> emit)
```

### Weather BLoC (`lib/blocs/weather/weather_bloc.dart`)

#### Events
- `GetCurrentLocation`: Get current GPS location
- `UseSavedLocation`: Use previously saved location
- `RefreshWeather`: Refresh weather for specific coordinates

#### States
- `WeatherInitial`: Initial state
- `WeatherLoading`: Loading weather data
- `WeatherLoaded`: Weather data loaded successfully
- `WeatherError`: Weather data error
- `LocationError`: Location service error

#### Key Methods
```dart
Future<void> _onGetCurrentLocation(GetCurrentLocation event, Emitter<WeatherState> emit)
Future<void> _onUseSavedLocation(UseSavedLocation event, Emitter<WeatherState> emit)
Future<void> _onRefreshWeather(RefreshWeather event, Emitter<WeatherState> emit)
Future<void> _fetchWeatherForLocation(double latitude, double longitude, Emitter<WeatherState> emit)
Future<void> _saveLocation(double latitude, double longitude)
Future<Map<String, double>?> _loadLocation()
```

### Theme BLoC (`lib/blocs/theme/theme_bloc.dart`)

#### Events
- `ToggleTheme`: Toggle between light/dark theme
- `SetTheme`: Set specific theme
- `LoadTheme`: Load saved theme preference

#### States
- `ThemeInitial`: Initial state
- `ThemeLoaded`: Theme loaded with current mode

#### Key Methods
```dart
Future<void> _onToggleTheme(ToggleTheme event, Emitter<ThemeState> emit)
Future<void> _onSetTheme(SetTheme event, Emitter<ThemeState> emit)
Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit)
```

## 🛠️ Services

### Authentication Service (`lib/services/auth_service.dart`)

#### Key Methods
```dart
User? get currentUser
Stream<User?> get authStateChanges
Future<UserCredential> signInWithEmailAndPassword(String email, String password)
Future<UserCredential> registerWithEmailAndPassword(String email, String password)
Future<void> signOut()
Future<void> sendEmailVerification()
Future<void> resetPassword(String email)
String _handleAuthError(dynamic error)
```

#### Error Handling
- Handles Firebase type casting errors
- Provides user-friendly error messages
- Supports mock authentication for testing

### Weather Service (`lib/services/weather_service.dart`)

#### Key Methods
```dart
Future<Weather> getCurrentWeather(double lat, double lon)
Future<WeatherForecast> getWeatherForecast(double lat, double lon)
Future<Position> getCurrentLocation()
Future<List<Map<String, dynamic>>> searchLocations(String query)
Future<void> clearCache()
```

#### Features
- OpenWeatherMap API integration
- Geocoding for location search
- Weather data caching with Hive
- Location permission handling
- Error handling and fallback to cached data

### Profile Service (`lib/services/profile_service.dart`)

#### Key Methods
```dart
Future<UserProfile?> getUserProfile(String userId)
Future<void> saveUserProfile(UserProfile profile)
Future<File?> pickImageFromCamera()
Future<File?> pickImageFromGallery()
Future<String?> updateProfileImage(String userId, File imageFile)
Future<UserProfile?> updateProfile({...})
Future<UserProfile> createProfile({required String userId, required String email})
```

#### Features
- Camera and gallery image picking
- Permission handling for camera access
- Profile data persistence with Hive
- Image compression and optimization

## 📊 Data Models

### Weather Model (`lib/models/weather.dart`)

#### Weather Class
```dart
class Weather extends Equatable {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final DateTime dateTime;
  final String location;
}
```

#### WeatherForecast Class
```dart
class WeatherForecast extends Equatable {
  final List<Weather> dailyForecast;
  final List<Weather> hourlyForecast;
}
```

#### Key Methods
```dart
factory Weather.fromJson(Map<String, dynamic> json)
Map<String, dynamic> toJson()
factory WeatherForecast.fromJson(Map<String, dynamic> json)
Map<String, dynamic> toJson()
```

### User Profile Model (`lib/models/user_profile.dart`)

#### UserProfile Class
```dart
class UserProfile {
  final String userId;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? profileImagePath;
  final DateTime? dateOfBirth;
  final String? location;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### Key Methods
```dart
String get fullName
String get displayName
UserProfile copyWith({...})
Map<String, dynamic> toJson()
factory UserProfile.fromJson(Map<String, dynamic> json)
factory UserProfile.create({required String userId, required String email})
```

## 🎨 UI Components

### Screens

#### Splash Screen (`lib/screens/splash_screen.dart`)
- Thor's hammer rotation animation
- Lightning effects
- App title with Thor theme
- Automatic navigation based on auth status

#### Login Screen (`lib/screens/login_screen.dart`)
- Thor-themed design with hammer logo
- Email/password validation
- Forgot password dialog
- Loading states and error handling
- Navigation to registration

#### Register Screen (`lib/screens/register_screen.dart`)
- Consistent Thor theme
- Form validation
- Password strength requirements
- Loading states

#### Home Screen (`lib/screens/home_screen.dart`)
- Current weather display
- 5-day forecast
- Location search integration
- Theme-aware design
- Custom weather animations
- Glassmorphism effects

#### Location Search Screen (`lib/screens/location_search_screen.dart`)
- Real-time location search
- Debounced search input
- Location selection
- "My Location" button
- Thor-themed design

#### Profile Screen (`lib/screens/profile_screen.dart`)
- User profile management
- Image upload (camera/gallery)
- Profile editing
- Theme switcher
- Thor-themed design

### Widgets

#### Theme Switcher (`lib/widgets/theme_switcher.dart`)
- Animated sun/moon icons
- Smooth theme transitions
- Persistent theme storage

## 🎭 Animations

### Custom Painters

#### ThorHammerPainter
```dart
class ThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draws Thor's hammer (Mjölnir) with metallic effects
  }
}
```

#### MiniThorHammerPainter
```dart
class MiniThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draws smaller version for app bars
  }
}
```

### Animation Controllers
- `_hammerController`: Controls hammer rotation
- `_lightningController`: Controls lightning effects
- `_fadeController`: Controls fade transitions
- `_slideController`: Controls slide animations

### Weather Animations
- Cloud floating animations
- Rain/snow fall effects
- Thunder flash effects
- Mist opacity animations

## 🎨 Theming

### App Theme (`lib/utils/app_theme.dart`)

#### Light Theme
- Primary color: `#0700FF`
- Background: `#F5F5F5`
- Surface: White
- Text: `#1A1A1A`

#### Dark Theme
- Background: `#121212`
- Surface: `#1E1E1E`
- Text: White
- Secondary text: `#B3B3B3`

#### Theme Features
- Custom font family (Inter)
- Consistent border radius (12px)
- Glassmorphism effects
- Smooth transitions
- Persistent theme storage

## 🔐 Authentication Flow

### Login Process
1. User enters email/password
2. Form validation
3. Firebase authentication
4. Success: Navigate to home
5. Error: Show error message

### Registration Process
1. User enters email/password
2. Form validation
3. Firebase user creation
4. Success: Navigate to home
5. Error: Show error message

### Password Reset
1. User clicks "Forgot Password"
2. Email input dialog
3. Firebase password reset
4. Success: Show confirmation
5. Error: Show error message

### Session Persistence
- Firebase auth state listener
- Automatic login on app restart
- SharedPreferences for theme
- Hive for weather cache

## 🌤️ Weather Features

### Current Weather
- Temperature (current and feels like)
- Humidity percentage
- Wind speed
- Weather description
- Weather icon
- Location name

### 5-Day Forecast
- Daily weather predictions
- Temperature ranges
- Weather conditions
- Icons for each day

### Location Services
- GPS location detection
- Location permission handling
- Location search with geocoding
- Saved location persistence

### Weather Data Caching
- Hive database for offline storage
- 30-minute cache validity
- Automatic cache clearing
- Fallback to cached data

## 📱 Platform Support

### Android
- Minimum SDK: API 21
- Target SDK: API 34
- Custom app icon
- Adaptive icons
- Permission handling

### iOS
- iOS 12.0+
- Custom app icon
- Permission handling
- Camera and photo library access

### Web
- Responsive design
- PWA capabilities
- Offline support

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0.0+
- Dart SDK 3.0.0+
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/weathor.git
cd weathor
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Setup Firebase**
   - Create a Firebase project
   - Add Android/iOS apps
   - Download `google-services.json` and `GoogleService-Info.plist`
   - Place in `android/app/` and `ios/Runner/` respectively

4. **Configure API Keys**
   - Copy `lib/utils/secrets_template.dart` to `lib/utils/secrets.dart`
   - Add your OpenWeatherMap API key
   - Add Firebase configuration

5. **Run the app**
```bash
flutter run
```

### Testing

#### Unit Tests
```bash
flutter test
```

#### Widget Tests
```bash
flutter test test/widget_test.dart
```

#### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 🔧 Configuration

### Environment Variables
```dart
// lib/utils/secrets.dart
class Secrets {
  static const String openWeatherApiKey = 'your_api_key_here';
  static const String weatherCacheBox = 'weather_cache';
  static const String userPreferencesBox = 'user_preferences';
}
```

### Firebase Configuration
- Authentication enabled
- Email/password sign-in method
- Password reset enabled
- Email verification (optional)

### API Configuration
- OpenWeatherMap API key
- Geocoding API enabled
- Weather data caching
- Error handling

## 📊 Performance Optimizations

### Caching Strategy
- Weather data cached for 30 minutes
- User preferences persisted
- Theme settings saved
- Location data cached

### Image Optimization
- Profile images compressed
- Max dimensions: 800x800
- Quality: 80%
- Automatic resizing

### Memory Management
- Proper disposal of controllers
- Efficient widget rebuilding
- Minimal state updates
- Resource cleanup

## 🐛 Error Handling

### Authentication Errors
- Network connectivity issues
- Invalid credentials
- User not found
- Account disabled
- Too many requests

### Weather API Errors
- API rate limiting
- Invalid coordinates
- Network timeouts
- Cache fallback

### Location Errors
- Permission denied
- Location services disabled
- GPS unavailable
- Timeout errors

## 🔒 Security

### API Key Protection
- Keys stored in separate file
- Not committed to version control
- Template file provided

### User Data Protection
- Firebase security rules
- Local data encryption (Hive)
- Secure password handling
- Session management

### Permission Handling
- Runtime permission requests
- Graceful permission denial
- User-friendly error messages
- Fallback functionality

## 📈 Future Enhancements

### Planned Features
- Push notifications for weather alerts
- Weather widgets for home screen
- Historical weather data
- Weather maps integration
- Social sharing features
- Multiple language support

### Technical Improvements
- Unit test coverage
- Integration tests
- Performance monitoring
- Analytics integration
- CI/CD pipeline

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- OpenWeatherMap for weather data
- Firebase for authentication
- Flutter team for the amazing framework
- Thor for the inspiration 🗡️⚡

---

**Weathor** - Where weather meets the power of Thor! ⚡🌩️ 