import 'package:flutter/foundation.dart';

/// Production runtime flags controlled via `--dart-define`.
class AppConfig {
  /// Enables the 42-screen Role & Screen Hub switcher.
  /// Defaults to `true` in debug builds and `false` in production release
  /// builds unless explicitly passed with `--dart-define=DEMO_MODE=true`.
  static const bool _demoDefine = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: kDebugMode,
  );

  static bool get demoMode => _demoDefine;

  /// PayMongo public key (`pk_test_...` or `pk_live_...`) for real PH e-wallet
  /// and QR Ph checkout intents.
  static const String paymongoPublicKey = String.fromEnvironment(
    'PAYMONGO_PUBLIC_KEY',
    defaultValue: '',
  );

  /// Optional Semaphore SMS API key for Philippine 6-digit SMS OTP delivery.
  static const String semaphoreApiKey = String.fromEnvironment(
    'SEMAPHORE_API_KEY',
    defaultValue: '',
  );

  /// Optional deployed Vercel production URL for sharing deep links (`/track/...`).
  static const String publicWebUrl = String.fromEnvironment(
    'PUBLIC_WEB_URL',
    defaultValue: 'https://tide-fold.vercel.app',
  );
}
