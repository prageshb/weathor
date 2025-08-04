#!/bin/bash

echo "🚀 Welcome to Weathor Setup!"
echo "=============================="

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first:"
    echo "   https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter is installed"

# Get dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Check if secrets.dart exists
if [ ! -f "lib/utils/secrets.dart" ]; then
    echo "❌ secrets.dart file not found!"
    exit 1
fi

echo ""
echo "🔧 Configuration Required:"
echo "=========================="
echo "1. OpenWeatherMap API Key:"
echo "   - Sign up at https://openweathermap.org/api"
echo "   - Get your API key"
echo "   - Update lib/utils/secrets.dart"
echo ""
echo "2. Firebase Configuration:"
echo "   - Create a Firebase project at https://console.firebase.google.com"
echo "   - Enable Authentication with Email/Password"
echo "   - Download google-services.json for Android"
echo "   - Download GoogleService-Info.plist for iOS"
echo "   - Place files in android/app/ and ios/Runner/ respectively"
echo "   - Update Firebase config in lib/utils/secrets.dart"
echo ""
echo "3. Location Permissions:"
echo "   - Android: Already configured in AndroidManifest.xml"
echo "   - iOS: Already configured in Info.plist"
echo ""
echo "4. Run the app:"
echo "   flutter run"
echo ""
echo "📚 For detailed setup instructions, see README.md"
echo ""
echo "🎉 Setup complete! Happy coding!" 