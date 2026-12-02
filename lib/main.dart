import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'utils/url_strategy_stub.dart'
    if (dart.library.js_interop) 'utils/url_strategy_web.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureAppUrlStrategy();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  runApp(const TideFoldApp());
}
