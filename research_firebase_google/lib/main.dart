import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_logger.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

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

class AuthWidget extends StatelessWidget {
  const AuthWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Display loading indicator while establishing auth state connection
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        // Log auth state change
        AuthLogger.logAuthStateChange(
          isSignedIn: snapshot.hasData && snapshot.data != null,
          userEmail: snapshot.data?.email,
        );

        // User authenticated: display profile with logout functionality
        if (snapshot.hasData && snapshot.data != null) {
          return UserProfile(user: snapshot.data!);
        }

        // User not authenticated: display login button
        return const LoginButton();
      },
    );
  }
}

class UserProfile extends StatelessWidget {
  final User user;

  const UserProfile({super.key, required this.user});

  Future<void> signOut() async {
    try {
      // Log sign out event
      AuthLogger.logSignOut(userEmail: user.email ?? 'unknown');

      final GoogleSignIn googleSignIn = GoogleSignIn();

      // Revoke Google OAuth tokens and clear cached credentials
      await googleSignIn.signOut();

      // Clear Firebase Auth session and invalidate user token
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
        // Profile photo
        if (user.photoURL != null)
          CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(user.photoURL!),
          ),
        const SizedBox(height: 16),

        // Welcome text
        Text(
          'Welcome!',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),

        // Display name
        Text(
          user.displayName ?? 'User',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),

        // Email
        Text(
          user.email ?? '',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),

        // Logout button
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

class LoginButton extends StatefulWidget {
  const LoginButton({super.key});

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool isLoading = false;

  // Initialize GoogleSignIn with required OAuth 2.0 scopes for user profile and email access
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile'
    ]
  );

  @override
  void initState() {
    super.initState();
    // Check for redirect result on web platform
    if (kIsWeb) {
      _checkRedirectResult();
    }
  }

  /// Check for redirect authentication result after page reload
  Future<void> _checkRedirectResult() async {
    try {
      final auth = FirebaseAuth.instance;
      final result = await auth.getRedirectResult();

      if (result.user != null) {
        // Get ID token from redirect result
        final idToken = await result.user?.getIdToken();
        final accessToken = result.credential?.accessToken;

        // Log successful redirect authentication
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

  Future<void> signInWithGoogle() async {
    try {
      setState(() => isLoading = true);

      final auth = FirebaseAuth.instance;

      // Web Platform: Using Firebase Auth Web SDK with popup or redirect flow
      if (kIsWeb) {
        debugPrint("Platform: Web");

        final provider = GoogleAuthProvider();

        try {
          // Attempt popup authentication (preferred method for better UX)
          debugPrint("Attempting signInWithPopup...");
          UserCredential userCredential = await auth.signInWithPopup(provider);

          // Get ID token for backend verification
          final idToken = await userCredential.user?.getIdToken();
          final accessToken = userCredential.credential?.accessToken;

          // Log successful popup authentication
          AuthLogger.logWebPopupSuccess(
            email: userCredential.user?.email ?? 'unknown',
            idToken: idToken,
            accessToken: accessToken,
            additionalUserInfo: userCredential.additionalUserInfo?.profile,
          );

          return;
        } catch (error) {
          // Check if error is popup blocked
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

          // Fallback to redirect authentication if popup is blocked or fails
          debugPrint("Falling back to signInWithRedirect...");
          await auth.signInWithRedirect(provider);
          return;
        }
      }
      // Mobile Platform (Android/iOS): Using google_sign_in package with OAuth 2.0 flow
      else {
        debugPrint("Platform: Mobile (Android/iOS)");

        // Initiate Google Sign-In flow and get user account
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          debugPrint("Authentication cancelled by user");
          return;
        }

        // Obtain authentication tokens from Google Sign-In
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // Create Firebase credential from Google tokens
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken
        );

        // Sign in to Firebase with Google credential
        UserCredential userCredential = await auth.signInWithCredential(credential);

        // Get ID token for backend verification
        final idToken = await userCredential.user?.getIdToken();

        // Log successful mobile authentication
        AuthLogger.logMobileSuccess(
          email: userCredential.user?.email ?? 'unknown',
          idToken: idToken,
          accessToken: googleAuth.accessToken,
          platform: 'Android/iOS',
        );

        return;
      }
    } catch (e) {
      // Check for Android ApiException 12500
      final errorString = e.toString();
      if (errorString.contains('12500') || errorString.contains('ApiException')) {
        AuthLogger.logAndroidApiException12500(e);
      } else if (errorString.contains('ios') || errorString.contains('Invalid client ID')) {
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
    return isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: signInWithGoogle, child: const Text("Login with Google"));
  }
}
