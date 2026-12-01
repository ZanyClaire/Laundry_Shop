import 'package:material_ui/material_ui.dart';
import '../screens/auth/auth_screens.dart';
import '../screens/customer_account/customer_account_screens.dart';
import '../screens/customer_booking/customer_booking_screens.dart';
import '../screens/driver/driver_screens.dart';
import '../screens/owner_web/owner_web_screens.dart';
import '../screens/staff_kiosk/staff_kiosk_screens.dart';
import 'app_routes.dart';

/// Maps all 42 Tide & Fold routes to their Flutter screen widgets.
Map<String, WidgetBuilder> buildScreenRoutes() {
  return {
    // Auth & Onboarding (5)
    AppRoutes.appLaunchIntro: (_) => const AppLaunchIntroScreen(),
    AppRoutes.signIn: (_) => const SignInScreen(),
    AppRoutes.createAccount: (_) => const CreateAccountScreen(),
    AppRoutes.otpVerification: (_) => const OtpVerificationScreen(),
    AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),

    // Customer — Booking & Orders (11)
    AppRoutes.homeQuickOrder: (_) => const HomeQuickOrderScreen(),
    AppRoutes.servicePricing: (_) => const ServicePricingSelectorScreen(),
    AppRoutes.pickupDeliveryScheduler: (_) =>
        const PickupDeliverySchedulerScreen(),
    AppRoutes.garmentCareStainNotes: (_) => const GarmentCareStainNotesScreen(),
    AppRoutes.checkoutPayment: (_) => const CheckoutPaymentScreen(),
    AppRoutes.eWalletConfirmation: (_) => const EWalletConfirmationScreen(),
    AppRoutes.activeOrderTracker: (_) => const ActiveOrderTrackerScreen(),
    AppRoutes.orderHistoryRebook: (_) => const OrderHistoryRebookScreen(),
    AppRoutes.recurringWeeklyPlan: (_) => const RecurringWeeklyPlanScreen(),
    AppRoutes.orderRatingDriverTip: (_) => const OrderRatingDriverTipScreen(),
    AppRoutes.promoVouchersReferrals: (_) =>
        const PromoVouchersReferralsScreen(),

    // Customer — Account & Support (6)
    AppRoutes.profileAccountSettings: (_) =>
        const ProfileAccountSettingsScreen(),
    AppRoutes.editCustomerProfile: (_) => const EditCustomerProfileScreen(),
    AppRoutes.savedAddressesPin: (_) => const SavedAddressesPinScreen(),
    AppRoutes.customerBankSetup: (_) => const CustomerBankSetupScreen(),
    AppRoutes.driverCustomerChat: (_) => const DriverCustomerChatScreen(),
    AppRoutes.customerServiceChatCall: (_) =>
        const CustomerServiceChatCallScreen(),

    // Driver App (11)
    AppRoutes.driverSignIn: (_) => const DriverSignInScreen(),
    AppRoutes.driverRegistration: (_) =>
        const DriverRegistrationOnboardingScreen(),
    AppRoutes.driverDispatchRoute: (_) => const DriverDispatchRouteScreen(),
    AppRoutes.driverScanBag: (_) => const DriverScanBagScreen(),
    AppRoutes.driverChatDriverView: (_) =>
        const DriverCustomerChatDriverViewScreen(),
    AppRoutes.driverIncidentSupport: (_) =>
        const DriverDispatchSupportIncidentScreen(),
    AppRoutes.driverEarnings: (_) => const DriverEarningsScreen(),
    AppRoutes.driverShiftSummary: (_) => const DriverShiftSummaryScreen(),
    AppRoutes.driverProfileAbout: (_) => const DriverProfileAboutScreen(),
    AppRoutes.editDriverProfile: (_) => const EditDriverProfileScreen(),
    AppRoutes.driverBankSetup: (_) => const DriverBankSetupScreen(),

    // Shop Staff & In-Store (4)
    AppRoutes.shopStaffSignIn: (_) => const ShopStaffSignInScreen(),
    AppRoutes.shopStaffIntakeQueue: (_) => const ShopStaffIntakeQueueScreen(),
    AppRoutes.inStoreKiosk: (_) => const InStoreSelfServiceKioskScreen(),
    AppRoutes.liveWasherDryerBoard: (_) => const LiveWasherDryerBoardScreen(),

    // Shop Owner & Web (5)
    AppRoutes.webAppDownload: (_) => const TideFoldWebAppDownloadScreen(),
    AppRoutes.shopOwnerSignIn: (_) => const ShopOwnerSignInScreen(),
    AppRoutes.shopOwnerRevenueOps: (_) =>
        const ShopOwnerRevenueOpsSummaryScreen(),
    AppRoutes.ownerDriverCustomerMonitor: (_) =>
        const OwnerDriverCustomerMonitorScreen(),
    AppRoutes.staffOwnerSettings: (_) =>
        const StaffOwnerAccountSettingsScreen(),
  };
}
