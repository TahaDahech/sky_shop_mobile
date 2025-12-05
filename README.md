# Sky Shop Mobile

A modern Flutter mobile e-commerce application with live shopping events, product catalog, cart management, and user authentication. Optimized for iOS and Android platforms.

## Flutter Version

- **Flutter SDK**: 3.24.0+ (stable channel)
- **Dart SDK**: ^3.9.2

## Architecture

This project follows a **Riverpod-based Layered Architecture** with clear separation of concerns:

### Architecture Layers

1. **Models Layer** (`lib/models/`)
   - Data models (User, Product, Cart, Order, Category, LiveEvent, etc.)
   - JSON serialization support

2. **Services Layer** (`lib/services/`)
   - Business logic and API interactions
   - Services: `AuthService`, `CartService`, `ApiService`, `StorageService`, `SocketService`
   - Mock services for development/testing (`MockApiService`, `MockSocketService`)

3. **Providers Layer** (`lib/providers/`)
   - Riverpod providers for state management
   - Dependency injection and reactive state
   - Providers expose services and derived state

4. **Presentation Layer** (`lib/screens/`)
   - UI screens using `ConsumerWidget`/`ConsumerStatefulWidget`
   - Screens consume providers via `ref.watch()` and `ref.read()`
   - Mobile-optimized navigation with bottom navigation bar

5. **Widgets Layer** (`lib/widgets/`)
   - Reusable UI components
   - Common widgets (OptimizedImage, custom app bars, etc.)
   - Live event widgets
   - Home screen widgets

6. **Utils Layer** (`lib/utils/`)
   - Helper functions and constants

### Key Architecture Patterns

- **State Management**: Riverpod for reactive state management
- **Dependency Injection**: Services injected via Riverpod providers
- **Navigation**: MaterialApp with Navigator (mobile-optimized)
- **Bottom Navigation**: IndexedStack for efficient screen persistence
- **Service-Oriented Design**: Business logic encapsulated in service classes
- **Local Storage**: SharedPreferences for user data and notifications persistence

### Mobile-Specific Features

- **Bottom Navigation Bar**: Custom bottom navigation with 5 main sections (Home, Events, Cart, Orders, Profile)
- **iOS-Style Navigation**: Platform-specific back buttons and navigation patterns
- **Local Data Persistence**: User authentication and notifications stored locally
- **Connectivity Monitoring**: Network status monitoring for offline handling
- **Native Performance**: Optimized for mobile devices with smooth scrolling and animations

## Tools & Dependencies

### Core Dependencies

- **State Management**: `flutter_riverpod: ^3.0.3`
- **Networking**: `dio: ^5.9.0`
- **Local Storage**: `shared_preferences: ^2.3.3`
- **Image Loading**: `cached_network_image: ^3.4.1`
- **SVG Support**: `flutter_svg: ^2.0.10+1`
- **Video Player**: `video_player: ^2.10.1`, `chewie: ^1.13.0`
- **UI Effects**: `shimmer: ^3.0.0`
- **JSON Serialization**: `json_annotation: ^4.9.0`
- **Connectivity**: `connectivity_plus: ^6.1.0`

### Development Dependencies

- **Linting**: `flutter_lints: ^6.0.0`, `riverpod_lint: ^3.0.3`
- **Code Generation**: `build_runner: ^2.7.1`, `json_serializable: ^6.11.2`, `riverpod_generator: ^3.0.3`

## Getting Started

### Prerequisites

- Flutter SDK 3.24.0 or higher
- Dart SDK 3.9.2 or higher
- Android Studio / Xcode (for native builds)
- Android SDK (for Android development)
- Xcode (for iOS development, macOS only)

### Installation

#### Step 1: Install Flutter

If you haven't installed Flutter yet:

1. **Download Flutter SDK**:
   - Visit [https://flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
   - Download Flutter SDK 3.24.0 or higher
   - Extract the zip file to your desired location

2. **Add Flutter to PATH**:
   - **Windows**: Add Flutter's `bin` directory to your system PATH
   - **macOS/Linux**: Add to your shell profile (`.bashrc`, `.zshrc`, etc.):
     ```bash
     export PATH="$PATH:`pwd`/flutter/bin"
     ```

3. **Verify Installation**:
   ```bash
   flutter doctor
   ```
   Fix any issues reported by `flutter doctor`

#### Step 2: Install Platform-Specific Tools

**For Android Development**:
- Install [Android Studio](https://developer.android.com/studio)
- Install Android SDK (API level 33 or higher)
- Accept Android licenses: `flutter doctor --android-licenses`
- Configure Android Studio with Flutter and Dart plugins

**For iOS Development** (macOS only):
- Install [Xcode](https://developer.apple.com/xcode/) from the App Store
- Install CocoaPods: `sudo gem install cocoapods`
- Open Xcode and accept license agreements

#### Step 3: Clone the Repository

```bash
git clone <repository-url>
cd sky_shop_mobile
```

#### Step 4: Install Dependencies

```bash
flutter pub get
```

#### Step 5: Run Code Generation

If the project uses code generation (JSON serialization, Riverpod generators):

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**Note**: Run this command again whenever you modify model classes or providers with code generation annotations.

#### Step 6: Configure the App (Optional)

If you need to configure API endpoints or other settings, check:
- `lib/config/api_config.dart` - API configuration
- `lib/config/theme_config.dart` - Theme configuration

#### Step 7: Run the App

**Check available devices**:
```bash
flutter devices
```

**Run on specific device**:
```bash
# For iOS (macOS only)
flutter run -d ios

# For Android
flutter run -d android

# For a specific device
flutter run -d <device-id>
```

**Run in debug mode** (default):
```bash
flutter run
```

**Run in release mode**:
```bash
flutter run --release
```

### Running on Emulator/Simulator

**Android Emulator**:
1. Open Android Studio
2. Tools → Device Manager
3. Create/Start an Android Virtual Device
4. Run: `flutter run`

**iOS Simulator** (macOS only):
1. Open Xcode
2. Xcode → Open Developer Tool → Simulator
3. Select a device (e.g., iPhone 15)
4. Run: `flutter run`

## Deployment

### Android

#### Build APK (for direct installation)
```bash
flutter build apk --release
```
The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

#### Build App Bundle (for Google Play Store)
```bash
flutter build appbundle --release
```
The AAB will be generated at: `build/app/outputs/bundle/release/app-release.aab`

#### Build Split APKs (for optimized downloads)
```bash
flutter build apk --split-per-abi
```
This creates separate APKs for different architectures (arm64-v8a, armeabi-v7a, x86_64).

### iOS

#### Build for iOS (requires macOS and Xcode)
```bash
flutter build ios --release
```

#### Build IPA for App Store
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "Any iOS Device" as target
3. Product → Archive
4. Follow the App Store submission process

**Note**: iOS builds require:
- macOS with Xcode installed
- Apple Developer account
- Valid provisioning profiles and certificates

### Configuration Files

#### Android
- **Package Name**: `android/app/build.gradle.kts`
- **App Icon**: `android/app/src/main/res/mipmap-*/`
- **Permissions**: `android/app/src/main/AndroidManifest.xml`

#### iOS
- **Bundle Identifier**: `ios/Runner.xcodeproj/project.pbxproj`
- **App Icon**: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- **Permissions**: `ios/Runner/Info.plist`

## Project Structure

```
lib/
├── app.dart                 # App configuration
├── main.dart                # Entry point with initialization
├── config/                  # Configuration files
│   ├── api_config.dart
│   └── theme_config.dart
├── models/                  # Data models
│   ├── app_user.dart
│   ├── cart.dart
│   ├── category.dart
│   ├── live_event.dart
│   ├── notification.dart
│   ├── order.dart
│   └── product.dart
├── providers/               # Riverpod providers
│   ├── auth_provider.dart
│   ├── cart_provider.dart
│   ├── category_provider.dart
│   ├── live_event_provider.dart
│   └── ...
├── screens/                 # UI screens
│   ├── main/
│   │   └── main_screen.dart        # Bottom navigation wrapper
│   ├── home/
│   │   └── home_screen.dart
│   ├── live/
│   │   └── live_event_screen.dart
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── profile/
│   └── ...
├── services/                # Business logic services
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── mock_api_service.dart
│   ├── socket_service.dart
│   └── storage_service.dart
├── utils/                   # Utilities and helpers
└── widgets/                 # Reusable widgets
    ├── common/
    ├── home/
    └── live/
```

## Features

- 🛍️ **Product Catalog** with categories and search
- 🛒 **Shopping Cart** with local persistence
- 🔐 **User Authentication** with session management
- 📺 **Live Shopping Events** with video streaming
- 🔔 **Notifications** with local storage
- 📦 **Order Management** with order history
- 🔍 **Product Search** with real-time filtering
- 💳 **Checkout Process** with order confirmation
- 📱 **Mobile-Optimized UI** with bottom navigation
- 🌐 **Offline Support** with connectivity monitoring

## Development Notes

- The app uses mock API data for development (see `assets/mock-api-data.json`)
- Services are designed to be easily replaceable with real API implementations
- User authentication state persists across app restarts using SharedPreferences
- Notifications are stored locally per user
- The app uses iOS-style navigation patterns for consistent UX
- Bottom navigation uses IndexedStack to maintain screen state

## Testing

### Run Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

## Troubleshooting

### Common Issues

1. **Build fails on iOS**:
   - Ensure Xcode is up to date
   - Run `pod install` in `ios/` directory
   - Clean build: `flutter clean && flutter pub get`

2. **Build fails on Android**:
   - Ensure Android SDK is properly configured
   - Check `local.properties` has correct SDK path
   - Clean build: `flutter clean && flutter pub get`

3. **Dependencies issues**:
   - Delete `pubspec.lock` and run `flutter pub get`
   - Clear Flutter cache: `flutter pub cache repair`

4. **Code generation errors**:
   - Delete `.dart_tool/` and `build/` directories
   - Run: `flutter pub run build_runner clean`
   - Then: `flutter pub run build_runner build --delete-conflicting-outputs`

## License

[Add your license information here]
