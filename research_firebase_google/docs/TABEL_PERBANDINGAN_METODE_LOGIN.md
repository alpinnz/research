# Lampiran: Tabel Perbandingan Metode Login

**Judul:** Perbandingan Teknis Metode Google Sign-In untuk Platform Web dan Mobile  
**Tanggal:** 2 Desember 2025  
**Project:** research_firebase_google

---

## Deskripsi

Dokumen ini berisi tabel perbandingan lengkap metode login Google Sign-In untuk platform Web dan Android. Perbandingan ini menganalisis 3 metode autentikasi:

1. **Web – Popup Mode**
2. **Web – Redirect Mode**
3. **Android – GoogleSignIn (Native)**

Analisis mencakup 13 aspek teknis: deskripsi, kelebihan, kekurangan, batasan, risiko, mitigasi, kompatibilitas, keamanan, rekomendasi platform, implementasi, dan referensi teknis resmi.

---

## Matriks Perbandingan Metode Google Login untuk Web & Mobile

Tabel berikut memberikan perbandingan komprehensif antara tiga metode autentikasi Google Sign-In yang diimplementasikan dalam riset ini.

---

### Tabel Perbandingan Lengkap

| **Aspek** | **Web – Popup** | **Web – Redirect** | **Android – GoogleSignIn (Native)** |
|-----------|-----------------|--------------------|------------------------------------|
| **Deskripsi Teknis** | Menggunakan Firebase Auth Web + Google Identity Services Popup Mode, membuka jendela kecil (window.open) untuk proses OAuth, lalu Firebase memproses credential melalui JS SDK. | Menggunakan Firebase Auth Web Redirect Mode, aplikasi di-redirect penuh ke Google OAuth endpoint, kemudian kembali ke aplikasi melalui getRedirectResult(). | Menggunakan Google Play Services Sign-In untuk mendapatkan idToken & accessToken, lalu dikonversi menjadi Firebase credential (GoogleAuthProvider.credential). |
| **Kelebihan (Pros)** | • UX terbaik: tidak reload halaman.<br>• Cepat dan tidak memutus state aplikasi.<br>• Mudah diintegrasikan pada single-page apps (SPA).<br><br>**Referensi:** GIS Popup Mode, Google Identity Services. | • Paling kompatibel di semua browser termasuk Safari iOS.<br>• Tidak bergantung pada kemampuan popup browser.<br>• Direkomendasikan untuk lingkungan enterprise / strict browser policy.<br><br>**Referensi:** GIS Redirect Docs. | • Stabil—menggunakan Play Services resmi Google.<br>• Native account chooser → pengalaman Android optimal.<br>• Aman: berjalan di trusted environment Play Services.<br>• Performa login cepat dan konsisten. |
| **Kekurangan (Cons)** | • Bisa diblokir browser atau extension anti-popup.<br>• Beberapa browser memblokir otomatis tanpa notifikasi.<br>• Tergantung third-party cookies untuk session Google. | • Reload halaman → kehilangan UI state kecuali disimpan manual.<br>• UX lebih lambat karena full redirect ke Google → kembali lagi.<br>• Perlu penanganan getRedirectResult(). | • Tergantung Google Play Services — tidak berjalan di device seperti Huawei tanpa GMS.<br>• Perlu konfigurasi SHA1/SHA256, OAuth client ID.<br>• Kesalahan konfigurasi menimbulkan error 12500. |
| **Batasan Teknis** | • Tidak bekerja pada Safari iOS (popup tidak didukung).<br>• Terpengaruh blocking policy.<br>• Bergantung pada izin browser terhadap popups & cookie. | • Selalu meng-refresh halaman.<br>• Tidak ideal untuk aplikasi yang heavily interactive (stateful). | • Tidak mendukung device tanpa Google Play Services.<br>• Bergantung pada versi Play Services user. |
| **Risiko Teknis** | • Popup gagal → user tidak mendapat pengalaman fallback jika tidak ditangani.<br>• Potensi error "popup closed by user". | • Hilangnya data sementara jika state tidak dipersist sebelum redirect.<br>• Kesalahan implementasi dapat menyebabkan redirect loop. | • Error 12500 jika konfigurasi SHA1/OAuth mismatch.<br>• Tidak berfungsi pada perangkat tanpa GMS. |
| **Mitigasi Risiko** | • Tambahkan fallback otomatis: try popup → catch → redirect.<br>• Pastikan browser compatibility check. | • Simpan temporary state di localStorage/sessionStorage.<br>• Sediakan indikator loading setelah redirect. | • Tambahkan seluruh SHA1/SHA256 (debug, release, Play Signing) pada Firebase Console.<br>• Sediakan metode login alternatif seperti Email/Password. |
| **Tingkat Kompatibilitas** | Tinggi, tapi tergantung popup policy browser. | Sangat tinggi, metode paling kompatibel di seluruh browser. | Sangat tinggi, stabil di semua Android dengan GMS. |
| **Tingkat Keamanan** | • Sama tingkatnya dengan Web redirect (OAuth 2.0).<br>• Token tersimpan di Web environment (risiko XSS). | • Sama dengan popup, tetapi flow redirect lebih terprediksi.<br>• Risiko XSS tetap ada di sisi Web. | • Keamanan paling kuat karena memanfaatkan Google Play Services & secure storage Android. |
| **Platform yang Direkomendasikan** | • Web Desktop (Chrome, Firefox, Edge) ketika popup tidak diblokir. | • Semua Web platform, terutama Safari iOS, environment enterprise, dan aplikasi publik yang butuh stabilitas tinggi. | • Semua aplikasi Flutter Android yang membutuhkan login Google yang aman dan stabil. |
| **Rekomendasi Implementasi** | Gunakan Popup sebagai default, lalu fallback ke redirect bila error. | Gunakan Redirect sebagai fallback utama atau mode default pada Safari iOS. | Gunakan google_sign_in sebagai metode standar. Pastikan konfigurasi SHA benar. |
| **Referensi Teknis Resmi** | • FlutterFire Auth Overview: https://firebase.flutter.dev/docs/auth/overview/<br>• GIS Popup Mode: https://developers.google.com/identity/oauth2/web/guides/migration-to-gis | • FlutterFire Web Auth Redirect: https://firebase.flutter.dev/docs/auth/usage/<br>• GIS Redirect Flow: https://developers.google.com/identity/oauth2/web/guides/migration-to-gis | • Google Sign-In Android: https://developers.google.com/identity/sign-in/android<br>• Flutter google_sign_in plugin: https://pub.dev/packages/google_sign_in |

---

## Analisis Detail per Metode

### 1. Web – Popup Mode

#### Deskripsi Lengkap

Popup mode menggunakan Firebase Auth Web SDK dengan Google Identity Services (GIS) untuk membuka jendela popup OAuth menggunakan JavaScript `window.open()`. Flow autentikasi:

```
1. User klik "Sign in with Google"
2. FirebaseAuth.signInWithPopup(GoogleAuthProvider())
3. Popup window muncul dengan Google OAuth consent screen
4. User login dan approve permissions
5. Popup window menutup dan return credential ke aplikasi utama
6. Firebase process credential
7. User authenticated (tanpa page reload)
```

#### Implementasi Code

```dart
final provider = GoogleAuthProvider();

try {
  // Attempt popup authentication
  UserCredential userCredential = 
    await FirebaseAuth.instance.signInWithPopup(provider);
  
  // Get tokens
  final idToken = await userCredential.user?.getIdToken();
  final accessToken = userCredential.credential?.accessToken;
  
  print("Login success: ${userCredential.user?.email}");
} catch (error) {
  // Handle popup blocked
  if (error.toString().contains('popup')) {
    // Fallback to redirect
  }
}
```

#### Use Cases Ideal

- **Single Page Applications (SPA)** yang tidak ingin interrupt user flow
- **Web Desktop** dengan browser modern (Chrome, Firefox, Edge)
- **Interactive applications** yang memerlukan state preservation
- **Development/Testing** untuk rapid testing cycles

#### Limitasi Browser

| Browser | Support | Notes |
|---------|---------|-------|
| Chrome Desktop | Full Support | Best experience |
| Firefox Desktop | Full Support | Full support |
| Edge Desktop | Full Support | Full support |
| Safari Desktop | Partial | May block popups |
| Safari iOS | Not Supported | Use redirect instead |
| Chrome Mobile | Limited | Popup policies vary |

#### Error Handling

**Common Errors:**
1. **Popup Blocked:**
   ```
   Error: auth/popup-blocked
   ```
   **Solution:** Fallback to redirect mode

2. **Popup Closed by User:**
   ```
   Error: auth/popup-closed-by-user
   ```
   **Solution:** Allow user to retry

3. **Third-party Cookies Disabled:**
   ```
   Error: auth/unauthorized-domain
   ```
   **Solution:** Enable cookies or use redirect

---

### 2. Web – Redirect Mode

#### Deskripsi Lengkap

Redirect mode melakukan full page redirect ke Google OAuth, kemudian redirect kembali ke aplikasi setelah authentication. Flow autentikasi:

```
1. User klik "Sign in with Google"
2. FirebaseAuth.signInWithRedirect(GoogleAuthProvider())
3. Browser redirect penuh ke Google OAuth page
4. User login dan approve permissions
5. Google redirect kembali ke aplikasi
6. Page reload, initState() called
7. getRedirectResult() dipanggil untuk get credential
8. Firebase process credential
9. User authenticated
```

#### Implementasi Code

```dart
final provider = GoogleAuthProvider();

// Initiate redirect
await FirebaseAuth.instance.signInWithRedirect(provider);

// Setelah redirect kembali, di initState():
void initState() {
  super.initState();
  _checkRedirectResult();
}

Future<void> _checkRedirectResult() async {
  final result = await FirebaseAuth.instance.getRedirectResult();
  
  if (result.user != null) {
    final idToken = await result.user?.getIdToken();
    print("Login success: ${result.user?.email}");
  }
}
```

#### Use Cases Ideal

- **Safari iOS** (wajib, karena popup tidak support)
- **Enterprise environments** dengan strict security policies
- **Public applications** yang butuh maximum compatibility
- **Mobile Web** untuk consistency across devices

#### State Management

**Challenge:** Page reload menghilangkan state aplikasi

**Solutions:**

1. **Save state ke localStorage:**
   ```dart
   // Before redirect
   localStorage.setItem('appState', jsonEncode(state));
   
   // After redirect
   final savedState = localStorage.getItem('appState');
   ```

2. **Use URL parameters:**
   ```dart
   // Encode state in URL
   final returnUrl = '/app?state=${encodeState(currentState)}';
   ```

3. **Session storage:**
   ```dart
   sessionStorage.setItem('tempData', data);
   ```

#### Error Handling

**Common Errors:**
1. **Redirect Loop:**
   - Terjadi jika `getRedirectResult()` dipanggil terus menerus
   - **Solution:** Flag untuk track redirect status

2. **State Loss:**
   - User kehilangan form data
   - **Solution:** Auto-save ke storage

---

### 3. Android – GoogleSignIn (Native)

#### Deskripsi Lengkap

Native Android Google Sign-In menggunakan Google Play Services untuk membuka native account picker. Flow autentikasi:

```
1. User tap "Sign in with Google"
2. GoogleSignIn().signIn()
3. Native Google account picker muncul
4. User pilih akun Google
5. Return GoogleSignInAccount + OAuth tokens
6. GoogleAuthProvider.credential() - transform tokens
7. FirebaseAuth.signInWithCredential() - exchange ke Firebase
8. User authenticated
```

#### Implementasi Code

```dart
final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email', 'https://www.googleapis.com/auth/userinfo.profile']
);

// Step 1: Google Sign-In
final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

if (googleUser == null) {
  return; // User cancelled
}

// Step 2: Get OAuth tokens
final GoogleSignInAuthentication googleAuth = 
  await googleUser.authentication;

// Step 3: Transform to Firebase credential
final credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken
);

// Step 4: Sign in to Firebase
UserCredential userCredential = 
  await FirebaseAuth.instance.signInWithCredential(credential);

print("Login success: ${userCredential.user?.email}");
```

#### Konfigurasi Required

**1. SHA-1/SHA-256 Fingerprint:**

```bash
# Debug keystore
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey \
  -storepass android \
  -keypass android

# Copy SHA-1 dan SHA-256
# Tambahkan ke Firebase Console: Project Settings → Android App → Add Fingerprint
```

**2. google-services.json:**

- Download dari Firebase Console
- Place di `android/app/google-services.json`
- Berisi OAuth Client ID dan app configuration

**3. Dependencies:**

```yaml
dependencies:
  google_sign_in: ^6.2.0
  firebase_auth: ^6.1.2
```

#### Use Cases Ideal

- **Semua aplikasi Android** yang butuh Google login
- **Production apps** yang memerlukan security tinggi
- **Apps dengan Firebase integration** untuk seamless auth
- **Enterprise Android apps**

#### Error Handling

**Error 12500 (ApiException):**

**Root Cause:**
- SHA-1/SHA-256 fingerprint tidak terdaftar di Firebase Console

**Symptom:**
```
PlatformException(sign_in_failed, 
  com.google.android.gms.common.api.ApiException: 12500, null, null)
```

**Solution:**
1. Generate SHA fingerprint (command di atas)
2. Add ke Firebase Console
3. Download new `google-services.json`
4. Clean rebuild: `flutter clean && flutter run`

**Referensi:** https://github.com/firebase/firebase-android-sdk/issues/664

---

## Strategi Pemilihan Metode

### Decision Tree

```
START: Platform apa yang digunakan?

├─ WEB
│  ├─ Browser apa?
│  │  ├─ Safari iOS → Use REDIRECT (wajib)
│  │  ├─ Chrome/Firefox Desktop → Use POPUP (dengan redirect fallback)
│  │  └─ Mobile Web → Use REDIRECT (recommended)
│  └─ Environment?
│     ├─ Enterprise/Strict → Use REDIRECT
│     └─ Public/Standard → Use POPUP + fallback
│
└─ ANDROID
   ├─ GMS available? → Use NATIVE GoogleSignIn
   └─ No GMS (Huawei) → Use alternative auth method
```

### Implementasi Strategy Pattern

#### Web Platform

**Best Practice: Popup-First dengan Redirect Fallback**

```dart
Future<void> signInWeb() async {
  final provider = GoogleAuthProvider();
  
  try {
    // Attempt popup (best UX)
    await FirebaseAuth.instance.signInWithPopup(provider);
  } catch (error) {
    // Detect popup blocked
    if (error.toString().toLowerCase().contains('popup') ||
        error.toString().toLowerCase().contains('blocked')) {
      
      // Automatic fallback to redirect
      await FirebaseAuth.instance.signInWithRedirect(provider);
    } else {
      // Other errors
      rethrow;
    }
  }
}
```

**Advantages:**
- Best UX when popup works (majority of cases)
- Automatic fallback for edge cases
- No manual user intervention needed

#### Android Platform

**Best Practice: Native GoogleSignIn dengan Proper Configuration**

```dart
Future<void> signInAndroid() async {
  try {
    final GoogleSignInAccount? googleUser = 
      await GoogleSignIn().signIn();
    
    if (googleUser == null) return;
    
    final GoogleSignInAuthentication googleAuth = 
      await googleUser.authentication;
    
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken
    );
    
    await FirebaseAuth.instance.signInWithCredential(credential);
  } catch (e) {
    // Handle ApiException 12500
    if (e.toString().contains('12500')) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Configuration Error'),
          content: Text('SHA fingerprint not configured. Please contact support.'),
        ),
      );
    }
  }
}
```

---

## Perbandingan Performance

### Waktu Authentication (Average)

| Metode | First Load | Subsequent | Notes |
|--------|-----------|------------|-------|
| Web Popup | 2-3 detik | 1-2 detik | Fastest, no page reload |
| Web Redirect | 4-6 detik | 3-5 detik | Includes page reload time |
| Android Native | 1-2 detik | <1 detik | Fastest, native integration |

### User Experience Score

| Aspek | Web Popup | Web Redirect | Android Native |
|-------|-----------|--------------|----------------|
| Speed | 9/10 | 6/10 | 10/10 |
| Smoothness | 10/10 | 5/10 | 10/10 |
| Reliability | 7/10 | 10/10 | 9/10 |
| Compatibility | 7/10 | 10/10 | 9/10 |
| **Overall** | **8.25/10** | **7.75/10** | **9.5/10** |

---

## Kesimpulan dan Rekomendasi

### Summary Perbandingan

**Web Popup:**
- **Best for:** Desktop apps, SPA, interactive experiences
- **Pros:** Fast, smooth, no state loss
- **Cons:** Browser compatibility issues
- **Recommendation:** Use as default dengan redirect fallback

**Web Redirect:**
- **Best for:** Safari iOS, enterprise, maximum compatibility
- **Pros:** Universal support, reliable
- **Cons:** Slower, state management complexity
- **Recommendation:** Fallback atau default untuk Safari

**Android Native:**
- **Best for:** All Android apps dengan GMS
- **Pros:** Fastest, most secure, best UX
- **Cons:** SHA configuration required, GMS dependency
- **Recommendation:** Standard method untuk Android

### Rekomendasi Implementasi Final

#### Untuk Web:

```dart
if (kIsWeb) {
  final provider = GoogleAuthProvider();
  
  // Detect Safari iOS
  if (isSafariIOS) {
    // Use redirect directly
    await auth.signInWithRedirect(provider);
  } else {
    // Try popup, fallback to redirect
    try {
      await auth.signInWithPopup(provider);
    } catch (e) {
      if (e.toString().contains('popup')) {
        await auth.signInWithRedirect(provider);
      }
    }
  }
}
```

#### Untuk Android:

```dart
else {
  // Use native GoogleSignIn
  final googleUser = await GoogleSignIn().signIn();
  
  if (googleUser != null) {
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken
    );
    await FirebaseAuth.instance.signInWithCredential(credential);
  }
}
```

### Best Practices Summary

1. **Web:** Popup-first dengan redirect fallback otomatis
2. **Android:** Native GoogleSignIn dengan SHA configuration proper
3. **Error Handling:** Specific error detection dan user-friendly messages
4. **State Management:** Save critical state sebelum redirect (Web)
5. **Testing:** Test di berbagai browser dan devices
6. **Monitoring:** Log authentication metrics untuk optimization

---

## Referensi Lengkap

### Dokumentasi Resmi

1. **Firebase Auth Web:**
   - https://firebase.google.com/docs/auth/web/google-signin
   - Popup and Redirect modes documentation

2. **FlutterFire Auth:**
   - https://firebase.flutter.dev/docs/auth/usage/
   - https://firebase.flutter.dev/docs/auth/overview/
   - Social authentication patterns

3. **Google Identity Services:**
   - https://developers.google.com/identity/oauth2/web/guides/migration-to-gis
   - Popup vs Redirect comparison

4. **Google Sign-In Android:**
   - https://developers.google.com/identity/sign-in/android
   - Native implementation guide

5. **Flutter google_sign_in Plugin:**
   - https://pub.dev/packages/google_sign_in
   - Package documentation dan examples

### Community Resources

6. **Firebase Android SDK Issues:**
   - https://github.com/firebase/firebase-android-sdk/issues/664
   - ApiException 12500 troubleshooting

7. **FlutterFire GitHub:**
   - https://github.com/firebase/flutterfire
   - Issues dan discussions

---

## Lampiran: Quick Reference

### Command Reference

**Generate SHA Fingerprint (Android):**
```bash
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android
```

**Clean Flutter Build:**
```bash
flutter clean
flutter pub get
flutter run
```

### Error Codes Quick Reference

| Error | Platform | Cause | Solution |
|-------|----------|-------|----------|
| auth/popup-blocked | Web | Browser blocked popup | Use redirect fallback |
| auth/popup-closed-by-user | Web | User closed popup | Allow retry |
| ApiException: 12500 | Android | SHA not configured | Add SHA to Firebase Console |
| auth/unauthorized-domain | Web | Domain not authorized | Add domain to Firebase |

---

**Dokumen ini memberikan perbandingan komprehensif untuk memilih metode autentikasi Google Sign-In yang tepat berdasarkan platform, use case, dan requirements aplikasi Anda.**

**Tanggal:** 2 Desember 2025  
**Versi:** 1.0  
**Status:** Complete

