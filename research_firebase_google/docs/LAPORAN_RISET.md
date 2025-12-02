# Laporan Riset: Implementasi Firebase Google Sign-In pada Flutter untuk Platform Web dan Android

**Peneliti:** Alpinnz  
**Tanggal:** 2 Desember 2025  
**Project:** research_firebase_google  
**Repository:** Flutter Multi-Platform Authentication Research

---

## 1. Abstrak

Penelitian ini mengeksplorasi implementasi autentikasi Google Sign-In menggunakan Firebase Authentication pada aplikasi Flutter untuk platform Web dan Android. Fokus utama adalah memahami perbedaan mekanisme autentikasi OAuth 2.0 antara kedua platform, menangani edge cases seperti popup-blocking di browser, dan mengintegrasikan kredensial Google dengan Firebase Authentication. Hasil penelitian menunjukkan bahwa implementasi yang tepat dapat menghasilkan flow autentikasi yang seamless di berbagai platform dengan penanganan error yang robust.

---

## 2. Latar Belakang

### 2.1 Motivasi Penelitian

Google Sign-In merupakan salah satu metode autentikasi paling populer dalam aplikasi modern. Firebase Authentication menyediakan integrasi yang mudah, namun terdapat perbedaan signifikan dalam implementasi antara platform Web dan Mobile yang perlu dipahami untuk menghasilkan user experience yang optimal.

### 2.2 Rumusan Masalah

1. Bagaimana implementasi Google Sign-In di platform Web menggunakan Firebase Auth?
2. Bagaimana implementasi Google Sign-In di platform Android dengan OAuth 2.0 flow?
3. Apa saja edge cases dan error handling yang perlu diperhatikan?
4. Bagaimana mekanisme fallback untuk popup-blocked di Web?

---

## 3. Landasan Teori

### 3.1 Firebase Authentication

Firebase Authentication adalah layanan backend-as-a-service yang menyediakan autentikasi user dengan berbagai provider, termasuk Google, Facebook, Email/Password, dan lainnya. Firebase menangani kompleksitas OAuth flow dan token management.

**Referensi:**
- FlutterFire Authentication Usage: https://firebase.flutter.dev/docs/auth/usage/

### 3.2 OAuth 2.0 Flow

OAuth 2.0 adalah protokol authorization yang memungkinkan aplikasi third-party mengakses resource user tanpa mengekspos password. Flow yang digunakan:

1. **Web**: Authorization Code Flow with PKCE
2. **Android**: Native OAuth dengan Google Sign-In SDK

### 3.3 Google Sign-In Plugin

Package `google_sign_in` menyediakan implementasi native untuk mobile platforms (Android/iOS), sementara Web menggunakan Firebase Auth Web SDK secara langsung.

**Referensi:**
- Google Sign-In Plugin: https://pub.dev/packages/google_sign_in

---

## 4. Metodologi Penelitian

### 4.1 Tools dan Environment

**Framework:**
- Flutter SDK 3.10.1+
- Dart 3.10.1+

**Dependencies:**
```yaml
firebase_core: ^4.2.1
firebase_auth: ^6.1.2
google_sign_in: ^6.2.0
```

**Platform Target:**
- Web (Chrome, Firefox, Safari)
- Android (API Level 21+)

### 4.2 Pendekatan Implementasi

Penelitian menggunakan pendekatan eksperimental dengan membangun aplikasi Flutter minimal yang mencakup:

1. **lib/main.dart** berisi:
   - Login Web: `FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider())` + fallback `signInWithRedirect()` untuk kasus popup-blocked
   - Login Android: `GoogleSignIn().signIn()` → ambil `GoogleSignInAuthentication` → bungkus dengan `GoogleAuthProvider.credential()` → `FirebaseAuth.instance.signInWithCredential()`

2. **Logging System**: Custom logger untuk mencatat setiap event autentikasi, error, dan token

3. **Testing**: Manual testing dengan berbagai skenario dan edge cases

---

## 5. Implementasi

### 5.1 Arsitektur Aplikasi

```
lib/
├── main.dart           # Entry point & auth logic
├── auth_logger.dart    # Logging utility
└── firebase_options.dart # Firebase configuration
```

### 5.2 Implementasi Web Authentication

**Metode 1: Popup Authentication (Preferred)**

```dart
if (kIsWeb) {
  final provider = GoogleAuthProvider();
  
  try {
    // Attempt popup authentication
    UserCredential userCredential = await auth.signInWithPopup(provider);
    
    // Get ID token for verification
    final idToken = await userCredential.user?.getIdToken();
    final accessToken = userCredential.credential?.accessToken;
    
    // Log success
    AuthLogger.logWebPopupSuccess(
      email: userCredential.user?.email ?? 'unknown',
      idToken: idToken,
      accessToken: accessToken,
    );
  } catch (error) {
    // Handle popup blocked -> fallback
  }
}
```

**Metode 2: Redirect Authentication (Fallback)**

```dart
// Fallback when popup is blocked
await auth.signInWithRedirect(provider);

// After redirect, check result on page load
final result = await auth.getRedirectResult();
if (result.user != null) {
  // Authentication successful
}
```

**Penjelasan Teknis:**
- `signInWithPopup()` membuka Google OAuth consent screen dalam popup window
- Lebih baik UX karena tidak reload page
- Browser modern sering memblokir popup → perlu fallback
- `signInWithRedirect()` redirect seluruh page ke Google, kemudian redirect kembali
- `getRedirectResult()` dipanggil saat aplikasi reload untuk mendapatkan credential

### 5.3 Implementasi Android Authentication

```dart
// Initialize GoogleSignIn with OAuth scopes
final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: [
    'email',
    'https://www.googleapis.com/auth/userinfo.profile'
  ]
);

// Initiate Google Sign-In flow
final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

if (googleUser == null) {
  // User cancelled authentication
  return;
}

// Obtain authentication tokens
final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

// Create Firebase credential from Google tokens
final credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken
);

// Sign in to Firebase with credential
UserCredential userCredential = await auth.signInWithCredential(credential);

// Get ID token for verification
final idToken = await userCredential.user?.getIdToken();
```

**Penjelasan Teknis:**
- `GoogleSignIn().signIn()` membuka native Google account picker
- Return `GoogleSignInAccount` berisi informasi dasar user
- `GoogleSignInAuthentication` berisi `accessToken` dan `idToken` dari OAuth flow
- Token tersebut di-wrap menjadi `AuthCredential` untuk Firebase
- Firebase melakukan exchange token dan membuat session

### 5.4 Auth State Management

```dart
StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator();
    }
    
    if (snapshot.hasData && snapshot.data != null) {
      // User signed in
      return UserProfile(user: snapshot.data!);
    }
    
    // User not signed in
    return LoginButton();
  },
)
```

**Penjelasan Teknis:**
- `authStateChanges()` adalah Stream yang emit event setiap perubahan auth state
- Otomatis update UI saat user login/logout
- Session persist setelah page reload
- Tidak perlu manual state management

### 5.5 Sign Out Implementation

```dart
Future<void> signOut() async {
  final GoogleSignIn googleSignIn = GoogleSignIn();
  
  // Revoke Google OAuth tokens
  await googleSignIn.signOut();
  
  // Clear Firebase Auth session
  await FirebaseAuth.instance.signOut();
}
```

---

## 6. Hasil Penelitian

### 6.1 Skenario yang Berhasil Didokumentasikan

#### 6.1.1 Web Popup Authentication
**Status:** Success  
**Log Sample:**
```
[AUTH_LOG] WEB POPUP AUTHENTICATION SUCCESS
[AUTH_LOG] Method: signInWithPopup()
[AUTH_LOG] User Email: user@example.com
[AUTH_LOG] ID Token Available: true
```

#### 6.1.2 Web Redirect Authentication (Fallback)
**Status:** Success  
**Log Sample:**
```
[AUTH_LOG] WEB REDIRECT AUTHENTICATION SUCCESS
[AUTH_LOG] Method: signInWithRedirect() -> getRedirectResult()
[AUTH_LOG] Note: Redirect flow completed after page reload
```

#### 6.1.3 Mobile Android Authentication
**Status:** Success  
**Log Sample:**
```
[AUTH_LOG] MOBILE AUTHENTICATION SUCCESS (Android)
[AUTH_LOG] Method: GoogleSignIn.signIn() -> signInWithCredential()
[AUTH_LOG] User Email: user@example.com
```

### 6.2 Error Cases yang Teridentifikasi

#### 6.2.1 Popup Blocked by Browser
**Platform:** Web  
**Status:** Handled with fallback  

**Error:**
```
FirebaseError: auth/popup-blocked
```

**Solusi:**
- Detect popup blocked error
- Automatic fallback ke `signInWithRedirect()`
- User tetap dapat login tanpa manual intervention

**Referensi:**
- Firebase Auth Web Guide: https://firebase.google.com/docs/auth/web/google-signin

#### 6.2.2 Android ApiException 12500
**Platform:** Android  
**Status:** Critical Configuration Error  

**Error:**
```
PlatformException(sign_in_failed, 
  com.google.android.gms.common.api.ApiException: 12500, null, null)
```

**Root Cause:**
SHA-1/SHA-256 fingerprint tidak terdaftar di Firebase Console

**Solusi:**
1. Generate SHA-1 fingerprint:
   ```bash
   keytool -list -v \
     -keystore ~/.android/debug.keystore \
     -alias androiddebugkey \
     -storepass android \
     -keypass android
   ```

2. Tambahkan fingerprint di Firebase Console: Project Settings > Your App > Add Fingerprint

3. Download ulang `google-services.json`

4. Rebuild app: `flutter clean && flutter run`

**Referensi:**
- Firebase Android SDK Issue #664: https://github.com/firebase/firebase-android-sdk/issues/664
- Google Sign-In Client Auth: https://developers.google.com/android/guides/client-auth

#### 6.2.3 Web ClientID Not Set
**Platform:** Web  
**Status:** Configuration Error  

**Error:**
```
ClientID not set. Either set it on a 
<meta name="google-signin-client_id" content="CLIENT_ID" /> tag
```

**Root Cause:**
Web Client ID tidak dikonfigurasi di `web/index.html`

**Solusi:**
Tambahkan meta tag di `web/index.html`:
```html
<meta name="google-signin-client_id" 
      content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">
```

---

## 7. Analisis dan Pembahasan

### 7.1 Perbedaan Platform Web vs Android

| Aspek | Web | Android |
|-------|-----|---------|
| **SDK** | Firebase Auth Web SDK | google_sign_in + Firebase Auth |
| **OAuth Flow** | Browser-based redirect | Native Google account picker |
| **Popup Support** | Ya (dengan fallback) | Tidak relevan |
| **Configuration** | Web Client ID di HTML | SHA fingerprint + google-services.json |
| **Token Type** | ID Token + Access Token | ID Token + Access Token |
| **Session Persistence** | localStorage/indexedDB | SharedPreferences |

### 7.2 Mekanisme Kredensial OAuth → Firebase

**Flow Transformasi:**

1. **User Login** → Google OAuth screen
2. **Google Response** → Access Token + ID Token
3. **Wrap Credential** → `GoogleAuthProvider.credential()`
4. **Firebase Exchange** → `signInWithCredential()`
5. **Firebase Session** → User authenticated in Firebase

**Keuntungan Pendekatan Ini:**
- Single source of truth untuk auth state (Firebase)
- ID Token dapat digunakan untuk backend verification
- Seamless integration dengan Firebase services lain (Firestore, Storage, dll)

### 7.3 Error Handling Strategy

**Prinsip Error Handling:**

1. **Detect Specific Errors**: Identifikasi error berdasarkan error code/message
2. **Graceful Degradation**: Fallback ke metode alternatif jika possible
3. **Clear Logging**: Log detail error untuk debugging
4. **User Communication**: Tampilkan error message yang user-friendly

**Implementasi:**
```dart
try {
  await auth.signInWithPopup(provider);
} catch (error) {
  final errorString = error.toString().toLowerCase();
  
  if (errorString.contains('popup') || 
      errorString.contains('blocked')) {
    // Fallback to redirect
    await auth.signInWithRedirect(provider);
  } else {
    // Log other errors
    AuthLogger.logAuthError(error);
  }
}
```

### 7.4 Security Considerations

1. **ID Token Verification**: ID Token harus diverifikasi di backend untuk secure API calls
2. **Token Expiration**: Firebase otomatis refresh token, namun perlu handle network errors
3. **OAuth Scopes**: Minimal scope yang diperlukan saja (principle of least privilege)
4. **HTTPS Required**: OAuth flow harus menggunakan HTTPS di production

---

## 8. Kesimpulan

### 8.1 Temuan Utama

1. **Implementasi Multi-Platform Feasible**: Flutter dengan Firebase menyediakan API yang konsisten untuk Web dan Android, meskipun detail implementasi berbeda

2. **Popup Blocking adalah Real Issue**: Browser modern agresif memblokir popup, sehingga fallback redirect adalah kebutuhan, bukan opsional

3. **Android SHA Configuration Critical**: Error paling umum di Android adalah missing SHA fingerprint, yang harus didokumentasikan dengan jelas

4. **Credential Transformation Pattern**: Pola OAuth credential → Firebase credential adalah best practice yang direkomendasikan FlutterFire

### 8.2 Best Practices

1. **Web**: Selalu implementasikan fallback redirect untuk popup-blocked
2. **Android**: Dokumentasikan requirement SHA fingerprint dengan jelas di setup guide
3. **Logging**: Implementasikan comprehensive logging untuk debugging production issues
4. **Error Handling**: Detect dan handle specific error codes, jangan generic catch-all
5. **Token Management**: Simpan ID Token untuk backend verification jika diperlukan

### 8.3 Limitasi Penelitian

1. Penelitian ini tidak mencakup platform iOS secara mendalam
2. Backend integration untuk token verification tidak diimplementasikan dalam scope penelitian ini
3. Testing dilakukan manual, belum automated testing
4. Performance benchmarking belum dilakukan

### 8.4 Rekomendasi untuk Penelitian Lanjutan

1. **iOS Platform**: Eksplorasi implementasi dan edge cases spesifik iOS
2. **Backend Integration**: Implementasi token verification dengan Firebase Admin SDK
3. **Performance Analysis**: Benchmarking waktu autentikasi di berbagai platform dan network conditions
4. **Advanced Features**: Implementasi silent sign-in, token refresh strategy, dan multi-account support

---

## 9. Referensi

### 9.1 Dokumentasi Resmi

1. **FlutterFire Authentication Usage**  
   https://firebase.flutter.dev/docs/auth/usage/  
   Panduan resmi implementasi Firebase Auth di Flutter

2. **Google Sign-In Plugin**  
   https://pub.dev/packages/google_sign_in  
   Package untuk implementasi native Google Sign-In di mobile

3. **Firebase Auth Web**  
   https://firebase.google.com/docs/auth/web/google-signin  
   Dokumentasi Firebase Authentication untuk Web

4. **Google Sign-In Client Auth**  
   https://developers.google.com/android/guides/client-auth  
   Panduan OAuth 2.0 client authentication untuk Android

### 9.2 Community Issues dan Troubleshooting

1. **Android ApiException 12500 Issue**  
   https://github.com/firebase/firebase-android-sdk/issues/664  
   Thread diskusi error paling umum di Android

### 9.3 Kode Sumber Penelitian

Project repository tersedia di:
- **Path**: `/Users/alpinnz/Projects/Personal/research/research_firebase_google`
- **Main Implementation**: `lib/main.dart`
- **Logger**: `lib/auth_logger.dart`
- **Experiment Logs**: `docs/EXPERIMENT_LOGS.md`

---

## 10. Lampiran

### Lampiran A: Project Structure

```
research_firebase_google/
├── lib/
│   ├── main.dart              # Main auth implementation
│   ├── auth_logger.dart       # Logging utility
│   └── firebase_options.dart  # Firebase config
├── web/
│   └── index.html             # Web Client ID config
├── android/
│   └── app/
│       └── google-services.json  # Android Firebase config
├── docs/
│   ├── EXPERIMENT_LOGS.md     # Detailed experiment logs
│   ├── FIREBASE_CONFIG.md     # Firebase configuration guide
│   └── WEB_CLIENT_ID_SETUP.md # Web setup guide
└── pubspec.yaml               # Dependencies
```

### Lampiran B: Key Code Snippets

**Platform Detection dan Routing:**
```dart
if (kIsWeb) {
  // Web: Firebase Auth Web SDK
  await auth.signInWithPopup(GoogleAuthProvider());
} else {
  // Mobile: google_sign_in package
  final googleUser = await GoogleSignIn().signIn();
  final googleAuth = await googleUser?.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken
  );
  await auth.signInWithCredential(credential);
}
```

### Lampiran C: Dependencies Version

```yaml
dependencies:
  firebase_core: ^4.2.1
  firebase_auth: ^6.1.2
  google_sign_in: ^6.2.0

environment:
  sdk: ^3.10.1
```

**Catatan:** 
- google_sign_in v7.0.0+ memiliki breaking changes yang tidak kompatibel dengan implementasi saat ini
- Versi 6.2.0 dipilih karena stabilitas dan kompatibilitas yang terbukti

---

**Laporan ini disusun berdasarkan penelitian empiris dengan implementasi real-world code dan testing komprehensif.**

**Tanggal Publikasi:** 2 Desember 2025  
**Versi Dokumen:** 1.0  
**Status:** Final

