# Quick Start Guide - Weathor

Get your weather app running in 5 minutes!

## 🚀 Quick Setup

### 1. Prerequisites
- Flutter SDK installed
- Android Studio / VS Code
- Git

### 2. Clone and Setup
```bash
git clone <repository-url>
cd weathor
flutter pub get
```

### 3. Configure API Keys

#### OpenWeatherMap API
1. Go to [OpenWeatherMap](https://openweathermap.org/api)
2. Sign up for a free account
3. Get your API key
4. Copy `lib/utils/secrets_template.dart` to `lib/utils/secrets.dart`
5. Replace `YOUR_OPENWEATHER_API_KEY` with your actual key

#### Firebase Setup
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication → Email/Password
4. Download `google-services.json` for Android
5. Download `GoogleService-Info.plist` for iOS
6. Place files in:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

### 4. Run the App
```bash
flutter run
```

## 📱 App Features

### Authentication
- ✅ Email/password login
- ✅ User registration
- ✅ Secure authentication

### Weather Data
- ✅ Current weather display
- ✅ 5-day forecast
- ✅ Location-based weather
- ✅ Offline caching

### UI/UX
- ✅ Beautiful gradient design
- ✅ Responsive layout
- ✅ Loading states
- ✅ Error handling

## 🔧 Troubleshooting

### Common Issues

**1. "Target of URI doesn't exist" errors**
- Run `flutter pub get` to install dependencies

**2. Firebase not working**
- Check that `google-services.json` is in `android/app/`
- Verify Firebase project configuration

**3. Location not working**
- Check device location permissions
- Ensure location services are enabled

**4. Weather data not loading**
- Verify OpenWeatherMap API key
- Check internet connection
- Try refreshing the app

### Getting Help
- Check the full [README.md](README.md)
- Review error messages in console
- Ensure all API keys are correctly configured

## 🎉 You're Ready!

Your Weathor app should now be running with:
- ✅ Firebase authentication
- ✅ OpenWeatherMap integration
- ✅ Location services
- ✅ Offline caching
- ✅ Beautiful UI

Happy coding! 🌤️ 