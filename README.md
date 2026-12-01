# Tide & Fold — Laundry Shop (Production Flutter Platform)

Production-ready cross-platform **Flutter** app (**Android, iOS, and Web/PWA**) implementing all **42 Stitch UI screens**, custom-generated **Tide & Fold** app branding across all platforms, **`go_router`** deep links & Role-Based Access Control (RBAC), **real OpenStreetMap (`flutter_map`)**, **scannable ISO QR Ph & Bag-Tag codes**, **ESC/POS thermal label printing**, **PayMongo/Xendit PH payment integration**, **camera photo capture**, **multi-provider backend sync (Local / REST / Supabase / Firebase)**, **Android release keystore signing**, and **1-click Vercel deployment**.

## Deploy to Vercel (3 Ways)

### 1. Automatic GitHub → Vercel (Zero Manual Config)
`vercel.json`, `scripts/vercel_install.sh`, and `scripts/vercel_build.sh` are already configured!
1. Open [vercel.com/new](https://vercel.com/new) and import **`ZanyClaire/Laundry_Shop`**.
2. *(Optional)* Add Environment Variables (`BACKEND_MODE`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `PAYMONGO_PUBLIC_KEY`, `DEMO_MODE=false`).
3. Click **Deploy** — Vercel installs Flutter, compiles `build/web`, configures SPA deep-link rewrites, and publishes your live URL automatically.

### 2. One-Command Local Deploy to Vercel
```bash
# Windows PowerShell
.\scripts\deploy_vercel.ps1

# macOS / Linux
./scripts/deploy_vercel.sh
```

### 3. Automated GitHub Actions → Vercel
Add `VERCEL_TOKEN`, `VERCEL_ORG_ID`, and `VERCEL_PROJECT_ID` to **GitHub Repo Settings → Secrets → Actions** and `.github/workflows/deploy_vercel.yml` will auto-deploy every push to `main`.

## Production Security & Deep Links

- **Production Role Guard:** Defaults to strict RBAC in release builds (`--dart-define=DEMO_MODE=false`) — hides the demo Role Hub switcher (`⊞`), redirects unauthenticated users to `/sign-in`, and blocks Floor Staff from Owner routes (`/owner/revenue-ops`, `/owner/monitor`). Toggle live during development inside **Profile & Settings → Backend & Cloud Sync**.
- **Shareable Deep Links (`go_router`):** `/track/TF-4082`, `/kiosk`, `/board`, `/download`, plus all 42 role routes.

## Custom Branding & Android Release Signing

- Master icon: `assets/branding/tide_fold_icon.png` (installed across all Android `mipmap-*`, iOS `AppIcon.appiconset` + `LaunchImage`, and Web/PWA icons + branded splash screen).
- Android Play Store signing: Copy `android/key.properties.example` to `android/key.properties` and point to your `.jks` keystore (`*.jks` and `android/key.properties` are gitignored).

## Local Development & Verification

```bash
flutter pub get
flutter run -d edge --web-port 45180   # Web (custom port avoids 8080 conflicts)
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```

## Backends Included (`backend/`)

- `backend/server.js` — Zero-dependency Node.js REST API (`/api/health`, `/api/auth/signin`, `/api/otp/send`, `/api/orders`, `/api/webhooks/payment`, `/api/state`)
- `backend/supabase_schema.sql` — Supabase Postgres schema + Row Level Security
- `backend/firestore.rules` — Firebase Firestore role-based security rules
