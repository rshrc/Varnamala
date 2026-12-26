// Dart imports:
import 'dart:async';
import 'dart:math' as math;

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Project imports:
import 'package:words625/core/logger.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/service/language_preference_service.dart';
import 'package:words625/service/locator.dart';

enum AuthState { loading, authenticated, unauthenticated }

class GetStartedButton extends StatefulWidget {
  final String label;
  final double? width;

  const GetStartedButton({
    Key? key,
    this.label = 'CONTINUE WITH GOOGLE',
    this.width,
  }) : super(key: key);

  @override
  State<GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<GetStartedButton> {
  // Load the Google SDK once, only when sign-in is actually on screen.
  static final _googleReady = GoogleSignIn.instance.initialize();
  bool _ready = false;
  bool _failed = false;
  AuthState _authState = AuthState.unauthenticated;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // The web signs in through Firebase's popup and needs nothing from
    // Google's script, which is a large download besides.
    if (kIsWeb) {
      _ready = true;
      return;
    }
    try {
      await _googleReady;
    } catch (error) {
      debugPrint('Google sign-in unavailable: $error');
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    setState(() => _ready = true);
    // Listen to authentication events (works for both web and mobile).
    // On web, Google's renderButton triggers events on this stream.
    _authSubscription = GoogleSignIn.instance.authenticationEvents.listen(
      _handleAuthenticationEvent,
    )..onError(_handleAuthenticationError);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _updateAuthState(AuthState authState) {
    if (mounted) {
      setState(() {
        _authState = authState;
      });
    }
  }

  Future<void> _handleAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    switch (event) {
      case GoogleSignInAuthenticationEventSignIn(:final user):
        await _processSignIn(user);
      case GoogleSignInAuthenticationEventSignOut():
        _updateAuthState(AuthState.unauthenticated);
    }
  }

  void _handleAuthenticationError(Object error) {
    if (error is GoogleSignInException) {
      logger.w('Google Sign In failed: ${error.code}');
    } else {
      logger.e('Google Sign In Error: $error');
    }
    _updateAuthState(AuthState.unauthenticated);
  }

  /// Processes a successful Google sign-in and creates Firebase credential.
  Future<void> _processSignIn(GoogleSignInAccount googleUser) async {
    try {
      _updateAuthState(AuthState.loading);

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      await _finishSignIn(userCredential.user);
    } catch (e, stackTrace) {
      logger.e('Firebase Sign In Error: $e');
      logger.e('Stack Trace: $stackTrace');
      _updateAuthState(AuthState.unauthenticated);
    }
  }

  /// On the web: Google's account chooser in a popup, run by Firebase.
  ///
  /// Not Google's own rendered button: that is an iframe Google sizes for
  /// itself, and its signed-in "Sign in as ..." form came out cut off.
  Future<void> _signInWithPopup() async {
    _updateAuthState(AuthState.loading);
    try {
      final userCredential = await FirebaseAuth.instance.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
      await _finishSignIn(userCredential.user);
    } on FirebaseAuthException catch (e) {
      _updateAuthState(AuthState.unauthenticated);
      const dismissed = {'popup-closed-by-user', 'cancelled-popup-request'};
      if (dismissed.contains(e.code)) return;
      logger.w('Google sign-in popup failed: ${e.code}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'popup-blocked'
                ? 'Your browser blocked the sign-in window. Allow pop-ups '
                      'for this site and try again.'
                : 'Could not sign in. Please try again.',
          ),
        ),
      );
    } catch (e, stackTrace) {
      logger.e('Google sign-in popup error: $e');
      logger.e('Stack Trace: $stackTrace');
      _updateAuthState(AuthState.unauthenticated);
    }
  }

  /// Signed in to Firebase: set the account up and go on to the app.
  Future<void> _finishSignIn(User? firebaseUser) async {
    try {
      if (firebaseUser != null) {
        await getIt<AppPrefs>().setFirebaseUser(firebaseUser);
        await _initializeUserDocument(firebaseUser);
        final selection = await LanguagePreferenceService(getIt<AppPrefs>())
            .restoreForUser(firebaseUser.uid);

        if (mounted) {
          if (selection == null) {
            context.router.pushAndPopUntil(
              const LangChoiceRoute(),
              predicate: (route) => false,
            );
          } else {
            context.router.pushAndPopUntil(
              const HomeRoute(),
              predicate: (route) => false,
            );
          }
        }
      } else {
        logger.w('Firebase user is null after Google Sign In');
        _updateAuthState(AuthState.unauthenticated);
      }
    } catch (e, stackTrace) {
      logger.e('Firebase Sign In Error: $e');
      logger.e('Stack Trace: $stackTrace');
      _updateAuthState(AuthState.unauthenticated);
    }
  }

  /// On a phone: Google's native sign-in sheet.
  Future<void> _handleGoogleLogin() async {
    try {
      _updateAuthState(AuthState.loading);
      // authenticate() triggers an authenticationEvents stream event,
      // which is handled by _handleAuthenticationEvent above.
      await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      logger.w('Google Sign In cancelled or failed: ${e.code}');
      _updateAuthState(AuthState.unauthenticated);
    } catch (e, stackTrace) {
      logger.e('Google Sign In Error: $e');
      logger.e('Google Sign In Stack Trace: $stackTrace');
      _updateAuthState(AuthState.unauthenticated);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Text(
        'Google sign-in unavailable. Check your connection and reload.',
      );
    }
    if (!_ready) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (!kIsWeb && !GoogleSignIn.instance.supportsAuthenticate()) {
      return const Text('Sign in is not supported on this platform');
    }

    // Secondary to "Try a lesson" above it, and Google's mark says whose
    // account it asks for. The same button on the web and on a phone.
    return SizedBox(
      // Wide on a phone, but never wider than the sign-in column it sits in.
      width:
          widget.width ??
          math.min(MediaQuery.sizeOf(context).width * 0.9, ContentWidth.column),
      child: _authState == AuthState.loading
          ? const OutlinedButton(
              onPressed: null,
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            )
          : OutlinedButton.icon(
              onPressed: kIsWeb ? _signInWithPopup : _handleGoogleLogin,
              icon: Image.asset(
                'assets/icons/google-icon.png',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
              label: Text(widget.label),
            ),
    );
  }

  Future<void> _initializeUserDocument(User firebaseUser) async {
    final userDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser.uid);

    try {
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          'name': firebaseUser.displayName ?? 'Anonymous',
          'profileImage': firebaseUser.photoURL ?? 'default_image_url', // You can replace 'default_image_url' with any placeholder
          'streak': 0,
          'score': 0,
          'gems': 0,
          'hearts': 5,
          'heartsRefillAt': null,
          'streakFreezes': 0,
          'streakFreezeActive': false,
          'league': 'bronze',
          'leagueXp': 0,
          'leagueJoinedAt': FieldValue.serverTimestamp(),
          'achievements': <String>[],
          'dailyXpGoal': 50,
          'dailyXpEarned': 0,
          'lastDailyReset': DateTime.now().toIso8601String(),
          'lessonsCompleted': 0,
          'perfectLessons': 0,
          'streakWasBroken': false,
          'streakRepairRequired': false,
          'streakRepairProgress': 0,
          'streakRepairTarget': 100,
          'streakBeforeBreak': 0,
          'followRewardClaimed': false,
          'validatedShareCount': 0,
          'claimedShareCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        logger.i(
          "User document created with initial values for userId: ${firebaseUser.uid}",
        );
      } else {
        logger.i(
          "User document already exists for userId: ${firebaseUser.uid}",
        );
      }
    } catch (e) {
      logger.e("Error initializing user document: $e");
    }
  }
}
