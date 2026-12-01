import 'package:material_ui/material_ui.dart';

enum AppRole {
  customer('Customer', Icons.local_laundry_service_rounded),
  driver('Driver', Icons.local_shipping_rounded),
  staff('Shop Staff', Icons.storefront_rounded),
  kiosk('In-Store Kiosk', Icons.point_of_sale_rounded),
  owner('Shop Owner', Icons.analytics_rounded),
  web('Public Web', Icons.language_rounded);

  const AppRole(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ScreenMeta {
  const ScreenMeta({
    required this.route,
    required this.stitchId,
    required this.title,
    required this.group,
    required this.role,
    required this.icon,
    this.isWideLayout = false,
  });

  final String route;
  final String stitchId;
  final String title;
  final String group;
  final AppRole role;
  final IconData icon;
  final bool isWideLayout;
}

class AppRoutes {
  // Auth & Onboarding (5)
  static const appLaunchIntro = '/intro';
  static const signIn = '/sign-in';
  static const createAccount = '/create-account';
  static const otpVerification = '/otp-verification';
  static const forgotPassword = '/forgot-password';

  // Customer — Booking & Orders (11)
  static const homeQuickOrder = '/customer/home';
  static const servicePricing = '/customer/services';
  static const pickupDeliveryScheduler = '/customer/schedule';
  static const garmentCareStainNotes = '/customer/garment-care';
  static const checkoutPayment = '/customer/checkout';
  static const eWalletConfirmation = '/customer/ewallet-confirm';
  static const activeOrderTracker = '/customer/tracker';
  static const orderHistoryRebook = '/customer/history';
  static const recurringWeeklyPlan = '/customer/weekly-plan';
  static const orderRatingDriverTip = '/customer/rate-tip';
  static const promoVouchersReferrals = '/customer/promos';

  // Customer — Account & Support (6)
  static const profileAccountSettings = '/customer/profile';
  static const editCustomerProfile = '/customer/profile/edit';
  static const savedAddressesPin = '/customer/addresses';
  static const customerBankSetup = '/customer/bank-setup';
  static const driverCustomerChat = '/customer/driver-chat';
  static const customerServiceChatCall = '/customer/support';

  // Driver App (11)
  static const driverSignIn = '/driver/sign-in';
  static const driverRegistration = '/driver/onboarding';
  static const driverDispatchRoute = '/driver/route';
  static const driverScanBag = '/driver/scan-bag';
  static const driverChatDriverView = '/driver/chat';
  static const driverIncidentSupport = '/driver/incident';
  static const driverEarnings = '/driver/earnings';
  static const driverShiftSummary = '/driver/shift-summary';
  static const driverProfileAbout = '/driver/profile';
  static const editDriverProfile = '/driver/profile/edit';
  static const driverBankSetup = '/driver/bank-setup';

  // Shop Staff & In-Store (4)
  static const shopStaffSignIn = '/staff/sign-in';
  static const shopStaffIntakeQueue = '/staff/intake-queue';
  static const inStoreKiosk = '/kiosk/self-service';
  static const liveWasherDryerBoard = '/staff/machine-board';

  // Shop Owner & Web (5)
  static const webAppDownload = '/web/download';
  static const shopOwnerSignIn = '/owner/sign-in';
  static const shopOwnerRevenueOps = '/owner/revenue-ops';
  static const ownerDriverCustomerMonitor = '/owner/monitor';
  static const staffOwnerSettings = '/owner/settings';

  static String defaultRouteForRole(AppRole role) {
    switch (role) {
      case AppRole.customer:
        return homeQuickOrder;
      case AppRole.driver:
        return driverDispatchRoute;
      case AppRole.staff:
        return shopStaffIntakeQueue;
      case AppRole.kiosk:
        return inStoreKiosk;
      case AppRole.owner:
        return shopOwnerRevenueOps;
      case AppRole.web:
        return webAppDownload;
    }
  }

  /// Complete registry of all 42 Stitch screens mapped to Flutter routes.
  static const List<ScreenMeta> allScreens = [
    // Auth & Onboarding (5)
    ScreenMeta(
      route: appLaunchIntro,
      stitchId: 'app_launch_intro_walkthrough',
      title: 'App Launch & Intro',
      group: 'Auth & Onboarding',
      role: AppRole.customer,
      icon: Icons.waving_hand_rounded,
    ),
    ScreenMeta(
      route: signIn,
      stitchId: 'sign_in',
      title: 'Sign In',
      group: 'Auth & Onboarding',
      role: AppRole.customer,
      icon: Icons.login_rounded,
    ),
    ScreenMeta(
      route: createAccount,
      stitchId: 'create_account',
      title: 'Create Account',
      group: 'Auth & Onboarding',
      role: AppRole.customer,
      icon: Icons.person_add_alt_1_rounded,
    ),
    ScreenMeta(
      route: otpVerification,
      stitchId: 'otp_verification',
      title: 'OTP Verification',
      group: 'Auth & Onboarding',
      role: AppRole.customer,
      icon: Icons.verified_user_rounded,
    ),
    ScreenMeta(
      route: forgotPassword,
      stitchId: 'forgot_password_email_reset',
      title: 'Forgot Password & Reset',
      group: 'Auth & Onboarding',
      role: AppRole.customer,
      icon: Icons.lock_reset_rounded,
    ),

    // Customer — Booking & Orders (11)
    ScreenMeta(
      route: homeQuickOrder,
      stitchId: 'home_quick_order_booking',
      title: 'Home & Quick Order Booking',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.home_rounded,
    ),
    ScreenMeta(
      route: servicePricing,
      stitchId: 'service_pricing_selector',
      title: 'Service & Pricing Selector',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.local_laundry_service_rounded,
    ),
    ScreenMeta(
      route: pickupDeliveryScheduler,
      stitchId: 'pickup_delivery_scheduler',
      title: 'Pickup & Delivery Scheduler',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.schedule_rounded,
    ),
    ScreenMeta(
      route: garmentCareStainNotes,
      stitchId: 'garment_care_stain_notes',
      title: 'Garment Care & Stain Notes',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.dry_cleaning_rounded,
    ),
    ScreenMeta(
      route: checkoutPayment,
      stitchId: 'checkout_payment',
      title: 'Checkout & Payment',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.shopping_bag_rounded,
    ),
    ScreenMeta(
      route: eWalletConfirmation,
      stitchId: 'e_wallet_payment_confirmation',
      title: 'E-Wallet Payment Confirmation',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.account_balance_wallet_rounded,
    ),
    ScreenMeta(
      route: activeOrderTracker,
      stitchId: 'active_order_tracker',
      title: 'Active Order Tracker',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.track_changes_rounded,
    ),
    ScreenMeta(
      route: orderHistoryRebook,
      stitchId: 'order_history_quick_rebook',
      title: 'Order History & Quick Rebook',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.history_rounded,
    ),
    ScreenMeta(
      route: recurringWeeklyPlan,
      stitchId: 'recurring_weekly_plan',
      title: 'Recurring Weekly Plan',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.event_repeat_rounded,
    ),
    ScreenMeta(
      route: orderRatingDriverTip,
      stitchId: 'order_rating_driver_tip',
      title: 'Order Rating & Driver Tip',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.star_rate_rounded,
    ),
    ScreenMeta(
      route: promoVouchersReferrals,
      stitchId: 'promo_vouchers_referrals',
      title: 'Promo Vouchers & Referrals',
      group: 'Customer Booking',
      role: AppRole.customer,
      icon: Icons.local_offer_rounded,
    ),

    // Customer — Account & Support (6)
    ScreenMeta(
      route: profileAccountSettings,
      stitchId: 'profile_account_settings',
      title: 'Profile & Account Settings',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.person_rounded,
    ),
    ScreenMeta(
      route: editCustomerProfile,
      stitchId: 'edit_customer_profile',
      title: 'Edit Customer Profile',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.edit_rounded,
    ),
    ScreenMeta(
      route: savedAddressesPin,
      stitchId: 'saved_addresses_delivery_pin',
      title: 'Saved Addresses & Delivery Pin',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.location_on_rounded,
    ),
    ScreenMeta(
      route: customerBankSetup,
      stitchId: 'customer_bank_account_setup',
      title: 'Customer Bank Account Setup',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.account_balance_rounded,
    ),
    ScreenMeta(
      route: driverCustomerChat,
      stitchId: 'driver_customer_chat',
      title: 'Driver–Customer Chat',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.chat_bubble_rounded,
    ),
    ScreenMeta(
      route: customerServiceChatCall,
      stitchId: 'customer_service_chat_call',
      title: 'Customer Service — Chat & Call',
      group: 'Customer Account',
      role: AppRole.customer,
      icon: Icons.support_agent_rounded,
    ),

    // Driver App (11)
    ScreenMeta(
      route: driverSignIn,
      stitchId: 'driver_sign_in',
      title: 'Driver Sign In',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.badge_rounded,
    ),
    ScreenMeta(
      route: driverRegistration,
      stitchId: 'driver_registration_onboarding',
      title: 'Driver Registration & Onboarding',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.how_to_reg_rounded,
    ),
    ScreenMeta(
      route: driverDispatchRoute,
      stitchId: 'driver_dispatch_route',
      title: 'Driver Dispatch & Route',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.route_rounded,
    ),
    ScreenMeta(
      route: driverScanBag,
      stitchId: 'driver_scan_bag',
      title: 'Driver Scan Bag',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.qr_code_scanner_rounded,
    ),
    ScreenMeta(
      route: driverChatDriverView,
      stitchId: 'driver_customer_chat_driver_view',
      title: 'Driver–Customer Chat (Driver View)',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.forum_rounded,
    ),
    ScreenMeta(
      route: driverIncidentSupport,
      stitchId: 'driver_dispatch_support_incident',
      title: 'Driver Dispatch Support & Incident',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.report_problem_rounded,
    ),
    ScreenMeta(
      route: driverEarnings,
      stitchId: 'driver_earnings',
      title: 'Driver Earnings',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.payments_rounded,
    ),
    ScreenMeta(
      route: driverShiftSummary,
      stitchId: 'driver_shift_summary',
      title: 'Driver Shift Summary',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.summarize_rounded,
    ),
    ScreenMeta(
      route: driverProfileAbout,
      stitchId: 'driver_profile_about',
      title: 'Driver Profile & About',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.account_circle_rounded,
    ),
    ScreenMeta(
      route: editDriverProfile,
      stitchId: 'edit_driver_profile',
      title: 'Edit Driver Profile',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.manage_accounts_rounded,
    ),
    ScreenMeta(
      route: driverBankSetup,
      stitchId: 'driver_bank_account_setup',
      title: 'Driver Bank Account Setup',
      group: 'Driver App',
      role: AppRole.driver,
      icon: Icons.savings_rounded,
    ),

    // Shop Staff & In-Store (4)
    ScreenMeta(
      route: shopStaffSignIn,
      stitchId: 'shop_staff_sign_in',
      title: 'Shop Staff Sign In',
      group: 'Shop Staff & Kiosk',
      role: AppRole.staff,
      icon: Icons.key_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: shopStaffIntakeQueue,
      stitchId: 'shop_staff_intake_queue',
      title: 'Shop Staff Intake Queue',
      group: 'Shop Staff & Kiosk',
      role: AppRole.staff,
      icon: Icons.inventory_2_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: inStoreKiosk,
      stitchId: 'in_store_self_service_kiosk',
      title: 'In-Store Self-Service Kiosk',
      group: 'Shop Staff & Kiosk',
      role: AppRole.kiosk,
      icon: Icons.point_of_sale_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: liveWasherDryerBoard,
      stitchId: 'live_washer_dryer_board',
      title: 'Live Washer & Dryer Board',
      group: 'Shop Staff & Kiosk',
      role: AppRole.staff,
      icon: Icons.grid_view_rounded,
      isWideLayout: true,
    ),

    // Shop Owner & Web (5)
    ScreenMeta(
      route: webAppDownload,
      stitchId: 'tide_fold_web_app_download',
      title: 'Tide & Fold — Web & App Download',
      group: 'Owner & Web',
      role: AppRole.web,
      icon: Icons.download_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: shopOwnerSignIn,
      stitchId: 'shop_owner_sign_in',
      title: 'Shop Owner Sign In',
      group: 'Owner & Web',
      role: AppRole.owner,
      icon: Icons.admin_panel_settings_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: shopOwnerRevenueOps,
      stitchId: 'shop_owner_revenue_ops_summary',
      title: 'Shop Owner Revenue & Ops Summary',
      group: 'Owner & Web',
      role: AppRole.owner,
      icon: Icons.bar_chart_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: ownerDriverCustomerMonitor,
      stitchId: 'owner_driver_customer_monitor',
      title: 'Owner Driver & Customer Monitor',
      group: 'Owner & Web',
      role: AppRole.owner,
      icon: Icons.radar_rounded,
      isWideLayout: true,
    ),
    ScreenMeta(
      route: staffOwnerSettings,
      stitchId: 'staff_owner_account_settings',
      title: 'Staff & Owner Account Settings',
      group: 'Owner & Web',
      role: AppRole.owner,
      icon: Icons.settings_rounded,
      isWideLayout: true,
    ),
  ];

  static ScreenMeta byRoute(String route) {
    return allScreens.firstWhere(
      (s) => s.route == route,
      orElse: () => allScreens.first,
    );
  }
}
