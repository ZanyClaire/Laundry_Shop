# Tide & Fold — Laundry Shop (Flutter)

Unified cross-platform **Flutter** app (**Android, iOS, and Web**) implementing all **42 Stitch UI screens**, **Dual-Mode Modernism** theme, **offline-first persistence**, **real QR Ph & Bag Tag rendering**, **interactive delivery/route maps**, **camera photo capture**, **multi-provider backend support (REST API, Supabase, Firebase)**, and **automated Android APK & Web CI/CD**.

## Project Layout

- `stitch_laundry_shop/` — Original imported Stitch archive (42 HTML screens + `tide_fold_design_system.md`)
- `index.html` — Interactive HTML explorer for comparing the original 42 Stitch screens
- `lib/theme/tide_fold_theme.dart` — Full Light (`#F0F8FF` Ice Blue / `#005D90` Ocean Blue / `#FF6B6B` Bright Coral) & Dark (`#031427` Deep Ocean / `#94CCFF`) tokens + `Alata`, `Instrument Sans`, and `Source Code Pro`
- `lib/services/` — Offline-first `LocalStorageService` (`SharedPreferences`), `BackendConfig`, and `BackendService` (Local / REST API / Supabase / Firebase)
- `lib/widgets/tf_qr_and_map.dart` — Real ISO/IEC 18004 QR renderer (`package:qr`), interactive pin-drop & route map (`TfInteractiveMap`), and camera/gallery capture (`image_picker`)
- `lib/widgets/tf_backend_sheet.dart` — Runtime Backend & Cloud Sync modal accessible from Profile & Settings and Staff/Owner Settings
- `lib/screens/` — All 42 screens grouped by role:
  - `auth/` (5), `customer_booking/` (11), `customer_account/` (6), `driver/` (11), `staff_kiosk/` (4), `owner_web/` (5)
- `backend/`:
  - `backend/server.js` — Ready-to-run zero-dependency Node.js REST API (`node backend/server.js`)
  - `backend/supabase_schema.sql` — Supabase Postgres tables + Row Level Security (RLS)
  - `backend/firestore.rules` — Firebase Cloud Firestore role-based security rules
- `.github/workflows/flutter_ci.yml` — GitHub Actions CI building Web & Android Release APK on every push

## Running Locally

```bash
flutter pub get
flutter run -d edge --web-port 45180   # Web (custom port avoids 8080 conflicts)
flutter run -d chrome --web-port 45180
flutter run -d android                 # Android device / emulator
flutter run -d ios                     # iOS Simulator / device
```

## Connecting a Real Backend

You can switch providers at runtime under **Profile & Settings → Backend & Cloud Sync** (or **Staff/Owner Settings → Backend & Cloud Sync**), or pass compile-time defines:

### Option A: Included Node.js REST API
```bash
node backend/server.js
flutter run -d chrome --web-port 45180 \
  --dart-define=BACKEND_MODE=rest \
  --dart-define=REST_BASE_URL=http://localhost:45190
```

### Option B: Supabase (Postgres + Auth)
1. Run `backend/supabase_schema.sql` in your Supabase SQL Editor.
2. Launch Flutter:
```bash
flutter run -d chrome --web-port 45180 \
  --dart-define=BACKEND_MODE=supabase \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### Option C: Firebase (Auth + Cloud Firestore)
1. Deploy `backend/firestore.rules` to your Firebase project.
2. Launch Flutter:
```bash
flutter run -d chrome --web-port 45180 \
  --dart-define=BACKEND_MODE=firebase \
  --dart-define=FIREBASE_PROJECT_ID=YOUR_PROJECT_ID \
  --dart-define=FIREBASE_API_KEY=YOUR_WEB_API_KEY
```

## Build & Verify

```bash
flutter analyze
flutter test
flutter build web --release
flutter build apk --release   # outputs build/app/outputs/flutter-apk/app-release.apk
```
