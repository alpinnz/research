# Lampiran: Kode Sumber MWE (Minimum Working Example)

**Judul:** Implementasi Firebase Google Sign-In untuk Platform Web dan Android  
**Tanggal:** 2 Desember 2025  
**Project:** research_firebase_google

---

## Deskripsi

Dokumen ini berisi kode sumber Minimum Working Example (MWE) untuk implementasi autentikasi Google Sign-In menggunakan Firebase Authentication pada aplikasi Flutter untuk platform Web dan Android.

**Implementasi ini mengikuti pola resmi FlutterFire untuk social authentication, termasuk mekanisme kredensial OAuth yang ditransformasikan menjadi Firebase credential.**

---

## Referensi Resmi

Implementasi ini mengacu pada dokumentasi resmi berikut:

1. **FlutterFire Authentication Usage**  
   https://firebase.flutter.dev/docs/auth/usage/  
   *Panduan resmi untuk implementasi Firebase Authentication di Flutter*

2. **GoogleSignIn Plugin**  
   https://pub.dev/packages/google_sign_in  
   *Package resmi untuk implementasi native Google Sign-In di mobile platforms*

---

## Dependencies

**File:** `pubspec.yaml`

```yaml
name: research_firebase_google
description: "Flutter project untuk research Firebase Google Sign-In"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.10.1

dependencies:
  flutter:
    sdk: flutter
  
  cupertino_icons: ^1.0.8
  firebase_core: ^4.2.1
  firebase_auth: ^6.1.2
  google_sign_in: ^6.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

**Keterangan:**
- `firebase_core`: Library inti Firebase untuk Flutter
- `firebase_auth`: Library autentikasi Firebase
- `google_sign_in`: Plugin untuk Google Sign-In native (Android/iOS)

---

## Kode Sumber Utama

**File:** `lib/main.dart`

### 1. Import Dependencies

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_logger.dart';
import 'firebase_options.dart';
```

**Penjelasan:**
- `firebase_auth`: Untuk autentikasi Firebase
- `firebase_core`: Inisialisasi Firebase
- `kIsWeb`: Detection platform Web vs Mobile
- `google_sign_in`: OAuth Google Sign-In untuk mobile

---

### 2. Entry Point dan Inisialisasi Firebase

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase dengan konfigurasi platform-specific
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Google Login MWE',
      home: Scaffold(
        appBar: AppBar(title: const Text("Google Login Test")),
        body: const Center(child: AuthWidget()),
      ),
    );
  }
}
```

**Penjelasan:**
- Firebase diinisialisasi sebelum `runApp()`
- `DefaultFirebaseOptions.currentPlatform` mendeteksi platform otomatis

---

### 3. Auth State Management dengan StreamBuilder

```dart
class AuthWidget extends StatelessWidget {
  const AuthWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Loading indicator saat menunggu koneksi auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        // Log perubahan auth state
        AuthLogger.logAuthStateChange(
          isSignedIn: snapshot.hasData && snapshot.data != null,
          userEmail: snapshot.data?.email,
        );

        // User authenticated: tampilkan profile
        if (snapshot.hasData && snapshot.data != null) {
          return UserProfile(user: snapshot.data!);
        }

        // User belum authenticated: tampilkan login button
        return const LoginButton();
      },
    );
  }
}
```

**Penjelasan:**
- `authStateChanges()` stream otomatis update UI saat login/logout
- Pattern reactive programming untuk state management
- Session persist setelah page reload

---

### 4. Sign Out Implementation

```dart
class UserProfile extends StatelessWidget {
  final User user;

  const UserProfile({super.key, required this.user});

  Future<void> signOut() async {
    try {
      AuthLogger.logSignOut(userEmail: user.email ?? 'unknown');

      final GoogleSignIn googleSignIn = GoogleSignIn();

      // Revoke Google OAuth tokens
      await googleSignIn.signOut();

      // Clear Firebase Auth session
      await FirebaseAuth.instance.signOut();

      debugPrint("User signed out successfully");
    } catch (e) {
      AuthLogger.logAuthError(
        method: 'signOut()',
        error: e,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (user.photoURL != null)
          CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(user.photoURL!),
          ),
        const SizedBox(height: 16),
        Text('Welcome!', 
          style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(user.displayName ?? 'User',
          style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(user.email ?? '',
          style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: signOut,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Logout'),
        ),
      ],
    );
  }
}
```

**Penjelasan:**
- Sign out dari Google OAuth dan Firebase sekaligus
- Menampilkan profile photo, name, dan email user

---

### 5. Login Button dengan Platform Detection

```dart
class LoginButton extends StatefulWidget {
  const LoginButton({super.key});

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool isLoading = false;

  // Inisialisasi GoogleSignIn dengan OAuth 2.0 scopes
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile'
    ]
  );

  @override
  void initState() {
    super.initState();
    // Check redirect result untuk Web platform
    if (kIsWeb) {
      _checkRedirectResult();
    }
  }

  // Check hasil redirect authentication setelah page reload
  Future<void> _checkRedirectResult() async {
    try {
      final auth = FirebaseAuth.instance;
      final result = await auth.getRedirectResult();

      if (result.user != null) {
        final idToken = await result.user?.getIdToken();
        final accessToken = result.credential?.accessToken;

        AuthLogger.logWebRedirectSuccess(
          email: result.user?.email ?? 'unknown',
          idToken: idToken,
          accessToken: accessToken,
        );
      }
    } catch (e) {
      debugPrint("Error checking redirect result: $e");
    }
  }
```

**Penjelasan:**
- OAuth scopes: email dan profile
- Web: Check redirect result setelah OAuth flow
- Mobile: Menggunakan GoogleSignIn instance

---

### 6. Implementasi Web Authentication (Popup + Redirect Fallback)

```dart
  Future<void> signInWithGoogle() async {
    try {
      setState(() => isLoading = true);

      final auth = FirebaseAuth.instance;

      // WEB PLATFORM: Firebase Auth Web SDK
      if (kIsWeb) {
        debugPrint("Platform: Web");

        final provider = GoogleAuthProvider();

        try {
          // Attempt popup authentication (UX terbaik)
          debugPrint("Attempting signInWithPopup...");
          UserCredential userCredential = 
            await auth.signInWithPopup(provider);

          // Get ID token untuk backend verification (opsional)
          final idToken = await userCredential.user?.getIdToken();
          final accessToken = userCredential.credential?.accessToken;

          AuthLogger.logWebPopupSuccess(
            email: userCredential.user?.email ?? 'unknown',
            idToken: idToken,
            accessToken: accessToken,
            additionalUserInfo: userCredential.additionalUserInfo?.profile,
          );

          return;
        } catch (error) {
          // Detect popup blocked error
          final errorString = error.toString().toLowerCase();
          if (errorString.contains('popup') ||
              errorString.contains('blocked') ||
              errorString.contains('window')) {
            AuthLogger.logPopupBlockedError(error);
          } else {
            AuthLogger.logAuthError(
              method: 'signInWithPopup()',
              error: error,
              additionalContext: 'Attempting fallback to redirect',
            );
          }

          // FALLBACK: Redirect authentication
          debugPrint("Falling back to signInWithRedirect...");
          await auth.signInWithRedirect(provider);
          return;
        }
      }
```

**Penjelasan Implementasi Web:**

1. **Popup Mode (Default):**
   - `signInWithPopup(GoogleAuthProvider())`
   - Membuka popup window untuk OAuth
   - UX terbaik: tidak reload halaman
   - Tidak memutus state aplikasi

2. **Redirect Mode (Fallback):**
   - Digunakan saat popup diblokir browser
   - `signInWithRedirect(GoogleAuthProvider())`
   - Redirect ke Google OAuth, kemudian kembali
   - `getRedirectResult()` dipanggil saat reload

3. **Token Extraction:**
   - ID Token: untuk backend verification
   - Access Token: untuk Google APIs

**Referensi:**
- Firebase Auth Web Guide: https://firebase.google.com/docs/auth/web/google-signin
- Google Identity Services: https://developers.google.com/identity/oauth2/web/guides

---

### 7. Implementasi Android Authentication (OAuth Credential Transformation)

```dart
      // MOBILE PLATFORM (Android/iOS): google_sign_in package
      else {
        debugPrint("Platform: Mobile (Android/iOS)");

        // Step 1: Initiate Google Sign-In flow
        final GoogleSignInAccount? googleUser = 
          await _googleSignIn.signIn();

        if (googleUser == null) {
          debugPrint("Authentication cancelled by user");
          return;
        }

        // Step 2: Obtain authentication tokens dari Google Sign-In
        final GoogleSignInAuthentication googleAuth = 
          await googleUser.authentication;

        // Step 3: Create Firebase credential dari Google tokens
        // INI ADALAH TRANSFORMASI OAUTH CREDENTIAL KE FIREBASE
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken
        );

        // Step 4: Sign in to Firebase dengan Google credential
        UserCredential userCredential = 
          await auth.signInWithCredential(credential);

        // Step 5: Get ID token untuk backend verification (opsional)
        final idToken = await userCredential.user?.getIdToken();

        AuthLogger.logMobileSuccess(
          email: userCredential.user?.email ?? 'unknown',
          idToken: idToken,
          accessToken: googleAuth.accessToken,
          platform: 'Android/iOS',
        );

        return;
      }
```

**Penjelasan Implementasi Android:**

**MEKANISME KREDENSIAL OAUTH → FIREBASE CREDENTIAL:**

1. **Step 1: Google Sign-In**
   ```dart
   GoogleSignIn().signIn()
   ```
   - Membuka native Google account picker
   - Return `GoogleSignInAccount`

2. **Step 2: Obtain OAuth Tokens**
   ```dart
   googleUser.authentication
   ```
   - Return `GoogleSignInAuthentication`
   - Berisi: `accessToken` dan `idToken`

3. **Step 3: Transform ke Firebase Credential**
   ```dart
   GoogleAuthProvider.credential(
     accessToken: googleAuth.accessToken,
     idToken: googleAuth.idToken
   )
   ```
   - **INI ADALAH POLA FLUTTERFIRE RESMI**
   - OAuth tokens di-wrap menjadi `AuthCredential`

4. **Step 4: Exchange ke Firebase Session**
   ```dart
   FirebaseAuth.instance.signInWithCredential(credential)
   ```
   - Firebase melakukan token exchange
   - Membuat Firebase user session
   - Return `UserCredential` dengan Firebase ID Token

**Flow Lengkap:**
```
User → GoogleSignIn (Native)
    → OAuth Tokens (accessToken + idToken)
    → GoogleAuthProvider.credential() [TRANSFORMATION]
    → signInWithCredential()
    → Firebase User Session
```

**Referensi:**
- FlutterFire Social Auth Pattern: https://firebase.flutter.dev/docs/auth/usage/
- google_sign_in Plugin: https://pub.dev/packages/google_sign_in

---

### 8. Error Handling

```dart
    } catch (e) {
      // Check for Android ApiException 12500
      final errorString = e.toString();
      if (errorString.contains('12500') || 
          errorString.contains('ApiException')) {
        AuthLogger.logAndroidApiException12500(e);
      } else if (errorString.contains('ios') || 
                 errorString.contains('Invalid client ID')) {
        AuthLogger.logIOSConfigurationError(e);
      } else {
        AuthLogger.logAuthError(
          method: 'signInWithGoogle()',
          error: e,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading 
      ? const CircularProgressIndicator() 
      : ElevatedButton(
          onPressed: signInWithGoogle, 
          child: const Text("Login with Google")
        );
  }
}
```

**Penjelasan Error Handling:**

1. **ApiException 12500 (Android):**
   - Root cause: SHA-1/SHA-256 fingerprint tidak terdaftar
   - Solution: Tambahkan fingerprint ke Firebase Console

2. **iOS Configuration Error:**
   - Root cause: Bundle ID atau Client ID salah
   - Solution: Periksa `GoogleService-Info.plist`

3. **Popup Blocked (Web):**
   - Otomatis fallback ke redirect
   - User tetap bisa login

---

## Konfigurasi Firebase

**File:** `lib/firebase_options.dart`

```dart
// File ini di-generate oleh FlutterFire CLI
// Command: flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT.appspot.com',
    iosBundleId: 'com.example.app',
  );
}
```

**Cara Generate:**
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Generate firebase_options.dart
flutterfire configure
```

---

## Konfigurasi Platform-Specific

### Web Configuration

**File:** `web/index.html`

```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  
  <!-- WAJIB: Web Client ID untuk Google Sign-In -->
  <meta name="google-signin-client_id" 
        content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">
  
  <title>Google Login MWE</title>
</head>
<body>
  <script src="main.dart.js" type="application/javascript"></script>
</body>
</html>
```

**Cara Mendapatkan Web Client ID:**
1. Buka Google Cloud Console
2. APIs & Services → Credentials
3. Copy Web Client ID
4. Paste ke meta tag di atas

---

### Android Configuration

**File:** `android/app/google-services.json`

```json
{
  "project_info": {
    "project_number": "YOUR_PROJECT_NUMBER",
    "project_id": "YOUR_PROJECT_ID"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "YOUR_APP_ID",
        "android_client_info": {
          "package_name": "com.example.app"
        }
      },
      "oauth_client": [
        {
          "client_id": "YOUR_ANDROID_CLIENT_ID.apps.googleusercontent.com",
          "client_type": 3
        }
      ]
    }
  ]
}
```

**SHA-1 Fingerprint (WAJIB untuk Android):**

```bash
# Debug keystore
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey \
  -storepass android \
  -keypass android

# Copy SHA-1 dan SHA-256
# Tambahkan ke Firebase Console:
# Project Settings → Your Android App → Add Fingerprint
```

---

## Logging System

**File:** `lib/auth_logger.dart`

```dart
import 'package:flutter/foundation.dart';

class AuthLogger {
  static void logAuthStateChange({
    required bool isSignedIn,
    String? userEmail,
  }) {
    debugPrint("========================================");
    debugPrint("AUTH STATE CHANGE");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("New State: ${isSignedIn ? 'SIGNED IN' : 'SIGNED OUT'}");
    if (userEmail != null) {
      debugPrint("User: $userEmail");
    }
    debugPrint("========================================");
  }

  static void logWebPopupSuccess({
    required String email,
    String? idToken,
    String? accessToken,
    Map<String, dynamic>? additionalUserInfo,
  }) {
    debugPrint("========================================");
    debugPrint("WEB POPUP AUTHENTICATION SUCCESS");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Method: signInWithPopup()");
    debugPrint("User Email: $email");
    if (idToken != null) {
      debugPrint("ID Token (first 50 chars): ${idToken.substring(0, 50)}...");
    }
    debugPrint("Access Token Available: ${accessToken != null}");
    debugPrint("========================================");
  }

  static void logWebRedirectSuccess({
    required String email,
    String? idToken,
    String? accessToken,
  }) {
    debugPrint("========================================");
    debugPrint("WEB REDIRECT AUTHENTICATION SUCCESS");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Method: signInWithRedirect() -> getRedirectResult()");
    debugPrint("User Email: $email");
    debugPrint("ID Token Retrieved: ${idToken != null}");
    debugPrint("========================================");
  }

  static void logMobileSuccess({
    required String email,
    String? idToken,
    String? accessToken,
    required String platform,
  }) {
    debugPrint("========================================");
    debugPrint("MOBILE AUTHENTICATION SUCCESS ($platform)");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Method: GoogleSignIn.signIn() -> signInWithCredential()");
    debugPrint("User Email: $email");
    debugPrint("ID Token Available: ${idToken != null}");
    debugPrint("Access Token Available: ${accessToken != null}");
    debugPrint("========================================");
  }

  static void logPopupBlockedError(Object error) {
    debugPrint("========================================");
    debugPrint("ERROR: POPUP BLOCKED BY BROWSER");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Error: $error");
    debugPrint("Fallback: Attempting signInWithRedirect()");
    debugPrint("========================================");
  }

  static void logAndroidApiException12500(Object error) {
    debugPrint("========================================");
    debugPrint("ERROR: ANDROID ApiException 12500");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Error: $error");
    debugPrint("");
    debugPrint("ROOT CAUSE:");
    debugPrint("  SHA-1/SHA-256 fingerprint not configured");
    debugPrint("");
    debugPrint("SOLUTION:");
    debugPrint("  1. Get SHA-1 fingerprint:");
    debugPrint("     keytool -list -v -keystore ~/.android/debug.keystore");
    debugPrint("  2. Add to Firebase Console");
    debugPrint("  3. Download new google-services.json");
    debugPrint("========================================");
  }

  static void logIOSConfigurationError(Object error) {
    debugPrint("========================================");
    debugPrint("ERROR: iOS CONFIGURATION");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Error: $error");
    debugPrint("Check GoogleService-Info.plist configuration");
    debugPrint("========================================");
  }

  static void logSignOut({required String userEmail}) {
    debugPrint("========================================");
    debugPrint("USER SIGN OUT");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("User: $userEmail");
    debugPrint("========================================");
  }

  static void logAuthError({
    required String method,
    required Object error,
    String? additionalContext,
  }) {
    debugPrint("========================================");
    debugPrint("AUTHENTICATION ERROR");
    debugPrint("========================================");
    debugPrint("Timestamp: ${DateTime.now().toIso8601String()}");
    debugPrint("Method: $method");
    debugPrint("Error: $error");
    if (additionalContext != null) {
      debugPrint("Context: $additionalContext");
    }
    debugPrint("========================================");
  }
}
```

---

## Cara Menjalankan Project

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Konfigurasi Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure

# Pilih project Firebase Anda
# Generate firebase_options.dart otomatis
```

### 3. Konfigurasi Web Client ID

Edit `web/index.html`:
```html
<meta name="google-signin-client_id" 
      content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">
```

### 4. Konfigurasi Android SHA Fingerprint

```bash
# Get SHA-1
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android

# Tambahkan ke Firebase Console:
# Project Settings → Android App → Add Fingerprint
```

### 5. Run Project

```bash
# Web
flutter run -d chrome

# Android
flutter run -d <android-device-id>

# iOS
flutter run -d <ios-device-id>
```

---

## Diagram Flow Autentikasi

### Flow Android (Native Google Play Services)

```
1. User tap "Sign in with Google"
   ↓
2. GoogleSignIn().signIn()
   → Native Google account picker muncul
   ↓
3. User pilih akun Google
   ↓
4. Return GoogleSignInAccount + OAuth Tokens
   - accessToken
   - idToken
   ↓
5. GoogleAuthProvider.credential()
   → Transform OAuth tokens ke Firebase credential
   ↓
6. FirebaseAuth.signInWithCredential()
   → Exchange credential ke Firebase
   ↓
7. Firebase return User + Firebase ID Token
   ↓
8. App Layer: User logged in
```

### Flow Web (Popup Mode)

```
1. User click "Sign in with Google"
   ↓
2. FirebaseAuth.signInWithPopup(GoogleAuthProvider())
   → Popup window muncul
   ↓
3. User login di popup Google OAuth
   ↓
4. Popup return OAuth credential ke Firebase
   ↓
5. Firebase process credential
   ↓
6. Return UserCredential + Firebase ID Token
   ↓
7. App Layer: User logged in
   (State tidak hilang, tidak ada reload)
```

### Flow Web (Redirect Mode - Fallback)

```
1. Popup blocked oleh browser
   ↓
2. FirebaseAuth.signInWithRedirect(GoogleAuthProvider())
   → Redirect ke Google OAuth page
   ↓
3. User login di halaman Google
   ↓
4. Google redirect kembali ke aplikasi
   ↓
5. Page reload, initState() dipanggil
   ↓
6. getRedirectResult() dipanggil
   → Ambil credential dari redirect
   ↓
7. Firebase process credential
   ↓
8. Return UserCredential + Firebase ID Token
   ↓
9. App Layer: User logged in
```

---

## Pola FlutterFire untuk Social Authentication

### Prinsip Utama

**1. OAuth Credential Transformation**

Semua provider OAuth (Google, Facebook, Apple, dll) mengikuti pola yang sama:

```dart
// 1. Get OAuth tokens dari provider
final providerAuth = await provider.authenticate();

// 2. Transform ke Firebase credential
final credential = ProviderAuthProvider.credential(
  accessToken: providerAuth.accessToken,
  idToken: providerAuth.idToken
);

// 3. Sign in ke Firebase
await FirebaseAuth.instance.signInWithCredential(credential);
```

**2. Unified Authentication State**

- Satu `User` object dari Firebase untuk semua provider
- `authStateChanges()` stream untuk reactive UI
- Session management otomatis oleh Firebase

**3. Platform-Specific Implementation**

- **Web**: Firebase Auth Web SDK (popup/redirect)
- **Mobile**: Native SDK + credential transformation

### Keuntungan Pola Ini

1. **Konsistensi API**
   - Semua platform menggunakan Firebase as single source of truth
   - Consistent user model

2. **Simplified Backend**
   - Backend hanya perlu verify Firebase ID Token
   - Tidak perlu handle OAuth dari berbagai provider

3. **Session Management**
   - Auto refresh token
   - Persistent session
   - Cross-device sync

4. **Security**
   - Token verification via Firebase Admin SDK
   - Secure token storage
   - Automatic security rules

---

## Kesimpulan

Implementasi MWE ini mendemonstrasikan:

1. **Pola Resmi FlutterFire**
   - OAuth credential transformation
   - Platform-specific implementation
   - Unified authentication state

2. **Best Practices**
   - Popup + redirect fallback (Web)
   - Native OAuth flow (Mobile)
   - Comprehensive error handling
   - Proper logging

3. **Production Ready**
   - Konfigurasi lengkap untuk Web & Android
   - Error handling untuk common issues
   - Session persistence
   - Clean architecture

---

## Referensi Lengkap

### Dokumentasi Resmi

1. **FlutterFire Authentication**
   - Usage Guide: https://firebase.flutter.dev/docs/auth/usage/
   - Overview: https://firebase.flutter.dev/docs/auth/overview/
   - Flutter Codelab: https://firebase.google.com/codelabs/firebase-auth-in-flutter-apps

2. **Google Sign-In**
   - Flutter Plugin: https://pub.dev/packages/google_sign_in
   - Android Guide: https://developers.google.com/identity/sign-in/android
   - Web Guide: https://developers.google.com/identity/oauth2/web/guides

3. **Firebase**
   - Firebase Flutter Setup: https://firebase.google.com/docs/flutter/setup
   - Firebase Auth Web: https://firebase.google.com/docs/auth/web/google-signin
   - FirebaseUI Web: https://firebase.google.com/docs/auth/web/firebaseui

### Community Resources

4. **Troubleshooting**
   - Android ApiException 12500: https://github.com/firebase/firebase-android-sdk/issues/664
   - Google Sign-In Issues: https://github.com/flutter/flutter/issues

---

**Dokumen ini berisi kode sumber lengkap yang mengikuti pola resmi FlutterFire untuk social authentication dengan mekanisme kredensial OAuth yang ditransformasikan menjadi Firebase credential.**

**Tanggal:** 2 Desember 2025  
**Versi:** 1.0  
**Status:** Complete

