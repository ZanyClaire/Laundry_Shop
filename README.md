# Tide & Fold — Laundry Shop (Flutter)

Unified cross-platform **Flutter** app (**Android, iOS, and Web**) implementing all **42 Stitch UI screens** and the **Tide & Fold Dual-Mode Modernism** design system.

## Included Assets & Structure

- `stitch_laundry_shop/` — Original imported Stitch archive (42 HTML screen specs + `tide_fold_design_system.md`)
- `index.html` — Interactive HTML explorer for comparing the original 42 Stitch screens
- `lib/theme/tide_fold_theme.dart` — Full Light (`#F0F8FF` Ice Blue / `#005D90` Ocean Blue / `#FF6B6B` Bright Coral) & Dark (`#031427` Deep Ocean / `#94CCFF`) tokens + `Alata`, `Instrument Sans`, and `Source Code Pro` typography
- `lib/state/app_state.dart` — Unified reactive state synchronizing booking cart, garment care notes, saved addresses, chats, driver approvals, intake queues, machines, and owner pricing across roles
- `lib/screens/` — All 42 screens grouped by role:
  - `auth/` (5): Launch Walkthrough, Sign In, Create Account, OTP Verification, Forgot Password
  - `customer_booking/` (11): Home Quick Order, Service Pricing, Pickup Scheduler, Garment Care Notes, Checkout, E-Wallet Confirmation, Active Order Tracker, Order History, Weekly Plan, Rating & Tip, Promos & Referrals
  - `customer_account/` (6): Profile & Settings, Edit Profile, Saved Addresses & Pin, Customer Bank Setup, Driver–Customer Chat, Customer Service Chat & Call
  - `driver/` (11): Driver Sign In (with approval gate), Onboarding, Dispatch Route, Scan Bag, Driver Chat View, Dispatch Support & Incident, Earnings, Shift Summary, Driver Profile, Edit Driver Profile, Driver Bank Setup
  - `staff_kiosk/` (4): Staff Sign In, Staff Intake Queue, In-Store Self-Service Kiosk, Live Washer & Dryer Board
  - `owner_web/` (5): Web & App Download, Owner Sign In, Revenue & Ops Summary, Driver & Customer Monitor, Staff & Owner Account Settings

## Running the App

```bash
flutter pub get
flutter run -d chrome      # Web
flutter run -d android     # Android
flutter run -d ios         # iOS
```

## Testing & Verification

```bash
flutter analyze
flutter test
flutter build web
```

Use the **Apps / Role Hub** icon (`⊞`) in any screen's header bar to switch between roles (**Customer, Driver, Shop Staff, In-Store Kiosk, Shop Owner, Public Web**) or jump directly to any of the 42 screens, and tap the **Moon/Sun** icon to toggle Light/Dark mode live.
