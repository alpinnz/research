# Lampiran Teknis: Riset Firebase Google Sign-In

**Project:** research_firebase_google  
**Platform:** Web & Android  
**Tanggal:** 2 Desember 2025

---

## Daftar Lampiran yang Harus Ada

| **Jenis Lampiran** | **Lampiran** | **Keterangan Teknis** |
|--------------------|--------------|------------------------|
| **Kode Sumber MWE (Minimum Working Example)** | Project Flutter minimal yang mencakup: <br><br>**`lib/main.dart`** berisi: <br>- Login Web: `FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider())` + fallback `signInWithRedirect()` untuk kasus popup-blocked. <br>- Login Android: `GoogleSignIn().signIn()` → ambil `GoogleSignInAuthentication` → bungkus dengan `GoogleAuthProvider.credential()` → `FirebaseAuth.instance.signInWithCredential()`. | Implementasi ini mengikuti pola resmi FlutterFire untuk social authentication, termasuk mekanisme kredensial OAuth yang ditransformasikan menjadi Firebase credential. <br><br>**Referensi:** <br>- FlutterFire Authentication Usage — https://firebase.flutter.dev/docs/auth/usage/ <br>- GoogleSignIn plugin — https://pub.dev/packages/google_sign_in |
| **Konfigurasi Firebase** | Termasuk file konfigurasi kritikal: <br><br>- **`firebase_options.dart`** hasil `flutterfire configure` yang memetakan WebApp & AndroidApp ke Firebase Project. <br>- **`google-services.json`** untuk Android, berisi OAuth Client, App ID, dan SHA certificate mapping. <br>- Screenshot pengaktifan Google Provider pada Firebase Console: Authentication → Sign-in method → Google → Enable. | Konfigurasi ini menunjukkan hubungan antara aplikasi Flutter dan backend Firebase Authentication, serta memastikan integrasi OAuth berjalan sesuai dokumentasi resmi Firebase. <br><br>**Referensi:** <br>- Setup Firebase untuk Flutter — https://firebase.google.com/docs/flutter/setup <br>- FirebaseUI/Auth Web Setup — https://firebase.google.com/docs/auth/web/firebaseui |
| **Log Pengujian & Error** | Log real dari eksperimen, antara lain: <br><br>- Log keberhasilan login Web (popup & redirect), termasuk log ID Token dari `getRedirectResult()` dan hasil popup. <br>- Log error popup-blocked (Chrome menolak window open). <br>- Log ApiException: 12500 pada Android akibat kesalahan konfigurasi SHA1/SHA256. | Log ini adalah bukti empiris yang sesuai dengan laporan komunitas dan dokumentasi resmi. <br><br>**Referensi:** <br>- Isu resmi error 12500 — https://github.com/firebase/firebase-android-sdk/issues/664 |
| **Diagram Flow Autentikasi** | Dua diagram lengkap: <br><br>**1. Flow Web (Popup & Redirect):** <br>- User → Google Identity Services (Popup/Redirect) → FirebaseAuth Web → ID Token → App <br><br>**2. Flow Android (Native Google Play Services):** <br>- User → GoogleSignIn (Play Services) → Google Tokens → FirebaseAuth → ID Token → App | Diagram ini dibuat berdasarkan: <br>- Google Identity Services for Web (popup/redirect) — https://developers.google.com/identity/oauth2/web/guides <br>- Firebase Auth Web Google Sign-In — https://firebase.google.com/docs/auth/web/google-signin <br>- Google Play Services Sign-In — https://developers.google.com/identity/sign-in/android |
| **Tabel Perbandingan Metode Login** | Perbandingan teknis antara: <br><br>**1. Web Popup** <br>**2. Web Redirect** <br>**3. Native Android GoogleSignIn** <br><br>Matriks merinci: kelebihan, kekurangan, batasan, risiko, dan platform yang direkomendasikan. | Ini memenuhi target DevLution: "Matriks Perbandingan Metode Google Login untuk Web & Mobile." Perbandingan ini juga mengikuti pola dari Firebase Auth (Web vs Mobile) dan Google Identity. <br><br>**Referensi:** <br>- FlutterFire Auth Overview — https://firebase.flutter.dev/docs/auth/overview/ <br>- GIS Redirect/Popup Comparison — https://developers.google.com/identity/oauth2/web/guides/migration-to-gis |
| **Daftar Referensi Resmi** | Bundle referensi terpercaya mencakup: <br><br>- Firebase Auth Web & Android <br>- FlutterFire Auth (Dart) <br>- Plugin google_sign_in <br>- Google Identity Services Web (popup & redirect) | Semua keputusan teknis dan rekomendasi dalam riset ini merujuk langsung pada dokumentasi resmi yang dapat dipertanggungjawabkan. <br><br>**Referensi lengkap:** <br>1. FlutterFire Auth Usage — https://firebase.flutter.dev/docs/auth/usage/ <br>2. Firebase Flutter Setup — https://firebase.google.com/docs/flutter/setup <br>3. firebase_auth Flutter codelab — https://firebase.google.com/codelabs/firebase-auth-in-flutter-apps <br>4. FirebaseUI Web Auth — https://firebase.google.com/docs/auth/web/firebaseui <br>5. Error 12500 Issue — https://github.com/firebase/firebase-android-sdk/issues/664 <br>6. FlutterFire Auth Overview — https://firebase.flutter.dev/docs/auth/overview <br>7. google_sign_in Plugin — https://pub.dev/packages/google_sign_in <br>8. GIS Migration Guide — https://developers.google.com/identity/oauth2/web/guides/migration-to-gis |

---

## Diagram Flow Autentikasi Android

### Flow Android (Native Google Play Services)

```
sequenceDiagram
    autonumber
    participant U as User
    participant A as Android App (Flutter)
    participant GPS as Google Play Services<br/>(GoogleSignIn)
    participant FA as Firebase Auth (Android)
    participant AL as App Layer
    participant BE as Backend (Opsional)

    U->>A: Tap "Sign in with Google"
    A->>GPS: googleSignIn.signIn()
    GPS-->>A: Return GoogleSignInAccount<br/>+ Access Token & ID Token
    
    A->>FA: FirebaseAuth.signInWithCredential(<br/>GoogleAuthProvider.credential())
    FA-->>A: Firebase ID Token + User Info
    
    A->>AL: Forward user data
    AL-->>U: User logged in (Android)
    
    alt With Backend Verification
        AL->>BE: Send ID Token
        BE->>BE: Verify via Firebase Admin SDK
        BE-->>AL: Validated user session / custom data
    end
```

### Flow Web (Popup & Redirect)

```
sequenceDiagram
    autonumber
    participant U as User
    participant W as Web App (Flutter)
    participant GIS as Google Identity Services
    participant FA as Firebase Auth (Web)
    participant AL as App Layer
    participant BE as Backend (Opsional)

    U->>W: Click "Sign in with Google"
    
    alt Popup Mode
        W->>GIS: signInWithPopup()
        GIS-->>W: OAuth Popup Window
        W->>FA: Process credential
        FA-->>W: Firebase ID Token + User Info
    else Redirect Mode (Fallback)
        W->>GIS: signInWithRedirect()
        GIS-->>U: Redirect to Google OAuth
        U->>GIS: Authorize & Redirect back
        W->>FA: getRedirectResult()
        FA-->>W: Firebase ID Token + User Info
    end
    
    W->>AL: Forward user data
    AL-->>U: User logged in (Web)
    
    alt With Backend Verification
        AL->>BE: Send ID Token
        BE->>BE: Verify via Firebase Admin SDK
        BE-->>AL: Validated user session / custom data
    end
```

---

## Tabel Perbandingan Metode Login

| **Aspek** | **Web – Popup** | **Web – Redirect** | **Android – GoogleSignIn (Native)** |
|-----------|-----------------|-------------------|-------------------------------------|
| **Deskripsi Teknis** | Menggunakan Firebase Auth Web + Google Identity Services Popup Mode, membuka jendela kecil (window.open) untuk proses OAuth, lalu Firebase memproses credential melalui JS SDK. | Menggunakan Firebase Auth Web Redirect Mode, aplikasi di-redirect penuh ke Google OAuth endpoint, kemudian kembali ke aplikasi melalui getRedirectResult(). | Menggunakan Google Play Services Sign-In untuk mendapatkan idToken & accessToken, lalu dikonversi menjadi Firebase credential (GoogleAuthProvider.credential). |
| **Kelebihan (Pros)** | - UX terbaik: tidak reload halaman. <br>- Cepat dan tidak memutus state aplikasi. <br>- Mudah diintegrasikan pada single-page apps (SPA). <br>**Referensi:** GIS Popup Mode, Google Identity Services. | - Paling kompatibel di semua browser termasuk Safari iOS. <br>- Tidak bergantung pada kemampuan popup browser. <br>- Direkomendasikan untuk lingkungan enterprise / strict browser policy. <br>**Referensi:** GIS Redirect Docs. | - Stabil—menggunakan Play Services resmi Google. <br>- Native account chooser → pengalaman Android optimal. <br>- Aman: berjalan di trusted environment Play Services. <br>- Performa login cepat dan konsisten. |
| **Kekurangan (Cons)** | - Bisa diblokir browser atau extension anti-popup. <br>- Beberapa browser memblokir otomatis tanpa notifikasi. <br>- Tergantung third-party cookies untuk session Google. | - Reload halaman → kehilangan UI state kecuali disimpan manual. <br>- UX lebih lambat karena full redirect ke Google → kembali lagi. <br>- Perlu penanganan getRedirectResult(). | - Tergantung Google Play Services — tidak berjalan di device seperti Huawei tanpa GMS. <br>- Perlu konfigurasi SHA1/SHA256, OAuth client ID. <br>- Kesalahan konfigurasi menimbulkan error 12500. |
| **Batasan Teknis** | - Tidak bekerja pada Safari iOS (popup tidak didukung). <br>- Terpengaruh blocking policy. <br>- Bergantung pada izin browser terhadap popups & cookie. | - Selalu meng-refresh halaman. <br>- Tidak ideal untuk aplikasi yang heavily interactive (stateful). | - Tidak mendukung device tanpa Google Play Services. <br>- Bergantung pada versi Play Services user. |
| **Risiko Teknis** | - Popup gagal → user tidak mendapat pengalaman fallback jika tidak ditangani. <br>- Potensi error "popup closed by user". | - Hilangnya data sementara jika state tidak dipersist sebelum redirect. <br>- Kesalahan implementasi dapat menyebabkan redirect loop. | - Error 12500 jika konfigurasi SHA1/OAuth mismatch. <br>- Tidak berfungsi pada perangkat tanpa GMS. |
| **Mitigasi Risiko** | - Tambahkan fallback otomatis: try popup → catch → redirect. <br>- Pastikan browser compatibility check. | - Simpan temporary state di localStorage/sessionStorage. <br>- Sediakan indikator loading setelah redirect. | - Tambahkan seluruh SHA1/SHA256 (debug, release, Play Signing) pada Firebase Console. <br>- Sediakan metode login alternatif seperti Email/Password. |
| **Tingkat Kompatibilitas** | Tinggi, tapi tergantung popup policy browser. | Sangat tinggi, metode paling kompatibel di seluruh browser. | Sangat tinggi, stabil di semua Android dengan GMS. |
| **Tingkat Keamanan** | - Sama tingkatnya dengan Web redirect (OAuth 2.0). <br>- Token tersimpan di Web environment (risiko XSS). | - Sama dengan popup, tetapi flow redirect lebih terprediksi. <br>- Risiko XSS tetap ada di sisi Web. | - Keamanan paling kuat karena memanfaatkan Google Play Services & secure storage Android. |
| **Platform yang Direkomendasikan** | - Web Desktop (Chrome, Firefox, Edge) ketika popup tidak diblokir. | - Semua Web platform, terutama Safari iOS, environment enterprise, dan aplikasi publik yang butuh stabilitas tinggi. | - Semua aplikasi Flutter Android yang membutuhkan login Google yang aman dan stabil. |
| **Rekomendasi Implementasi** | Gunakan Popup sebagai default, lalu fallback ke redirect bila error. | Gunakan Redirect sebagai fallback utama atau mode default pada Safari iOS. | Gunakan google_sign_in sebagai metode standar. Pastikan konfigurasi SHA benar. |
| **Referensi Teknis Resmi** | - FlutterFire Auth Overview: https://firebase.flutter.dev/docs/auth/overview/ <br>- GIS Popup Mode: https://developers.google.com/identity/oauth2/web/guides/migration-to-gis | - FlutterFire Web Auth Redirect: https://firebase.flutter.dev/docs/auth/usage/ <br>- GIS Redirect Flow: https://developers.google.com/identity/oauth2/web/guides/migration-to-gis | - Google Sign-In Android: https://developers.google.com/identity/sign-in/android <br>- Flutter google_sign_in plugin: https://pub.dev/packages/google_sign_in |

---

## Kesimpulan Pemilihan Metode

### Untuk Web:
**Strategi Terbaik:** Gunakan **Popup sebagai default**, dengan **Redirect sebagai fallback otomatis**.

**Implementasi:**
```dart
try {
  // Attempt popup
  await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
} catch (error) {
  if (error.toString().contains('popup')) {
    // Fallback to redirect
    await FirebaseAuth.instance.signInWithRedirect(GoogleAuthProvider());
  }
}
```

### Untuk Android:
**Strategi Terbaik:** Gunakan **google_sign_in plugin** dengan konfigurasi SHA yang benar.

**Implementasi:**
```dart
final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
final GoogleSignInAuthentication googleAuth = await googleUser!.authentication;
final credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken
);
await FirebaseAuth.instance.signInWithCredential(credential);
```

---

## Lokasi File Lampiran

### Kode Sumber:
- `lib/main.dart` - Implementasi lengkap Web & Android
- `lib/auth_logger.dart` - Logging system

### Konfigurasi:
- `lib/firebase_options.dart` - Firebase configuration
- `android/app/google-services.json` - Android OAuth config
- `web/index.html` - Web Client ID meta tag

### Dokumentasi:
- `docs/LAPORAN_RISET.md` - Laporan lengkap
- `docs/EXPERIMENT_LOGS.md` - Log testing real
- `docs/FIREBASE_CONFIG.md` - Bukti konfigurasi Firebase

---

**Dibuat:** 2 Desember 2025  
**Versi:** 1.0  
**Status:** Complete

