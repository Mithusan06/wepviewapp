# WebView Dashboard App

A Flutter application with authentication, biometric login, and WebView dashboard integration. Built following clean architecture principles with Riverpod state management.

## Features

### ✅ Implemented Features

1. **Splash Screen**
   - Initial loading screen
   - Automatic navigation based on login state

2. **Onboarding Carousel**
   - 3-slide carousel with page indicators
   - Skip/Next navigation
   - **Skip button to bypass onboarding and go directly to dashboard**
   - Based on reference app design

3. **Authentication (Optional)**
   - **Skip button available - authentication not required**
   - Social Login:
     - Google Sign In
     - Apple Sign In (iOS)
     - Facebook Login
   - Email/Password Login
   - Secure token storage
   - Session management

4. **Biometric Authentication**
   - Fingerprint support
   - Face ID support (iOS)
   - Optional setup flow
   - Secure credential storage

5. **WebView Dashboard**
   - Full-featured WebView integration
   - Dashboard URL: `https://nextjs-project-beta-three.vercel.app/`
   - Navigation controls (back, forward, refresh, home)
   - Loading indicators
   - Logout functionality

6. **Clean Architecture**
   - Feature-based folder structure
   - Core services layer
   - Dependency injection with GetIt
   - State management with Riverpod

7. **Theme System**
   - Brand colors based on reference app
   - Light/Dark theme support
   - Custom font (Raleway)

## Project Structure

```
lib/
├── core/
│   └── services/
│       ├── service_locator.dart      # DI setup
│       ├── storage_service.dart      # Local & secure storage
│       ├── auth_service.dart         # Authentication logic
│       └── biometric_service.dart    # Biometric authentication
│
├── features/
│   ├── onboarding/
│   │   └── presentation/
│   │       └── screens/
│   │           ├── splash_screen.dart
│   │           └── onboarding_screen.dart
│   │
│   ├── auth/
│   │   └── presentation/
│   │       └── screens/
│   │           ├── login_welcome_screen.dart
│   │           └── email_login_screen.dart
│   │
│   ├── biometric/
│   │   └── presentation/
│   │       └── biometric_setup_screen.dart
│   │
│   └── dashboard/
│       └── presentation/
│           └── dashboard_screen.dart
│
└── presentation/
    ├── theme/
    │   └── brand_theme.dart          # App theme & colors
    └── navigation/
        └── app_router.dart            # GoRouter configuration
```

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. iOS Setup

#### Google Sign In
1. Add GoogleService-Info.plist to `ios/Runner/`
2. Update `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>YOUR_REVERSED_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

#### Apple Sign In
1. Enable "Sign in with Apple" in Xcode capabilities
2. Add to `ios/Runner/Info.plist`:
```xml
<key>NSFaceIDUsageDescription</key>
<string>We need Face ID to enable biometric login</string>
```

#### Facebook Login
1. Add to `ios/Runner/Info.plist`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>fbYOUR_APP_ID</string>
        </array>
    </dict>
</array>
<key>FacebookAppID</key>
<string>YOUR_APP_ID</string>
<key>FacebookDisplayName</key>
<string>WebView Dashboard</string>
```

### 3. Android Setup

#### Google Sign In
1. Add google-services.json to `android/app/`
2. Update `android/app/build.gradle`:
```gradle
dependencies {
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
}
```

#### Facebook Login
1. Add to `android/app/src/main/res/values/strings.xml`:
```xml
<string name="facebook_app_id">YOUR_APP_ID</string>
<string name="facebook_client_token">YOUR_CLIENT_TOKEN</string>
```

2. Update `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.facebook.sdk.ApplicationId"
    android:value="@string/facebook_app_id"/>
```

#### Biometric
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.USE_FINGERPRINT"/>
```

### 4. Add Assets

Copy images from the reference app to:
- `assets/images/onboarding/` - Onboarding carousel images
- `assets/images/auth/` - Login screen images
- `assets/svg/` - SVG icons

Expected files:
```
assets/
├── images/
│   ├── onboarding/
│   │   ├── slide1.png
│   │   ├── slide2.png
│   │   └── slide3.png
│   └── auth/
│       ├── login_top.png
│       └── login_middle.png
└── svg/
    └── (optional icons)
```

## Running the App

```bash
# Run on iOS
flutter run -d ios

# Run on Android
flutter run -d android

# Build Release
flutter build apk --release
flutter build ios --release
```

## Authentication Flow

### Option 1: Skip Authentication (Quickest)
1. **Splash Screen** → Onboarding (with Skip button) → **Dashboard**
2. **Login Screen** → Click "Skip & Continue to Dashboard" → **Dashboard**

### Option 2: With Authentication
1. **Splash Screen** → Check login status
2. **First Time Users**:
   - Splash → Onboarding → Login → Biometric Setup → Dashboard
3. **Returning Users (Logged Out)**:
   - Splash → Login → Biometric Setup (if not configured) → Dashboard
4. **Returning Users (Logged In)**:
   - Splash → Dashboard
5. **With Biometrics Enabled**:
   - Splash → Biometric Auth → Dashboard

### Skip Buttons
- **Onboarding Screen**: "Skip" button in top-right corner → Goes directly to Dashboard
- **Login Screen**: "Skip & Continue to Dashboard" button → Bypasses authentication completely
- Authentication is **optional** - users can access the dashboard without signing in

## Key Dependencies

- **flutter_riverpod** (^2.6.1) - State management
- **get_it** (^8.0.2) - Dependency injection
- **go_router** (^14.6.2) - Navigation
- **webview_flutter** (^4.10.0) - WebView integration
- **google_sign_in** (^6.2.2) - Google authentication
- **sign_in_with_apple** (^6.1.3) - Apple authentication
- **flutter_facebook_auth** (^7.1.1) - Facebook authentication
- **local_auth** (^2.3.0) - Biometric authentication
- **flutter_secure_storage** (^9.2.2) - Secure credential storage
- **carousel_slider** (^5.0.0) - Onboarding carousel

## Configuration

### WebView Dashboard URL

To change the dashboard URL, update:
```dart
// lib/features/dashboard/presentation/dashboard_screen.dart
static const String dashboardUrl = 'YOUR_URL_HERE';
```

### Brand Colors

Customize colors in:
```dart
// lib/presentation/theme/brand_theme.dart
```

## Notes

- **Authentication is completely optional** - Users can skip login and go directly to the dashboard
- Skip buttons are available on both the Onboarding screen and Login screen
- Email/password login currently uses mock authentication. Implement your backend integration in `auth_service.dart`
- Replace placeholder images with actual assets from the reference app
- Configure social login credentials for each platform (only needed if users choose to login)
- Biometric authentication is optional - users can skip during setup
- Logout option is available in the dashboard menu (top-right) for authenticated users

## Next Steps

1. Copy assets from reference app
2. Configure social login credentials
3. Test authentication flows
4. Implement backend API for email/password auth
5. Add error handling and retry logic
6. Implement deep linking (optional)
7. Add analytics (optional)

## License

Private project - All rights reserved
