# Lampiran: Diagram Flow Autentikasi

**Judul:** Diagram Flow Autentikasi Google Sign-In untuk Platform Web dan Android  
**Tanggal:** 2 Desember 2025  
**Project:** research_firebase_google

---

## Deskripsi

Dokumen ini berisi diagram flow lengkap untuk autentikasi Google Sign-In menggunakan Firebase Authentication pada platform Web dan Android. Diagram menjelaskan alur end-to-end dari user interaction hingga authenticated session, termasuk OAuth credential transformation dan optional backend verification.

---

## Daftar Diagram

Dokumen ini mencakup 4 diagram flow autentikasi:

1. **Flow Android (Native Google Play Services)** - Sequence diagram lengkap
2. **Flow Web Popup Mode** - Sequence diagram lengkap
3. **Flow Web Redirect Mode** - Sequence diagram lengkap
4. **Flow Comparison Overview** - High-level comparison

---

## 1. Flow Android (Native Google Play Services)

### Sequence Diagram

<img src="diagrams/diagram_android.png" alt="Android Flow - Sequence Diagram" width="100%"/>

### Penjelasan Step-by-Step

**Step 1: User Interaction**
- User tap tombol "Sign in with Google" di aplikasi Android

**Step 2: Initiate Google Sign-In**
```dart
final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
```
- Aplikasi memanggil Google Play Services
- Native SDK menghandle OAuth flow

**Step 3: Native Account Picker**
- Google Play Services menampilkan native account picker dialog
- Menampilkan daftar akun Google yang tersimpan di device
- User experience native Android (bukan WebView)

**Step 4: User Selection**
- User memilih akun Google
- User approve permissions yang diminta aplikasi
- Google OAuth consent screen (jika diperlukan)

**Step 5: Return OAuth Tokens**
```dart
final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
String? accessToken = googleAuth.accessToken;
String? idToken = googleAuth.idToken;
```
- Google Play Services return `GoogleSignInAccount`
- Berisi Access Token dan ID Token (OAuth 2.0 tokens)

**Step 6: Transform to Firebase Credential**
```dart
final credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken
);
```
- **INI ADALAH OAUTH CREDENTIAL TRANSFORMATION**
- OAuth tokens di-wrap menjadi Firebase `AuthCredential`
- Pattern resmi FlutterFire

**Step 7: Sign In to Firebase**
```dart
UserCredential userCredential = 
  await FirebaseAuth.instance.signInWithCredential(credential);
```
- Firebase melakukan token exchange dengan Google
- Validates tokens dan creates Firebase user session

**Step 8: Return Firebase User**
```dart
User? user = userCredential.user;
String? firebaseIdToken = await user?.getIdToken();
```
- Firebase return `UserCredential` object
- Berisi Firebase ID Token (JWT)
- User info: uid, email, displayName, photoURL

**Step 9: Update UI**
- App layer processes user data
- Navigate ke home screen atau dashboard
- StreamBuilder otomatis update UI via `authStateChanges()`

**Step 10-12: Optional Backend Verification**
- App send Firebase ID Token ke backend API
- Backend verify token using Firebase Admin SDK
- Return custom user data atau validated session

### Karakteristik Flow Android

**Keuntungan:**
- Native UX dengan Google account picker
- Cepat dan smooth
- Secure (trusted Play Services environment)
- No browser dependencies

**Requirements:**
- Google Play Services installed di device
- SHA-1/SHA-256 fingerprint configured
- `google-services.json` configured
- Package `google_sign_in` installed

**Error Handling:**
- ApiException 12500: SHA fingerprint missing
- User cancelled: `googleUser == null`
- Network error: Retry mechanism

---

## 2. Flow Web Popup Mode

### Sequence Diagram

<img src="diagrams/diagram_web_popup.png" alt="Web Popup Flow - Sequence Diagram" width="100%"/>

### Penjelasan Step-by-Step

**Step 1: User Interaction**
- User klik tombol "Sign in with Google" di web app

**Step 2: Initiate Popup Authentication**
```dart
final provider = GoogleAuthProvider();
UserCredential userCredential = 
  await FirebaseAuth.instance.signInWithPopup(provider);
```
- Firebase Auth Web SDK dipanggil
- Method `signInWithPopup()` menggunakan GIS (Google Identity Services)

**Step 3: Open Popup Window**
- Firebase Auth membuka popup window menggunakan JavaScript `window.open()`
- Popup size: typically 500x600px
- URL: Google OAuth consent screen

**Step 4: Popup Window Appears**
- User melihat popup window terpisah
- Menampilkan Google OAuth consent screen
- User dapat melihat aplikasi utama di belakang popup

**Step 5: User Authentication**
- User login dengan akun Google (jika belum login)
- User review dan approve permissions
- Google validates user credentials

**Step 6: Popup Closes**
- Setelah successful authentication, popup otomatis menutup
- OAuth credential di-pass kembali ke parent window
- Menggunakan postMessage API

**Step 7: Firebase Processing**
- Firebase Auth Web SDK menerima credential dari popup
- Validates OAuth tokens dengan Google
- Creates Firebase user session

**Step 8: Return User Credential**
```dart
User? user = userCredential.user;
String? idToken = await user?.getIdToken();
String? accessToken = userCredential.credential?.accessToken;
```
- Return `UserCredential` object
- Firebase ID Token (JWT)
- Optional: Access Token untuk Google APIs

**Step 9: Update UI**
- App state update tanpa page reload
- **State aplikasi preserved**
- Navigate atau show user info

### Karakteristik Flow Web Popup

**Keuntungan:**
- **UX terbaik:** Tidak ada page reload
- **State preserved:** Form data, scroll position, dll tetap ada
- **Fast:** 2-3 detik average
- **Ideal untuk SPA:** Single Page Applications

**Limitasi:**
- **Popup blocking:** Browser atau extension dapat blokir
- **Safari iOS:** Tidak support popup mode
- **Third-party cookies:** Diperlukan untuk session

**Error Handling:**
```dart
try {
  await FirebaseAuth.instance.signInWithPopup(provider);
} catch (error) {
  if (error.toString().contains('popup')) {
    // Fallback to redirect mode
    await FirebaseAuth.instance.signInWithRedirect(provider);
  }
}
```

---

## 3. Flow Web Redirect Mode

### Sequence Diagram

<img src="diagrams/diagram_redirect.png" alt="Web Redirect Flow - Sequence Diagram" width="100%"/>

### Penjelasan Step-by-Step

**Step 1: User Interaction**
- User klik tombol "Sign in with Google"

**Step 2: Initiate Redirect**
```dart
final provider = GoogleAuthProvider();
await FirebaseAuth.instance.signInWithRedirect(provider);
```
- Firebase Auth initiates redirect flow

**Step 3: Browser Redirect**
- Full page redirect menggunakan `window.location`
- Browser navigates ke Google OAuth endpoint
- Current page unloads

**Step 4: Page Unload**
- **Application state hilang**
- Form data, scroll position, temporary data lost (kecuali disimpan)
- User leaves application

**Step 5: Google OAuth Page**
- User sekarang di halaman Google (bukan aplikasi)
- Google OAuth consent screen
- Full page Google branding

**Step 6: User Authentication**
- User login dengan akun Google
- User approve permissions
- Google validates credentials

**Step 7: Redirect Back**
- Google redirect browser kembali ke aplikasi
- URL berisi authorization code
- Example: `https://yourapp.com/?code=AUTH_CODE`

**Step 8: Page Reload**
- Application reload dari awal
- `initState()` dipanggil
- Need to check for redirect result

**Step 9: Check Redirect Result**
```dart
void initState() {
  super.initState();
  _checkRedirectResult();
}

Future<void> _checkRedirectResult() async {
  final result = await FirebaseAuth.instance.getRedirectResult();
  
  if (result.user != null) {
    // User authenticated
  }
}
```
- Call `getRedirectResult()` untuk mengambil credential
- Firebase exchanges auth code for tokens

**Step 10: Return User Credential**
- Firebase return `UserCredential`
- Contains user info dan tokens
- Session established

**Step 11: Restore State**
- App need to restore state dari storage
- Navigate ke appropriate screen
- Update UI

### Karakteristik Flow Web Redirect

**Keuntungan:**
- **Universal compatibility:** Works di semua browser
- **No popup blocking:** Reliable
- **Safari iOS compatible:** Only option untuk Safari iOS
- **Enterprise friendly:** Strict security policies

**Kekurangan:**
- **Page reload:** User experience interrupted
- **State loss:** Need manual state management
- **Slower:** 4-6 detik average
- **Complex state management:** localStorage/sessionStorage required

**State Management:**
```dart
// Before redirect
localStorage.setItem('appState', jsonEncode(currentState));
localStorage.setItem('returnUrl', currentUrl);

// After redirect
final savedState = localStorage.getItem('appState');
final returnUrl = localStorage.getItem('returnUrl');
```

---

## 4. Flow Comparison Overview

### High-Level Comparison Diagram

<img src="diagrams/diagram_overview.png" alt="Flow Comparison Overview" width="100%"/>

### Timing Comparison

**Authentication Timing:**

| Method | Steps | Total Time | Status |
|--------|-------|------------|--------|
| **Web Popup** | User Click (0s) → Popup Open (0.5s) → User Login (1.5s) → Credential Return (2s) → Authenticated | **2-3s** | ⚡ FASTEST WEB |
| **Web Redirect** | User Click (0s) → Redirect (1s) → User Login (3s) → Redirect Back (4s) → Page Reload (5s) → Authenticated | **4-6s** | 🐢 SLOWEST |
| **Android Native** | User Tap (0s) → Account Picker (0.2s) → User Select (1s) → Token Exchange (1.5s) → Authenticated | **1-2s** | 🚀 FASTEST OVERALL |

**Summary:**
- **Web Popup Mode:** 2-3s (FASTEST WEB)
- **Web Redirect Mode:** 4-6s (SLOWEST)
- **Android Native:** 1-2s (FASTEST OVERALL)

---

## 5. OAuth Credential Transformation (Android)

### Detail Flow Transformation

<img src="diagrams/diagram_transformation.png" alt="OAuth Credential Transformation - 5 Steps" width="100%"/>

### Code Implementation

```dart
// Step 1: Google Sign-In
final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

if (googleUser == null) {
  // User cancelled
  return;
}

// Step 2: Get OAuth Tokens
final GoogleSignInAuthentication googleAuth = 
  await googleUser.authentication;

print('Access Token: ${googleAuth.accessToken}');
print('ID Token: ${googleAuth.idToken}');

// Step 3: TRANSFORM to Firebase Credential
final AuthCredential credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken
);

print('Credential provider: ${credential.providerId}'); // "google.com"

// Step 4: Exchange to Firebase
UserCredential userCredential = 
  await FirebaseAuth.instance.signInWithCredential(credential);

// Step 5: Get Firebase User
User? user = userCredential.user;

print('Firebase UID: ${user?.uid}');
print('Email: ${user?.email}');
print('Display Name: ${user?.displayName}');

// Get Firebase ID Token (for backend)
String? firebaseIdToken = await user?.getIdToken();
print('Firebase ID Token: $firebaseIdToken');
```

---

## 6. Backend Verification Flow (Optional)

### Diagram Backend Integration

<img src="diagrams/diagram_backend.png" alt="Backend Token Verification Flow" width="100%"/>

### Backend Verification Code Example

**Node.js (Express):**
```javascript
const admin = require('firebase-admin');
admin.initializeApp();

app.get('/api/user/profile', async (req, res) => {
  // Extract ID Token from Authorization header
  const idToken = req.headers.authorization?.split('Bearer ')[1];
  
  if (!idToken) {
    return res.status(401).json({ error: 'No token provided' });
  }
  
  try {
    // Verify ID Token
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    
    // Token valid - extract user info
    const uid = decodedToken.uid;
    const email = decodedToken.email;
    
    // Proceed with business logic
    const userProfile = await getUserProfile(uid);
    
    res.json({ profile: userProfile });
  } catch (error) {
    // Token invalid
    console.error('Token verification failed:', error);
    res.status(401).json({ error: 'Invalid token' });
  }
});
```

**Flutter Client:**
```dart
Future<Map<String, dynamic>> getUserProfile() async {
  // Get current user
  User? user = FirebaseAuth.instance.currentUser;
  
  if (user == null) {
    throw Exception('User not authenticated');
  }
  
  // Get Firebase ID Token
  String? idToken = await user.getIdToken();
  
  // Make API request with token
  final response = await http.get(
    Uri.parse('https://api.example.com/user/profile'),
    headers: {
      'Authorization': 'Bearer $idToken',
      'Content-Type': 'application/json',
    },
  );
  
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else if (response.statusCode == 401) {
    // Token invalid or expired - refresh and retry
    await user.getIdToken(true); // Force refresh
    // Retry request
  } else {
    throw Exception('Failed to load profile');
  }
}
```

---

## 7. Error Handling Flows

### Web Popup Blocked Flow

<img src="diagrams/diagram_error_web.png" alt="Web Popup Blocked Error Flow" width="80%"/>

### Android SHA Configuration Error Flow

<img src="diagrams/diagram_error_android.png" alt="Android SHA Configuration Error Flow" width="80%"/>

---

## 8. Kesimpulan

### Summary Flow Autentikasi

**Android Native:**
- **Flow:** User → Play Services → OAuth Tokens → Transform → Firebase → Authenticated
- **Karakteristik:** Fastest, most secure, native UX
- **Key Point:** OAuth credential transformation pattern

**Web Popup:**
- **Flow:** User → Popup Window → OAuth → Firebase → Authenticated
- **Karakteristik:** Best web UX, no page reload, may be blocked
- **Key Point:** Requires fallback strategy

**Web Redirect:**
- **Flow:** User → Redirect → Google → Redirect Back → Reload → Authenticated
- **Karakteristik:** Universal compatibility, slower, state loss
- **Key Point:** Requires state management

### Rekomendasi Implementasi

1. **Android:** Selalu gunakan native GoogleSignIn
2. **Web Desktop:** Popup-first dengan redirect fallback
3. **Web Mobile/Safari:** Direct redirect
4. **Backend:** Always verify ID Token di backend untuk security

---

## Referensi

1. **Firebase Auth Web:**
   https://firebase.google.com/docs/auth/web/google-signin

2. **FlutterFire Auth:**
   https://firebase.flutter.dev/docs/auth/usage/

3. **Google Identity Services:**
   https://developers.google.com/identity/oauth2/web/guides

4. **Google Sign-In Android:**
   https://developers.google.com/identity/sign-in/android

5. **Firebase Admin Token Verification:**
   https://firebase.google.com/docs/auth/admin/verify-id-tokens

---

**Dokumen ini memberikan visualisasi lengkap flow autentikasi Google Sign-In untuk mendukung pemahaman implementasi multi-platform.**

**Tanggal:** 2 Desember 2025  
**Versi:** 1.0  
**Status:** Complete

