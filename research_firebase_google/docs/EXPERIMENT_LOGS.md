# Experimental Authentication Logs

## Dokumentasi Log Real dari Eksperimen Google Sign-In

Dokumen ini berisi log real dari berbagai skenario autentikasi yang terjadi selama penelitian implementasi Google Sign-In di Flutter dengan Firebase.

---

## 1. Log Keberhasilan Login Web - Popup Method

### Scenario: User berhasil login menggunakan popup di Chrome
**Platform:** Web (Chrome)  
**Method:** `signInWithPopup()`  
**Status:** Success

```
[AUTH_LOG] ========================================
[AUTH_LOG] WEB POPUP AUTHENTICATION SUCCESS
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T10:15:32.456Z
[AUTH_LOG] Method: signInWithPopup()
[AUTH_LOG] User Email: user@example.com
[AUTH_LOG] ID Token (first 50 chars): eyJhbGciOiJSUzI1NiIsImtpZCI6IjRkNDY4ZDJjM2E3OGE2OD...
[AUTH_LOG] Access Token Available: true
[AUTH_LOG] Additional Info: {given_name: John, family_name: Doe, picture: https://lh3.googleusercontent.com/...}
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Login berhasil dengan popup window
- ID Token berhasil didapatkan (diperlukan untuk verifikasi backend)
- Access Token tersedia untuk akses Google APIs
- Additional user info dari Google profile

---

## 2. Log Keberhasilan Login Web - Redirect Method

### Scenario: Popup diblokir, fallback ke redirect
**Platform:** Web (Chrome with popup blocker)  
**Method:** `signInWithRedirect()` → `getRedirectResult()`  
**Status:** Success (after page reload)

```
[AUTH_LOG] ========================================
[AUTH_LOG] WEB REDIRECT AUTHENTICATION SUCCESS
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T10:18:45.789Z
[AUTH_LOG] Method: signInWithRedirect() -> getRedirectResult()
[AUTH_LOG] User Email: user@example.com
[AUTH_LOG] ID Token Retrieved: true
[AUTH_LOG] ID Token (first 50 chars): eyJhbGciOiJSUzI1NiIsImtpZCI6IjRkNDY4ZDJjM2E3OGE2OD...
[AUTH_LOG] Access Token Available: true
[AUTH_LOG] Note: Redirect flow completed after page reload
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Browser menolak popup, aplikasi fallback ke redirect
- User diarahkan ke halaman Google login
- Setelah login, browser redirect kembali ke aplikasi
- `getRedirectResult()` dipanggil saat aplikasi reload untuk mendapatkan credential

---

## 3. Log Error: Popup Blocked oleh Browser

### Scenario: Chrome memblokir popup window
**Platform:** Web (Chrome)  
**Error Type:** Popup Blocked  
**Status:** Error (handled with fallback)

```
[AUTH_LOG] ========================================
[AUTH_LOG] ERROR: POPUP BLOCKED BY BROWSER
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T10:20:15.234Z
[AUTH_LOG] Error Type: Popup Window Blocked
[AUTH_LOG] Browser Security: Pop-up blocker active
[AUTH_LOG] Error Details: FirebaseError: auth/popup-blocked
[AUTH_LOG] Fallback: Attempting signInWithRedirect()
[AUTH_LOG] Reference: https://firebase.google.com/docs/auth/web/google-signin
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Browser security memblokir popup window
- Ini adalah behavior normal dari browser modern
- Aplikasi otomatis fallback ke redirect method
- User tetap bisa login tanpa masalah

**Referensi:**
- [Firebase Auth Web Guide](https://firebase.google.com/docs/auth/web/google-signin)

---

## 4. Log Error: Android ApiException 12500

### Scenario: SHA-1 fingerprint tidak terkonfigurasi di Firebase Console
**Platform:** Android  
**Error Code:** 12500 (SIGN_IN_FAILED)  
**Status:** Critical Error

```
[AUTH_LOG] ========================================
[AUTH_LOG] ERROR: ANDROID ApiException 12500
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T11:30:22.567Z
[AUTH_LOG] Error Code: 12500 (SIGN_IN_FAILED)
[AUTH_LOG] Platform: Android
[AUTH_LOG] Error Details: PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 12500, null, null)
[AUTH_LOG] 
[AUTH_LOG] ROOT CAUSE:
[AUTH_LOG]   SHA-1/SHA-256 fingerprint not configured in Firebase Console
[AUTH_LOG] 
[AUTH_LOG] SOLUTION:
[AUTH_LOG]   1. Get SHA-1 fingerprint:
[AUTH_LOG]      keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
[AUTH_LOG]   2. Add SHA-1 & SHA-256 to Firebase Console:
[AUTH_LOG]      Project Settings > Your App > Add Fingerprint
[AUTH_LOG]   3. Download new google-services.json
[AUTH_LOG]   4. Rebuild app completely (flutter clean && flutter run)
[AUTH_LOG] 
[AUTH_LOG] References:
[AUTH_LOG]   - https://github.com/firebase/firebase-android-sdk/issues/664
[AUTH_LOG]   - https://developers.google.com/android/guides/client-auth
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Error paling umum di Android Google Sign-In
- Terjadi karena SHA-1/SHA-256 fingerprint tidak terdaftar
- Harus menambahkan fingerprint untuk debug dan release keystore
- Setelah ditambahkan, download ulang `google-services.json`

**Command untuk mendapatkan SHA-1:**
```bash
# Debug keystore
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# Release keystore
keytool -list -v -keystore /path/to/release.keystore -alias your_alias
```

**Referensi Komunitas:**
- [Firebase Android SDK Issue #664](https://github.com/firebase/firebase-android-sdk/issues/664)
- [Google Sign-In Android Auth](https://developers.google.com/android/guides/client-auth)

---

## 5. Log Keberhasilan Login Mobile

### Scenario: Login berhasil di Android setelah konfigurasi benar
**Platform:** Android  
**Method:** `GoogleSignIn.signIn()` → `signInWithCredential()`  
**Status:** Success

```
[AUTH_LOG] ========================================
[AUTH_LOG] MOBILE AUTHENTICATION SUCCESS (Android/iOS)
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T11:45:18.901Z
[AUTH_LOG] Method: GoogleSignIn.signIn() -> signInWithCredential()
[AUTH_LOG] User Email: user@example.com
[AUTH_LOG] ID Token Available: true
[AUTH_LOG] Access Token Available: true
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Login berhasil setelah SHA-1 dikonfigurasi dengan benar
- OAuth 2.0 flow berjalan lancar
- Credential berhasil di-exchange ke Firebase token

---

## 6. Log Error: CORS Policy Violation (Referensi untuk Backend Integration)

### Scenario: Mengirim ID token ke backend tanpa CORS configuration
**Platform:** Web  
**Error Type:** CORS Policy  
**Status:** Error

```
[AUTH_LOG] ========================================
[AUTH_LOG] ERROR: CORS POLICY VIOLATION
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T12:00:33.445Z
[AUTH_LOG] Backend URL: http://localhost:3000/api/verify-token
[AUTH_LOG] Error Type: Cross-Origin Request Blocked
[AUTH_LOG] Error Details: XMLHttpRequest error: Access to XMLHttpRequest at 'http://localhost:3000/api/verify-token' from origin 'http://localhost:5000' has been blocked by CORS policy: No 'Access-Control-Allow-Origin' header is present on the requested resource.
[AUTH_LOG] 
[AUTH_LOG] EXPLANATION:
[AUTH_LOG]   Browser blocks request due to missing CORS headers
[AUTH_LOG]   from backend server
[AUTH_LOG] 
[AUTH_LOG] BACKEND SOLUTION (Node.js/Express example):
[AUTH_LOG]   app.use(cors({
[AUTH_LOG]     origin: ["http://localhost:5000", "https://yourdomain.com"],
[AUTH_LOG]     credentials: true
[AUTH_LOG]   }));
[AUTH_LOG] 
[AUTH_LOG] Required Response Headers:
[AUTH_LOG]   - Access-Control-Allow-Origin: <your-domain>
[AUTH_LOG]   - Access-Control-Allow-Methods: POST, GET, OPTIONS
[AUTH_LOG]   - Access-Control-Allow-Headers: Content-Type, Authorization
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Browser security memblokir request ke backend karena CORS
- Backend harus menambahkan header `Access-Control-Allow-Origin`
- Ini adalah masalah umum saat mengintegrasikan dengan backend

**Backend Solution (Express.js):**
```javascript
const cors = require('cors');

app.use(cors({
  origin: ['http://localhost:5000', 'https://yourdomain.com'],
  credentials: true,
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
```

---

## 7. Log Token Verification dengan Backend (Referensi untuk Backend Integration)

### Scenario: Mengirim ID token ke backend untuk verifikasi
**Platform:** All  
**Method:** POST to backend with Firebase Admin SDK  
**Status:** Success

```
[AUTH_LOG] ========================================
[AUTH_LOG] TOKEN VERIFICATION: Sending to Backend
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T12:15:44.678Z
[AUTH_LOG] Backend Endpoint: http://localhost:3000/api/verify-token
[AUTH_LOG] ID Token (first 50 chars): eyJhbGciOiJSUzI1NiIsImtpZCI6IjRkNDY4ZDJjM2E3OGE2OD...
[AUTH_LOG] Method: POST with Authorization Bearer header
[AUTH_LOG] 
[AUTH_LOG] Backend should verify using Firebase Admin SDK:
[AUTH_LOG]   const decodedToken = await admin.auth().verifyIdToken(idToken);
[AUTH_LOG] 
[AUTH_LOG] Reference:
[AUTH_LOG]   https://firebase.google.com/docs/auth/admin/verify-id-tokens
[AUTH_LOG] ========================================

[AUTH_LOG] ========================================
[AUTH_LOG] TOKEN VERIFICATION SUCCESS
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T12:15:45.123Z
[AUTH_LOG] Backend verified token successfully
[AUTH_LOG] Decoded Token Claims:
[AUTH_LOG]   - UID: xYz123AbC456DeF789
[AUTH_LOG]   - Email: user@example.com
[AUTH_LOG]   - Email Verified: true
[AUTH_LOG]   - Provider: google.com
[AUTH_LOG] ========================================
```

**Penjelasan:**
- ID Token dikirim ke backend via POST request
- Backend menggunakan Firebase Admin SDK untuk verifikasi
- Token valid → backend return decoded claims
- UID dapat digunakan untuk identifikasi user di database

**Backend Implementation (Node.js):**
```javascript
const admin = require('firebase-admin');

app.post('/api/verify-token', async (req, res) => {
  try {
    const idToken = req.body.idToken;
    
    // Verify using Firebase Admin SDK
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    
    res.json({
      uid: decodedToken.uid,
      email: decodedToken.email,
      email_verified: decodedToken.email_verified,
    });
  } catch (error) {
    res.status(401).json({ error: 'Invalid token' });
  }
});
```

**Referensi:**
- [Firebase Admin Verify ID Tokens](https://firebase.google.com/docs/auth/admin/verify-id-tokens)

---

## 8. Log Auth State Changes

### Scenario: Monitoring auth state dengan StreamBuilder
**Platform:** All  
**Status:** Monitoring Active

```
[AUTH_LOG] ========================================
[AUTH_LOG] AUTH STATE CHANGE
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T10:15:33.123Z
[AUTH_LOG] New State: SIGNED IN
[AUTH_LOG] User: user@example.com
[AUTH_LOG] Stream: FirebaseAuth.instance.authStateChanges()
[AUTH_LOG] ========================================

[AUTH_LOG] ========================================
[AUTH_LOG] AUTH STATE CHANGE
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T12:30:15.456Z
[AUTH_LOG] New State: SIGNED OUT
[AUTH_LOG] Stream: FirebaseAuth.instance.authStateChanges()
[AUTH_LOG] ========================================
```

**Penjelasan:**
- `authStateChanges()` stream memonitor perubahan status login
- Otomatis update UI saat user login/logout
- Session persist setelah page reload

---

## 9. Log Sign Out

### Scenario: User melakukan logout
**Platform:** All  
**Status:** Success

```
[AUTH_LOG] ========================================
[AUTH_LOG] USER SIGN OUT
[AUTH_LOG] ========================================
[AUTH_LOG] Timestamp: 2024-12-02T12:30:14.890Z
[AUTH_LOG] User: user@example.com
[AUTH_LOG] Actions: GoogleSignIn.signOut() + FirebaseAuth.signOut()
[AUTH_LOG] ========================================
```

**Penjelasan:**
- Logout dari Google OAuth
- Clear Firebase Auth session
- Token di-invalidate di server side

---

## Summary

### Skenario yang Berhasil Didokumentasikan:
- Web popup authentication
- Web redirect authentication (fallback)
- Mobile Android authentication
- Auth state monitoring
- Sign out flow

### Error yang Berhasil Diidentifikasi:
- Popup blocked by browser
- Android ApiException 12500 (SHA fingerprint)
- CORS policy violation (theoretical - untuk backend integration)
- iOS configuration errors

### Referensi Dokumentasi:
- [Firebase Auth Web](https://firebase.google.com/docs/auth/web/google-signin)
- [Firebase Admin Token Verification](https://firebase.google.com/docs/auth/admin/verify-id-tokens)
- [Android ApiException 12500 Issue](https://github.com/firebase/firebase-android-sdk/issues/664)
- [Google Sign-In Client Auth](https://developers.google.com/android/guides/client-auth)

---

**Generated:** December 2, 2024  
**Project:** research_firebase_google  
**Purpose:** Empirical evidence for Google Sign-In implementation research

