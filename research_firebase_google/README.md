# Research Firebase Google Sign-In

**Penelitian Implementasi Google Sign-In dengan Firebase Authentication untuk Platform Web dan Android**

Project Flutter untuk riset mendalam tentang implementasi autentikasi Google menggunakan Firebase, mencakup analisis OAuth 2.0 flow, error handling, dan best practices untuk multi-platform development.

---

## Laporan Riset

**[LAPORAN RISET LENGKAP](docs/LAPORAN_RISET.md)** - Dokumen akademis lengkap yang mencakup:
- Latar belakang dan metodologi penelitian
- Implementasi teknis Web vs Android
- Analisis OAuth credential transformation
- Error handling dan edge cases
- Kesimpulan dan rekomendasi

**[PANDUAN LAMPIRAN](docs/PANDUAN_LAMPIRAN.md)** - Cara menggunakan dokumen untuk laporan riset Anda:
- Dokumen mana yang harus dilampirkan
- Cara convert ke PDF
- Template citation untuk laporan
- Checklist sebelum submit

---

## Status Implementasi

- **Google Sign-In:** v6.2.0 (Stable & Production Ready)
- **Firebase Auth:** v6.1.2
- **Firebase Core:** v4.2.1
- **Platform Support:** Web, Android, iOS
- **Compile Status:** No Errors
- **Web Client ID:** Configured
- **Android SHA:** Configured

## Fokus Penelitian

### Implementasi Platform-Specific

#### Web Authentication
```dart
// Popup Authentication (Preferred)
FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider())

// Redirect Fallback (for popup-blocked)
FirebaseAuth.instance.signInWithRedirect(GoogleAuthProvider())
await FirebaseAuth.instance.getRedirectResult()
```

#### Android Authentication
```dart
// OAuth Flow
GoogleSignIn().signIn() 
  → GoogleSignInAuthentication 
  → GoogleAuthProvider.credential() 
  → FirebaseAuth.instance.signInWithCredential()
```

**Referensi:**
- FlutterFire Authentication Usage: https://firebase.flutter.dev/docs/auth/usage/
- GoogleSignIn plugin: https://pub.dev/packages/google_sign_in

## Features

- Web Sign-In dengan popup authentication
- Automatic fallback ke redirect saat popup blocked
- Android native Google Sign-In integration
- OAuth 2.0 credential transformation ke Firebase
- Real-time auth state monitoring dengan StreamBuilder
- Comprehensive error handling dan logging
- Session persistence across page reloads
- ID Token extraction untuk backend verification

## Setup

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Konfigurasi Google Sign-In untuk Web (WAJIB)

**Error yang terjadi jika tidak setup:**
```
ClientID not set. Either set it on a <meta name="google-signin-client_id" content="CLIENT_ID" /> tag
```

**Cara fix:**

1. Buka [Google Cloud Console](https://console.cloud.google.com/apis/credentials)
2. Dapatkan **Web Client ID** dari OAuth 2.0 Client IDs
3. Edit `web/index.html` dan ganti `YOUR_WEB_CLIENT_ID` dengan Client ID Anda

**📚 Panduan lengkap**: [docs/WEB_CLIENT_ID_SETUP.md](docs/WEB_CLIENT_ID_SETUP.md)

### 3. Run Application

**Web:**
```bash
flutter run -d chrome
```

**Android:**
```bash
flutter run -d <device-id>
```

**iOS:**
```bash
flutter run -d <ios-device-id>
```

## Arsitektur Implementasi

### Project Structure
```
lib/
├── main.dart              # Core auth implementation
│   ├── Web: signInWithPopup() + fallback signInWithRedirect()
│   ├── Android: GoogleSignIn() → credential transformation
│   └── StreamBuilder untuk auth state management
├── auth_logger.dart       # Comprehensive logging system
└── firebase_options.dart  # Auto-generated Firebase config
```

### Mekanisme Kredensial OAuth → Firebase

```
1. User Login → Google OAuth Screen
2. Google Response → Access Token + ID Token
3. Wrap Credential → GoogleAuthProvider.credential()
4. Firebase Exchange → signInWithCredential()
5. Firebase Session → Authenticated User
```

Implementasi ini mengikuti pola resmi FlutterFire untuk social authentication, di mana kredensial OAuth ditransformasikan menjadi Firebase credential untuk unified authentication state.

## Dokumentasi

**[INDEX LENGKAP DOKUMENTASI](docs/INDEX.md)** - Daftar semua dokumen dengan deskripsi lengkap

### Dokumen Utama untuk Laporan Riset
1. **[LAPORAN RISET LENGKAP](docs/LAPORAN_RISET.md)** (~50 halaman)
   - Dokumen akademis formal dengan 10 bab
   - Abstrak, metodologi, implementasi, analisis, kesimpulan
   - **Rekomendasikan untuk dilampirkan ke laporan riset formal**

2. **[LAMPIRAN TEKNIS](docs/LAMPIRAN_TEKNIS.md)** (Lengkap)
   - Tabel daftar lampiran yang harus ada
   - Diagram flow autentikasi (Web & Android)
   - Tabel perbandingan metode login (Popup, Redirect, Native)
   - **Wajib dilampirkan untuk kelengkapan riset**

3. **[RINGKASAN EKSEKUTIF](docs/RINGKASAN_EKSEKUTIF.md)** (~4 halaman)
   - Versi ringkas untuk quick reference
   - Cocok untuk executive summary atau presentasi

4. **[EXPERIMENT LOGS](docs/EXPERIMENT_LOGS.md)** (~20 halaman)
   - Log real dari berbagai skenario testing
   - Bukti empiris dengan error messages lengkap

### Setup Guides
- [Web Client ID Setup](docs/WEB_CLIENT_ID_SETUP.md) - WAJIB untuk Web platform
- [Firebase Configuration](docs/FIREBASE_CONFIG.md) - Detail konfigurasi Firebase project
- [Auth Logger Guide](docs/AUTH_LOGGER_README.md) - Dokumentasi logging system

### Technical Notes
- [Google Sign-In v7 Migration](docs/google_sign_in_v7_migration.md) - Breaking changes dan alasan menggunakan v6.2.0

## Catatan Penting

1. **Web**: Memerlukan Web Client ID di `web/index.html`
2. **Android**: Memerlukan `google-services.json` di `android/app/`
3. **iOS**: Memerlukan `GoogleService-Info.plist` di `ios/Runner/`
4. **Google Sign-In v7.2.0 TIDAK KOMPATIBEL** - Proyek ini menggunakan v6.2.0 yang stabil

## Temuan Penelitian

### Skenario yang Berhasil Didokumentasikan
- Web popup authentication dengan ID Token extraction
- Web redirect authentication sebagai fallback
- Android native Google Sign-In dengan credential transformation
- Auth state persistence setelah page reload
- Seamless sign out dari Google dan Firebase

### Error Cases yang Teridentifikasi dan Resolved

#### 1. Popup Blocked by Browser
**Platform:** Web  
**Error:** `FirebaseError: auth/popup-blocked`  
**Solution:** Automatic fallback ke `signInWithRedirect()`

#### 2. Android ApiException 12500
**Platform:** Android  
**Error:** `PlatformException: sign_in_failed, ApiException: 12500`  
**Root Cause:** Missing SHA-1/SHA-256 fingerprint  
**Solution:** 
```bash
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android
```
Tambahkan fingerprint ke Firebase Console → Download ulang `google-services.json`

**Referensi:** https://github.com/firebase/firebase-android-sdk/issues/664

#### 3. Web ClientID Not Set
**Platform:** Web  
**Error:** `ClientID not set. Either set it on a <meta> tag...`  
**Solution:** Tambahkan Web Client ID di `web/index.html`  
**Panduan:** [docs/WEB_CLIENT_ID_SETUP.md](docs/WEB_CLIENT_ID_SETUP.md)

### Perbedaan Platform Web vs Android

| Aspek | Web | Android |
|-------|-----|---------|
| **SDK** | Firebase Auth Web SDK | google_sign_in + Firebase Auth |
| **OAuth Flow** | Browser-based | Native account picker |
| **Popup Support** | Ya (dengan fallback) | N/A |
| **Configuration** | Web Client ID | SHA fingerprint |
| **Session** | localStorage | SharedPreferences |

## Troubleshooting

### Web: "ClientID not set"
→ Lihat [docs/WEB_CLIENT_ID_SETUP.md](docs/WEB_CLIENT_ID_SETUP.md)

### Android: ApiException 12500
→ Tambahkan SHA-1 fingerprint ke Firebase Console  
→ Detail: [docs/LAPORAN_RISET.md#6.2.2](docs/LAPORAN_RISET.md)

### Android: Sign-in tidak bekerja
→ Cek `google-services.json` sudah ada di `android/app/`

### iOS: Sign-in tidak bekerja
→ Cek `GoogleService-Info.plist` sudah ada di `ios/Runner/`

## Referensi Akademis

Penelitian ini mengikuti panduan resmi dan best practices dari:

1. **FlutterFire Authentication Usage**  
   https://firebase.flutter.dev/docs/auth/usage/  
   *Pola resmi untuk social authentication di Flutter*

2. **Google Sign-In Plugin Documentation**  
   https://pub.dev/packages/google_sign_in  
   *Implementasi native OAuth 2.0 untuk mobile*

3. **Firebase Auth Web Guide**  
   https://firebase.google.com/docs/auth/web/google-signin  
   *Web authentication dengan popup dan redirect*

4. **Google Android Client Auth**  
   https://developers.google.com/android/guides/client-auth  
   *OAuth 2.0 client authentication untuk Android*

## Citation

Jika Anda menggunakan penelitian ini sebagai referensi, silakan cite sebagai:

```
Alpinnz. (2025). Research Firebase Google Sign-In: 
Implementasi Multi-Platform Authentication dengan Flutter. 
GitHub Repository: research_firebase_google
```

