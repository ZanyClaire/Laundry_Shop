import 'package:flutter_web_plugins/url_strategy.dart';

/// Enables clean browser path URLs (`/track/TF-4082`, `/kiosk`, `/board`)
/// on Flutter Web instead of `#/` hash URLs so Vercel SPA rewrites work natively.
void configureAppUrlStrategy() {
  usePathUrlStrategy();
}
