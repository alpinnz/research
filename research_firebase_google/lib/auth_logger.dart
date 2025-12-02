import 'package:flutter/foundation.dart';

/// Comprehensive authentication logger for research and debugging purposes
/// Logs all authentication events, errors, and token information
class AuthLogger {
  static const String _prefix = '[AUTH_LOG]';

  // MARK: - Success Logs

  /// Log successful popup authentication on web platform
  static void logWebPopupSuccess({
    required String email,
    required String? idToken,
    required String? accessToken,
    required Map<String, dynamic>? additionalUserInfo,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix WEB POPUP AUTHENTICATION SUCCESS');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Method: signInWithPopup()');
    debugPrint('$_prefix User Email: $email');
    debugPrint('$_prefix ID Token (first 50 chars): ${idToken?.substring(0, idToken.length > 50 ? 50 : idToken.length)}...');
    debugPrint('$_prefix Access Token Available: ${accessToken != null}');
    debugPrint('$_prefix Additional Info: $additionalUserInfo');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log successful redirect authentication on web platform
  static void logWebRedirectSuccess({
    required String email,
    required String? idToken,
    required String? accessToken,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix WEB REDIRECT AUTHENTICATION SUCCESS');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Method: signInWithRedirect() -> getRedirectResult()');
    debugPrint('$_prefix User Email: $email');
    debugPrint('$_prefix ID Token Retrieved: ${idToken != null}');
    debugPrint('$_prefix ID Token (first 50 chars): ${idToken?.substring(0, idToken.length > 50 ? 50 : idToken.length)}...');
    debugPrint('$_prefix Access Token Available: ${accessToken != null}');
    debugPrint('$_prefix Note: Redirect flow completed after page reload');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log successful mobile authentication
  static void logMobileSuccess({
    required String email,
    required String? idToken,
    required String? accessToken,
    required String platform,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix MOBILE AUTHENTICATION SUCCESS ($platform)');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Method: GoogleSignIn.signIn() -> signInWithCredential()');
    debugPrint('$_prefix User Email: $email');
    debugPrint('$_prefix ID Token Available: ${idToken != null}');
    debugPrint('$_prefix Access Token Available: ${accessToken != null}');
    debugPrint('$_prefix ========================================\n');
  }

  // MARK: - Error Logs

  /// Log popup blocked error (Chrome/Browser security)
  static void logPopupBlockedError(dynamic error) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix ERROR: POPUP BLOCKED BY BROWSER');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Error Type: Popup Window Blocked');
    debugPrint('$_prefix Browser Security: Pop-up blocker active');
    debugPrint('$_prefix Error Details: $error');
    debugPrint('$_prefix Fallback: Attempting signInWithRedirect()');
    debugPrint('$_prefix Reference: https://firebase.google.com/docs/auth/web/google-signin');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log Android ApiException 12500 (SHA1/SHA256 configuration error)
  /// This is a common issue reported in the community
  /// Reference: https://github.com/firebase/firebase-android-sdk/issues/664
  static void logAndroidApiException12500(dynamic error) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix ERROR: ANDROID ApiException 12500');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Error Code: 12500 (SIGN_IN_FAILED)');
    debugPrint('$_prefix Platform: Android');
    debugPrint('$_prefix Error Details: $error');
    debugPrint('$_prefix ');
    debugPrint('$_prefix ROOT CAUSE:');
    debugPrint('$_prefix   SHA-1/SHA-256 fingerprint not configured in Firebase Console');
    debugPrint('$_prefix ');
    debugPrint('$_prefix SOLUTION:');
    debugPrint('$_prefix   1. Get SHA-1 fingerprint:');
    debugPrint('$_prefix      keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android');
    debugPrint('$_prefix   2. Add SHA-1 & SHA-256 to Firebase Console:');
    debugPrint('$_prefix      Project Settings > Your App > Add Fingerprint');
    debugPrint('$_prefix   3. Download new google-services.json');
    debugPrint('$_prefix   4. Rebuild app completely (flutter clean && flutter run)');
    debugPrint('$_prefix ');
    debugPrint('$_prefix References:');
    debugPrint('$_prefix   - https://github.com/firebase/firebase-android-sdk/issues/664');
    debugPrint('$_prefix   - https://developers.google.com/android/guides/client-auth');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log iOS error (similar configuration issues)
  static void logIOSConfigurationError(dynamic error) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix ERROR: iOS CONFIGURATION ERROR');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Platform: iOS');
    debugPrint('$_prefix Error Details: $error');
    debugPrint('$_prefix ');
    debugPrint('$_prefix COMMON CAUSES:');
    debugPrint('$_prefix   - GoogleService-Info.plist not added to Xcode project');
    debugPrint('$_prefix   - Bundle ID mismatch');
    debugPrint('$_prefix   - URL scheme not configured');
    debugPrint('$_prefix ');
    debugPrint('$_prefix SOLUTION:');
    debugPrint('$_prefix   1. Verify GoogleService-Info.plist in ios/Runner/');
    debugPrint('$_prefix   2. Check Bundle ID in Xcode matches Firebase');
    debugPrint('$_prefix   3. Ensure URL schemes configured in Info.plist');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log CORS error when sending ID token to backend
  static void logCORSError({
    required String backendUrl,
    required dynamic error,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix ERROR: CORS POLICY VIOLATION');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Backend URL: $backendUrl');
    debugPrint('$_prefix Error Type: Cross-Origin Request Blocked');
    debugPrint('$_prefix Error Details: $error');
    debugPrint('$_prefix ');
    debugPrint('$_prefix EXPLANATION:');
    debugPrint('$_prefix   Browser blocks request due to missing CORS headers');
    debugPrint('$_prefix   from backend server');
    debugPrint('$_prefix ');
    debugPrint('$_prefix BACKEND SOLUTION (Node.js/Express example):');
    debugPrint('$_prefix   app.use(cors({');
    debugPrint('$_prefix     origin: ["http://localhost:5000", "https://yourdomain.com"],');
    debugPrint('$_prefix     credentials: true');
    debugPrint('$_prefix   }));');
    debugPrint('$_prefix ');
    debugPrint('$_prefix Required Response Headers:');
    debugPrint('$_prefix   - Access-Control-Allow-Origin: <your-domain>');
    debugPrint('$_prefix   - Access-Control-Allow-Methods: POST, GET, OPTIONS');
    debugPrint('$_prefix   - Access-Control-Allow-Headers: Content-Type, Authorization');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log ID token verification attempt to backend
  static void logTokenVerificationAttempt({
    required String backendUrl,
    required String tokenPreview,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix TOKEN VERIFICATION: Sending to Backend');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Backend Endpoint: $backendUrl');
    debugPrint('$_prefix ID Token (first 50 chars): $tokenPreview...');
    debugPrint('$_prefix Method: POST with Authorization Bearer header');
    debugPrint('$_prefix ');
    debugPrint('$_prefix Backend should verify using Firebase Admin SDK:');
    debugPrint('$_prefix   const decodedToken = await admin.auth().verifyIdToken(idToken);');
    debugPrint('$_prefix ');
    debugPrint('$_prefix Reference:');
    debugPrint('$_prefix   https://firebase.google.com/docs/auth/admin/verify-id-tokens');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log successful token verification response from backend
  static void logTokenVerificationSuccess({
    required Map<String, dynamic> decodedToken,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix TOKEN VERIFICATION SUCCESS');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Backend verified token successfully');
    debugPrint('$_prefix Decoded Token Claims:');
    debugPrint('$_prefix   - UID: ${decodedToken['uid']}');
    debugPrint('$_prefix   - Email: ${decodedToken['email']}');
    debugPrint('$_prefix   - Email Verified: ${decodedToken['email_verified']}');
    debugPrint('$_prefix   - Provider: ${decodedToken['firebase']?['sign_in_provider']}');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log generic authentication error
  static void logAuthError({
    required String method,
    required dynamic error,
    String? additionalContext,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix AUTHENTICATION ERROR');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Method: $method');
    debugPrint('$_prefix Error: $error');
    if (additionalContext != null) {
      debugPrint('$_prefix Context: $additionalContext');
    }
    debugPrint('$_prefix ========================================\n');
  }

  /// Log client ID configuration info (for debugging web issues)
  static void logWebClientIdInfo({
    required String? metaTagClientId,
    required String? manifestClientId,
    required bool isConfigured,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix WEB CLIENT ID CONFIGURATION');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix Meta Tag Client ID: ${metaTagClientId ?? "NOT FOUND"}');
    debugPrint('$_prefix Manifest Client ID: ${manifestClientId ?? "NOT FOUND"}');
    debugPrint('$_prefix Configuration Valid: $isConfigured');
    debugPrint('$_prefix ');
    if (!isConfigured) {
      debugPrint('$_prefix ERROR: Client ID not properly configured!');
      debugPrint('$_prefix ');
      debugPrint('$_prefix Required in web/index.html:');
      debugPrint('$_prefix   <meta name="google-signin-client_id" content="YOUR_WEB_CLIENT_ID">');
      debugPrint('$_prefix ');
      debugPrint('$_prefix Get Web Client ID from:');
      debugPrint('$_prefix   Google Cloud Console > APIs & Services > Credentials');
    }
    debugPrint('$_prefix ========================================\n');
  }

  /// Log authentication state change
  static void logAuthStateChange({
    required bool isSignedIn,
    String? userEmail,
  }) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix AUTH STATE CHANGE');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix New State: ${isSignedIn ? "SIGNED IN" : "SIGNED OUT"}');
    if (userEmail != null) {
      debugPrint('$_prefix User: $userEmail');
    }
    debugPrint('$_prefix Stream: FirebaseAuth.instance.authStateChanges()');
    debugPrint('$_prefix ========================================\n');
  }

  /// Log sign out event
  static void logSignOut({required String userEmail}) {
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix USER SIGN OUT');
    debugPrint('$_prefix ========================================');
    debugPrint('$_prefix Timestamp: ${DateTime.now().toIso8601String()}');
    debugPrint('$_prefix User: $userEmail');
    debugPrint('$_prefix Actions: GoogleSignIn.signOut() + FirebaseAuth.signOut()');
    debugPrint('$_prefix ========================================\n');
  }
}

