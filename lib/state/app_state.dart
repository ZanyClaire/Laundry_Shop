import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../navigation/app_routes.dart';
import '../services/app_config.dart';
import '../services/backend_config.dart';
import '../services/backend_service.dart';
import '../services/local_storage_service.dart';
import '../services/payment_gateway_service.dart';
import '../utils/date_utils.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.roleTitle,
    required this.shift,
    required this.onShift,
  });

  final String id;
  final String name;
  final String email;
  final String roleTitle;
  final String shift;
  final bool onShift;

  StaffMember copyWith({bool? onShift}) => StaffMember(
        id: id,
        name: name,
        email: email,
        roleTitle: roleTitle,
        shift: shift,
        onShift: onShift ?? this.onShift,
      );
}

class CareClaim {
  const CareClaim({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.category,
    required this.summary,
    required this.detail,
    required this.status,
    required this.resolved,
  });

  final String id;
  final String orderId;
  final String customerName;
  final String category;
  final String summary;
  final String detail;
  final String status;
  final bool resolved;

  CareClaim copyWith({String? status, bool? resolved}) => CareClaim(
        id: id,
        orderId: orderId,
        customerName: customerName,
        category: category,
        summary: summary,
        detail: detail,
        status: status ?? this.status,
        resolved: resolved ?? this.resolved,
      );
}

class IntakeQueueItem {
  const IntakeQueueItem({
    required this.orderId,
    required this.customerName,
    required this.weightKg,
    required this.station,
    required this.stationNote,
    required this.statusLabel,
    required this.paymentLabel,
    required this.isCod,
    required this.ctaLabel,
    required this.doneCtaLabel,
    required this.doneStatusLabel,
    required this.categoryTags,
    this.hasCareNote = false,
    this.actionDone = false,
  });

  final String orderId;
  final String customerName;
  final int weightKg;
  final String station;
  final String stationNote;
  final String statusLabel;
  final String paymentLabel;
  final bool isCod;
  final String ctaLabel;
  final String doneCtaLabel;
  final String doneStatusLabel;
  final List<String> categoryTags;
  final bool hasCareNote;
  final bool actionDone;

  IntakeQueueItem copyWith({bool? actionDone}) => IntakeQueueItem(
        orderId: orderId,
        customerName: customerName,
        weightKg: weightKg,
        station: station,
        stationNote: stationNote,
        statusLabel: statusLabel,
        paymentLabel: paymentLabel,
        isCod: isCod,
        ctaLabel: ctaLabel,
        doneCtaLabel: doneCtaLabel,
        doneStatusLabel: doneStatusLabel,
        categoryTags: categoryTags,
        hasCareNote: hasCareNote,
        actionDone: actionDone ?? this.actionDone,
      );
}

/// Central reactive application state shared across all 42 screens.
class AppState extends ChangeNotifier {
  AppState({
    LocalStorageService? storage,
    BackendService? backend,
    PaymentGatewayService? paymentGateway,
    BackendConfig? initialBackendConfig,
  })  : _storage = storage ?? LocalStorageService(),
        _backend = backend ?? BackendService(),
        paymentGateway = paymentGateway ?? PaymentGatewayService(),
        backendConfig = initialBackendConfig ?? BackendConfig.fromEnvironment();

  final LocalStorageService _storage;
  final BackendService _backend;
  final PaymentGatewayService paymentGateway;
  BackendConfig backendConfig;
  String lastSyncStatus = 'Offline-first local persistence active';
  bool _hydrating = false;

  /// Production security mode: hides Role Hub switcher and enforces GoRouter
  /// auth & Owner-only RBAC redirects. Defaults to `!AppConfig.demoMode`.
  bool productionRoleGuard = !AppConfig.demoMode;
  bool isAuthenticated = true;
  bool get showRoleHub => !productionRoleGuard;

  List<String> liveAlerts = [
    'Order #TF-4082 · Drying in Dryer #07 (18 mins left)',
    'Washer #04 · Delicate cycle finished — ready to unload',
    'Driver Marcus R. · 3 stops left on Makati North Route #D-12',
  ];

  // Real captured photo bytes (Camera / Gallery via ImagePicker)
  Uint8List? stainPhotoBytes;
  Uint8List? proofPhotoBytes;
  Uint8List? avatarPhotoBytes;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  AppRole _activeRole = AppRole.customer;
  AppRole get activeRole => _activeRole;

  /// Track whether a Staff or Owner signed in for role-gated owner views.
  String _portalSessionRole = 'owner'; // 'staff' | 'owner'
  String get portalSessionRole => _portalSessionRole;

  // OTP flow context
  String otpContext = 'signin'; // signin | signup | reset | bank | checkout-bank | payout
  String otpChannel = 'phone'; // phone | email
  String otpTarget = '+63 917 555 0194';

  // Customer profile & preferences
  UserProfile customerProfile = const UserProfile(
    fullName: 'Maya Lin',
    email: 'maya.lin@tidefold.app',
    phone: '+63 917 555 0194',
    memberTier: 'Tide+ Member',
    loyaltyPoints: 1420,
  );
  bool cycleAlertsEnabled = true;
  String preferredDetergent = 'Hypoallergenic unscented';
  String preferredWashTemp = 'Cold wash · Low tumble dry';

  // Saved addresses
  List<SavedAddress> addresses = const [
    SavedAddress(
      id: 'addr-1',
      label: 'Home',
      street: '412 Elm St, Apt 4B, Makati',
      unitNotes: 'Leave with concierge · Gate #4821',
      deliveryPin: '#4821',
      isDefault: true,
    ),
    SavedAddress(
      id: 'addr-2',
      label: 'Condo · BGC',
      street: 'One Serendra, Tower B 14F',
      unitNotes: 'Call on arrival · Service elevator B',
      deliveryPin: 'Elev B',
      isDefault: false,
    ),
    SavedAddress(
      id: 'addr-3',
      label: 'Office · Ayala',
      street: '6788 Ayala Ave, 12th Floor',
      unitNotes: 'Drop at reception desk · 9 AM–6 PM',
      deliveryPin: 'Reception',
      isDefault: false,
    ),
  ];

  SavedAddress get selectedAddress =>
      addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);

  // Customer bank setup
  BankAccountInfo customerBank = const BankAccountInfo(
    bankName: 'BPI (Bank of the Philippine Islands)',
    accountHolder: 'Maya Lin',
    routingNumber: 'InstaPay',
    accountLast4: '9203',
    accountType: 'Savings',
    verified: true,
  );

  // Service catalog (editable by Owner in Pricing tab)
  double rateWashFoldPerKg = 45;
  double rateExpressPerKg = 75;
  double rateDryCleanPiece = 160;
  double rateBeddingPiece = 220;

  // Booking draft state
  String selectedServiceId = 'wash_fold';
  int estimatedKg = 8;
  bool addonHypoallergenic = true;
  bool addonHangDry = false;
  bool addonExpress = false;
  String selectedPickupDay = AppDateUtils.todayLabel();
  String selectedPickupWindow = '6:00 – 8:00 PM';
  String dropOffInstruction = 'Leave with concierge';
  bool repeatWeeklyBooking = false;
  String selectedPaymentMethod = 'gcash'; // gcash | maya | bank | cod
  String? appliedVoucherCode;

  /// Active order ID selected for Live Tracker & `/track/:orderId` deep links.
  String trackedOrderId = '#TF-4082';
  int _nextOrderSeq = 4095;

  /// Live session revenue/volume deltas added to Owner Daily Revenue summary
  /// whenever customers book orders or walk-ins start a kiosk machine.
  double sessionAddedRevenue = 0;
  int sessionAddedOrders = 0;
  int sessionAddedKg = 0;
  double sessionGcashAdded = 0;
  double sessionMayaAdded = 0;
  double sessionCodAdded = 0;
  double sessionKioskRevenue = 0;
  int sessionKioskLoads = 0;

  CarePreference carePreference = const CarePreference(
    detergent: 'Hypoallergenic unscented',
    waterTemp: 'Cold',
    dryerHeat: 'Low',
    foldStyle: 'Crisp boutique fold',
    fabricSoftener: false,
    hypoallergenic: true,
    stainNotes: 'Please pretreat left collar edge before cold wash.',
    taggedStains: ['Coffee / Tea'],
  );

  double get baseServiceTotal {
    switch (selectedServiceId) {
      case 'dry_clean':
        return 250;
      case 'self_service':
        return 120;
      case 'bedding':
        return 480;
      case 'wash_fold':
      default:
        return rateWashFoldPerKg * estimatedKg;
    }
  }

  double get addonsTotal =>
      (addonHangDry ? 80 : 0) + (addonExpress ? 150 : 0);

  double get voucherDiscount {
    if (appliedVoucherCode == 'FRESH100' &&
        (baseServiceTotal + addonsTotal) >= 350) {
      return 100;
    }
    if (appliedVoucherCode == 'EXPRESS50') return 50;
    return 0;
  }

  double get bookingTotal =>
      (baseServiceTotal + addonsTotal - voucherDiscount).clamp(0, 99999);

  String get selectedServiceLabel {
    switch (selectedServiceId) {
      case 'dry_clean':
        return 'Dry Cleaning';
      case 'self_service':
        return 'Self-Service Scan';
      case 'bedding':
        return 'Bedding & Duvets';
      default:
        return 'Wash & Fold ($estimatedKg kg est.)';
    }
  }

  // Vouchers
  final List<PromoVoucher> vouchers = const [
    PromoVoucher(
      code: 'FRESH100',
      title: '₱100 off Wash & Fold',
      description: 'Min spend ₱350 · Valid Dec 15',
      discountAmount: 100,
      minOrder: 350,
      expiresLabel: 'Dec 15',
    ),
    PromoVoucher(
      code: 'EXPRESS50',
      title: '₱50 off Same-Day Delivery',
      description: 'No minimum · Valid Dec 31',
      discountAmount: 50,
      minOrder: 0,
      expiresLabel: 'Dec 31',
    ),
  ];

  // Weekly plan
  WeeklyPlanConfig weeklyPlan = const WeeklyPlanConfig(
    active: true,
    planName: 'Wash & Fold · 8 kg/wk',
    cadence: 'Weekly',
    pickupDay: 'Sun',
    pickupWindow: '9–11 AM',
    bagsPerWeek: 1,
    monthlyPrice: 320,
    nextPickupLabel: 'Every Sun · 9–11 AM',
  );

  // Active & Past Orders (single source of truth across Home, Tracker, History, Staff, Driver)
  List<LaundryOrder> orders = const [
    LaundryOrder(
      id: '#TF-4082',
      bagTag: 'TF-4082-A',
      customerName: 'Maya Lin',
      serviceName: 'Wash & Fold · 8 kg',
      weightLbs: 8,
      totalPrice: 360,
      stage: OrderStage.drying,
      pickupWindow: 'Today · 4:10 PM',
      deliveryEta: 'Dryer #07 · 18 mins left · Est. drop-off 6:30 PM',
      addressLabel: '412 Elm St, Apt 4B',
      driverName: 'Marcus R.',
      machineId: 'Dryer #07',
      createdDate: 'TODAY',
      careNote: 'Collar pretreatment · Hang dry',
      paymentMethod: 'gcash',
      rating: 5,
      driverTip: 50,
    ),
    LaundryOrder(
      id: '#TF-3941',
      bagTag: 'TF-3941-A',
      customerName: 'Maya Lin',
      serviceName: 'Wash & Fold + Press · 6 kg',
      weightLbs: 6,
      totalPrice: 390,
      stage: OrderStage.delivered,
      pickupWindow: 'Nov 21 · 5:00 PM',
      deliveryEta: 'Maya Wallet · Delivered',
      addressLabel: '412 Elm St, Apt 4B',
      driverName: 'Marcus R.',
      machineId: 'Washer #02',
      createdDate: 'NOV 21',
    ),
    LaundryOrder(
      id: '#TF-3810',
      bagTag: 'TF-3810-A',
      customerName: 'Maya Lin',
      serviceName: 'Dry Clean · 4 Garments',
      weightLbs: 4,
      totalPrice: 640,
      stage: OrderStage.delivered,
      pickupWindow: 'Nov 14 · 6:00 PM',
      deliveryEta: 'Cash on Delivery · Delivered',
      addressLabel: '412 Elm St, Apt 4B',
      driverName: 'Jeric D.',
      machineId: 'Press #01',
      createdDate: 'NOV 14',
    ),
  ];

  // Shared Driver <-> Customer chat thread
  List<ChatMessage> driverCustomerMessages = const [
    ChatMessage(
      id: 'm1',
      senderRole: 'driver',
      senderName: 'Marcus R.',
      text:
          "Hi Maya, I'm arriving at 412 Elm St in 5 minutes with your 2 garment bags.",
      timestamp: '6:21 PM',
    ),
    ChatMessage(
      id: 'm2',
      senderRole: 'customer',
      senderName: 'Maya Lin',
      text:
          'Thanks Marcus! Please leave them with the lobby concierge — gate code is #4412.',
      timestamp: '6:23 PM',
    ),
    ChatMessage(
      id: 'm3',
      senderRole: 'driver',
      senderName: 'Marcus R.',
      text: 'Dropped off with the concierge desk. Have a great evening!',
      timestamp: '6:28 PM',
    ),
  ];

  // Customer service chat thread
  List<ChatMessage> supportMessages = const [
    ChatMessage(
      id: 's1',
      senderRole: 'support',
      senderName: 'Hannah · Care Specialist',
      text:
          'Hi Maya! Welcome to Tide & Fold Customer Service. How can we help with Order #TF-4082 or your account today?',
      timestamp: '6:40 PM',
    ),
    ChatMessage(
      id: 's2',
      senderRole: 'customer',
      senderName: 'Maya Lin',
      text:
          'Hi! Just checking if my white linen shirt had the collar stain treated before folding.',
      timestamp: '6:41 PM',
    ),
    ChatMessage(
      id: 's3',
      senderRole: 'support',
      senderName: 'Hannah · Care Specialist',
      text:
          'Yes, our Downtown Hub team logged an enzymatic pre-treat on Washer #04 and hung it separately. Need me to call you or open a care ticket?',
      timestamp: '6:42 PM',
    ),
  ];

  // Driver Dispatch Support chat thread
  List<ChatMessage> dispatchMessages = const [
    ChatMessage(
      id: 'd1',
      senderRole: 'support',
      senderName: 'Bea · Downtown Dispatch',
      text:
          'Hey Marcus, Stop 2 at BGC High Street has a concierge drop-off note. Ping us here if the service elevator is locked.',
      timestamp: '2:15 PM',
    ),
    ChatMessage(
      id: 'd2',
      senderRole: 'driver',
      senderName: 'Marcus Reyes',
      text:
          'Copy that, pulling into the loading bay now. Will scan Bag #TF-4082 once concierge signs.',
      timestamp: '2:16 PM',
    ),
  ];

  // Driver profile, applicant approval gate, route stops, payouts
  UserProfile driverProfile = const UserProfile(
    fullName: 'Marcus Reyes',
    email: 'marcus.driver@tidefold.app',
    phone: '+63 918 442 7104',
    memberTier: 'Verified Partner',
    loyaltyPoints: 0,
    vehicleInfo: 'Delivery Van',
    licensePlate: 'NGR 4821',
    driverRating: 4.9,
    completedTrips: 142,
  );
  String driverLicenseId = 'N04-18-029411';
  String driverPayoutMethod = 'GCash'; // GCash | Maya | GoTyme | Bank
  String driverPayoutNumber = '+63 918 442 7104';
  BankAccountInfo driverBank = const BankAccountInfo(
    bankName: 'BPI (Bank of the Philippine Islands)',
    accountHolder: 'Marcus Reyes',
    routingNumber: 'InstaPay',
    accountLast4: '9203',
    accountType: 'Savings',
    verified: true,
  );

  // Applicant Carlo Mendoza approval state synced between Owner Monitor & Driver Sign In
  String applicantStatus = 'reupload'; // pending | reupload | approved | rejected
  String applicantReviewNote =
      'Glare on license front — please retake in bright light';

  List<DriverRouteStop> driverStops = const [
    DriverRouteStop(
      id: 'stop-2',
      orderId: '#TF-4082',
      bagTag: 'TF-4082-A',
      type: 'DROP-OFF',
      customerName: 'Maya Lin',
      address: '412 Elm St, Apt 4B',
      window: '6:30 PM',
      distanceMiles: 0.4,
      bagsCount: 2,
      notes: 'Leave with concierge · 2 garment bags (8 kg)',
      completed: false,
    ),
    DriverRouteStop(
      id: 'stop-3',
      orderId: '#TF-4091',
      bagTag: 'TF-4091-A',
      type: 'PICKUP',
      customerName: 'Liam K.',
      address: '815 Pine Ave, Unit 2',
      window: '6:50 PM',
      distanceMiles: 1.1,
      bagsCount: 1,
      notes: 'Wash & Fold · Prepaid · Maya',
      completed: false,
    ),
    DriverRouteStop(
      id: 'stop-4',
      orderId: '#TF-4094',
      bagTag: 'TF-4094-A',
      type: 'PICKUP',
      customerName: 'Priya S.',
      address: '220 Cedar St',
      window: '7:15 PM',
      distanceMiles: 1.8,
      bagsCount: 2,
      notes: 'Dry Clean · COD · Collect ₱640',
      completed: false,
      isExpress: true,
    ),
  ];

  List<String> scannedBags = [
    'Liam K. · #TF-4091-A · Pickup · 1 bag · 6 kg · 6:12 PM',
    'Elena V. · #TF-4078-B · Drop-off · 2 bags · 10 kg · 5:54 PM',
  ];

  List<IncidentReport> incidents = [];

  // Staff intake queue & machines
  bool shiftHandoverLogged = false;
  List<IntakeQueueItem> intakeQueue = const [
    IntakeQueueItem(
      orderId: '#TF-4082',
      customerName: 'Maya Lin',
      weightKg: 8,
      station: 'Dryer #07',
      stationNote: 'Hypoallergenic · Low heat',
      statusLabel: '18m left',
      paymentLabel: 'GCash · Paid ₱360',
      isCod: false,
      ctaLabel: 'Move to Fold',
      doneCtaLabel: 'Moved to Fold',
      doneStatusLabel: 'Folding',
      categoryTags: ['all'],
      hasCareNote: true,
    ),
    IntakeQueueItem(
      orderId: '#TF-4085',
      customerName: 'Liam K.',
      weightKg: 5,
      station: 'Washer #02',
      stationNote: 'Cold wash · Express',
      statusLabel: '24m left',
      paymentLabel: 'Maya · Paid ₱245',
      isCod: false,
      ctaLabel: 'Inspect Tag',
      doneCtaLabel: 'Tag Verified',
      doneStatusLabel: 'Tag OK',
      categoryTags: ['all', 'express'],
    ),
    IntakeQueueItem(
      orderId: '#TF-4088',
      customerName: 'Noah T.',
      weightKg: 6,
      station: 'Intake Staging',
      stationNote: 'Needs washer assignment',
      statusLabel: 'Waiting',
      paymentLabel: 'COD · Collect ₱290',
      isCod: true,
      ctaLabel: 'Assign Washer',
      doneCtaLabel: 'Assigned #06',
      doneStatusLabel: 'Washer #06',
      categoryTags: ['all', 'intake', 'cod'],
    ),
    IntakeQueueItem(
      orderId: '#TF-4079',
      customerName: 'Priya S.',
      weightKg: 10,
      station: 'Rack B-04',
      stationNote: 'Folded & bagged',
      statusLabel: 'Ready',
      paymentLabel: 'BPI · Paid ₱450',
      isCod: false,
      ctaLabel: 'Dispatch',
      doneCtaLabel: 'Courier Pinged',
      doneStatusLabel: 'Queued',
      categoryTags: ['all', 'express'],
    ),
  ];

  List<LaundryMachine> machines = const [
    LaundryMachine(
      id: 'WASHER #01',
      type: 'Washer',
      capacityLbs: 6,
      status: MachineStatus.running,
      minutesRemaining: 12,
      cycleName: 'Cold Wash · Spinning',
      assignedOrderId: '#TF-4091 · Liam K.',
      tempLabel: 'Target Rack A-02',
    ),
    LaundryMachine(
      id: 'WASHER #04',
      type: 'Washer',
      capacityLbs: 5,
      status: MachineStatus.finishingSoon,
      minutesRemaining: 0,
      cycleName: 'Delicate Cycle · Unload now',
      assignedOrderId: '#TF-4094 · Priya S.',
      tempLabel: 'Move to Dryer #02',
    ),
    LaundryMachine(
      id: 'WASHER #06',
      type: 'Washer',
      capacityLbs: 12,
      status: MachineStatus.available,
      minutesRemaining: 0,
      cycleName: '12 kg High-Capacity',
      assignedOrderId: null,
      tempLabel: 'Sanitized · 6:05 PM',
    ),
    LaundryMachine(
      id: 'DRYER #02',
      type: 'Dryer',
      capacityLbs: 9,
      status: MachineStatus.running,
      minutesRemaining: 18,
      cycleName: 'Medium Heat · Tumbling',
      assignedOrderId: '#TF-4088 · Marco D.',
      tempLabel: 'Target Rack B-01',
    ),
    LaundryMachine(
      id: 'DRYER #07',
      type: 'Dryer',
      capacityLbs: 7,
      status: MachineStatus.running,
      minutesRemaining: 6,
      cycleName: 'Low Heat · Cooling down',
      assignedOrderId: '#TF-4092 · Ana R.',
      tempLabel: 'Target Rack B-04',
    ),
    LaundryMachine(
      id: 'DRYER #08',
      type: 'Dryer',
      capacityLbs: 12,
      status: MachineStatus.available,
      minutesRemaining: 0,
      cycleName: '12 kg Express Dryer',
      assignedOrderId: null,
      tempLabel: 'Lint trap cleared',
    ),
  ];

  // Owner console state
  String ownerEmail = 'owner@tidefold.app';
  String ownerName = 'Elena Santos';
  bool lockRevenuePricing = true;
  bool requireOwnerPinRefunds = true;
  bool allowKioskCashDrawer = false;

  List<StaffMember> staffRoster = const [
    StaffMember(
      id: 'TF-STF-01',
      name: 'Hannah Lim',
      email: 'hannah.staff@tidefold.app',
      roleTitle: 'Front Desk & Intake',
      shift: '7:00 AM – 4:00 PM',
      onShift: true,
    ),
    StaffMember(
      id: 'TF-STF-02',
      name: 'Benito Cruz',
      email: 'benito.staff@tidefold.app',
      roleTitle: 'Washer & Dryer Tech',
      shift: '10:00 AM – 7:00 PM',
      onShift: true,
    ),
    StaffMember(
      id: 'TF-STF-03',
      name: 'Lea Navarro',
      email: 'lea.staff@tidefold.app',
      roleTitle: 'QC & Folding',
      shift: '1:00 PM – 10:00 PM',
      onShift: false,
    ),
  ];

  List<CareClaim> careClaims = const [
    CareClaim(
      id: 'CLM-1',
      orderId: '#TF-4082',
      customerName: 'Maya Lin',
      category: 'Collar pre-treat note',
      summary: 'Espresso stain on white linen shirt',
      detail: 'Handled at Dryer #07 · Photo verified',
      status: 'In Review',
      resolved: false,
    ),
    CareClaim(
      id: 'CLM-2',
      orderId: '#TF-4074',
      customerName: 'Noah T.',
      category: 'Lost & found report',
      summary: 'Missing navy wool sweater from rack',
      detail: 'Found in Rack B-02 · Ready for courier',
      status: 'Item Found',
      resolved: false,
    ),
  ];

  // --- Mutations ---

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setActiveRole(AppRole role) {
    _activeRole = role;
    if (role == AppRole.staff) _portalSessionRole = 'staff';
    if (role == AppRole.owner) _portalSessionRole = 'owner';
    notifyListeners();
  }

  void setPortalSessionRole(String role) {
    _portalSessionRole = role;
    notifyListeners();
  }

  void configureOtp({
    required String context,
    required String channel,
    required String target,
  }) {
    otpContext = context;
    otpChannel = channel;
    otpTarget = target;
    notifyListeners();
  }

  void selectService(String serviceId) {
    selectedServiceId = serviceId;
    notifyListeners();
  }

  void toggleAddon({bool? hypo, bool? hangDry, bool? express}) {
    if (hypo != null) addonHypoallergenic = hypo;
    if (hangDry != null) addonHangDry = hangDry;
    if (express != null) addonExpress = express;
    notifyListeners();
  }

  void updateSchedule({
    String? day,
    String? window,
    String? instructions,
    bool? repeatWeekly,
  }) {
    if (day != null) selectedPickupDay = day;
    if (window != null) selectedPickupWindow = window;
    if (instructions != null) dropOffInstruction = instructions;
    if (repeatWeekly != null) repeatWeeklyBooking = repeatWeekly;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    selectedPaymentMethod = method;
    notifyListeners();
  }

  void toggleVoucher(String code) {
    appliedVoucherCode = appliedVoucherCode == code ? null : code;
    notifyListeners();
  }

  void updateCarePreference(CarePreference updated) {
    carePreference = updated;
    notifyListeners();
  }

  void selectAddress(String id) {
    addresses = [
      for (final a in addresses) a.copyWith(isDefault: a.id == id),
    ];
    notifyListeners();
  }

  void addAddress({
    required String label,
    required String street,
    required String unitNotes,
  }) {
    final newId = 'addr-${addresses.length + 1}';
    addresses = [
      for (final a in addresses) a.copyWith(isDefault: false),
      SavedAddress(
        id: newId,
        label: label.trim().isEmpty ? 'Pinned Spot' : label.trim(),
        street: street.trim(),
        unitNotes: unitNotes.trim().isEmpty
            ? 'Leave with reception / guard'
            : unitNotes.trim(),
        deliveryPin: 'Pinned',
        isDefault: true,
      ),
    ];
    notifyListeners();
  }

  void updateCustomerProfile({
    required String fullName,
    required String email,
    required String phone,
  }) {
    customerProfile = customerProfile.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
    );
    notifyListeners();
  }

  void updateCustomerBank(BankAccountInfo bank) {
    customerBank = bank;
    notifyListeners();
  }

  void updateWeeklyPlan(WeeklyPlanConfig plan) {
    weeklyPlan = plan;
    notifyListeners();
  }

  void submitOrderRating({
    required String orderId,
    required int rating,
    required double tip,
  }) {
    orders = [
      for (final o in orders)
        if (o.id == orderId) o.copyWith(rating: rating, driverTip: tip) else o,
    ];
    notifyListeners();
  }

  void addDriverCustomerMessage({
    required String senderRole,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    driverCustomerMessages = [
      ...driverCustomerMessages,
      ChatMessage(
        id: 'm-${driverCustomerMessages.length + 1}',
        senderRole: senderRole,
        senderName:
            senderRole == 'driver' ? driverProfile.fullName : customerProfile.fullName,
        text: trimmed,
        timestamp: 'Just now',
      ),
    ];
    notifyListeners();
  }

  void addSupportMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    supportMessages = [
      ...supportMessages,
      ChatMessage(
        id: 's-${supportMessages.length + 1}',
        senderRole: 'customer',
        senderName: customerProfile.fullName,
        text: trimmed,
        timestamp: 'Just now',
      ),
      ChatMessage(
        id: 's-${supportMessages.length + 2}',
        senderRole: 'support',
        senderName: 'Hannah · Care Specialist',
        text:
            'Got it! I have logged this note on Order #TF-4082. You can also tap Voice Call anytime if you prefer to talk.',
        timestamp: 'Just now',
      ),
    ];
    notifyListeners();
  }

  void addDispatchMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    dispatchMessages = [
      ...dispatchMessages,
      ChatMessage(
        id: 'd-${dispatchMessages.length + 1}',
        senderRole: 'driver',
        senderName: driverProfile.fullName,
        text: trimmed,
        timestamp: 'Just now',
      ),
      ChatMessage(
        id: 'd-${dispatchMessages.length + 2}',
        senderRole: 'support',
        senderName: 'Bea · Downtown Dispatch',
        text:
            'Copy that, Marcus! Logged on Route #D-12. Tap Call Hub if you need immediate dispatch backup.',
        timestamp: 'Just now',
      ),
    ];
    notifyListeners();
  }

  /// Live computed operational KPIs (eliminates stale hardcoded dashboard numbers).
  LaundryOrder get primaryActiveOrder => orders.firstWhere(
        (o) => o.stage != OrderStage.delivered,
        orElse: () => orders.first,
      );

  LaundryOrder get trackedOrder {
    final norm = trackedOrderId.trim().toUpperCase().replaceFirst('#', '');
    return orders.firstWhere(
      (o) => o.cleanId.toUpperCase() == norm,
      orElse: () => primaryActiveOrder,
    );
  }

  int get activeQueueCount => intakeQueue.length;
  int get washersTotalCount =>
      machines.where((m) => m.type == 'Washer').length;
  int get washersAvailableCount => machines
      .where((m) => m.type == 'Washer' && m.status == MachineStatus.available)
      .length;
  int get dryersTotalCount => machines.where((m) => m.type == 'Dryer').length;
  int get dryersAvailableCount => machines
      .where((m) => m.type == 'Dryer' && m.status == MachineStatus.available)
      .length;
  int get readyForDriverCount => intakeQueue
      .where((q) =>
          q.actionDone ||
          q.statusLabel.toLowerCase().contains('ready') ||
          q.doneStatusLabel.toLowerCase().contains('queued'))
      .length;

  void selectTrackedOrder(String orderId) {
    final clean = orderId.trim().toUpperCase();
    trackedOrderId = clean.startsWith('#') ? clean : '#$clean';
    notifyListeners();
  }

  /// Updates trackedOrderId during router build without re-entering notifyListeners.
  void selectTrackedOrderSilent(String orderId) {
    final clean = orderId.trim().toUpperCase();
    trackedOrderId = clean.startsWith('#') ? clean : '#$clean';
  }

  void setEstimatedKg(int kg) {
    estimatedKg = kg.clamp(2, 30);
    notifyListeners();
  }

  /// Creates a real live order across Customer, Staff Queue, Driver Route, and Owner Revenue.
  LaundryOrder placeBookingOrder() {
    final id = '#TF-${_nextOrderSeq++}';
    final clean = id.replaceFirst('#', '');
    final total = bookingTotal;
    final pay = selectedPaymentMethod;
    final payLabel = switch (pay) {
      'maya' => 'Maya · Paid ₱${total.round()}',
      'bank' => 'BPI · Paid ₱${total.round()}',
      'cod' => 'COD · Collect ₱${total.round()}',
      _ => 'GCash · Paid ₱${total.round()}',
    };

    final order = LaundryOrder(
      id: id,
      bagTag: '$clean-A',
      customerName: customerProfile.fullName,
      serviceName: selectedServiceLabel,
      weightLbs: estimatedKg.toDouble(),
      totalPrice: total,
      stage: OrderStage.pickupScheduled,
      pickupWindow: '$selectedPickupDay · $selectedPickupWindow',
      deliveryEta: 'Rider ${driverProfile.fullName.split(' ').first} assigned · $selectedPickupWindow',
      addressLabel: selectedAddress.street.split(',').take(2).join(','),
      driverName: '${driverProfile.fullName.split(' ').first} R.',
      machineId: 'Intake Staging',
      createdDate: 'TODAY',
      isExpress: addonExpress,
      careNote: carePreference.stainNotes,
      paymentMethod: pay,
    );

    orders = [order, ...orders];
    trackedOrderId = id;

    // Push into Shop Staff Floor Queue immediately
    intakeQueue = [
      IntakeQueueItem(
        orderId: id,
        customerName: customerProfile.fullName,
        weightKg: estimatedKg,
        station: 'Intake Staging',
        stationNote: addonExpress
            ? 'Express priority · ${carePreference.waterTemp} wash'
            : '${carePreference.detergent} · ${carePreference.waterTemp} wash',
        statusLabel: 'New Pickup',
        paymentLabel: payLabel,
        isCod: pay == 'cod',
        ctaLabel: 'Assign Washer',
        doneCtaLabel: 'Assigned Washer',
        doneStatusLabel: 'Washing',
        categoryTags: [
          'all',
          'intake',
          if (addonExpress) 'express',
          if (pay == 'cod') 'cod',
        ],
        hasCareNote: carePreference.taggedStains.isNotEmpty,
      ),
      ...intakeQueue,
    ];

    // Push into Driver Dispatch Route immediately
    driverStops = [
      DriverRouteStop(
        id: 'stop-$clean',
        orderId: id,
        bagTag: '$clean-A',
        type: 'PICKUP',
        customerName: customerProfile.fullName,
        address: selectedAddress.street.split(',').take(2).join(','),
        window: selectedPickupWindow,
        distanceMiles: 0.7,
        bagsCount: (estimatedKg / 5).ceil().clamp(1, 4),
        notes: '$dropOffInstruction · $payLabel',
        completed: false,
        isExpress: addonExpress,
      ),
      ...driverStops,
    ];

    // Live Owner Revenue sync
    sessionAddedRevenue += total;
    sessionAddedOrders += 1;
    sessionAddedKg += estimatedKg;
    if (pay == 'gcash' || pay == 'bank') sessionGcashAdded += total;
    if (pay == 'maya') sessionMayaAdded += total;
    if (pay == 'cod') sessionCodAdded += total;

    liveAlerts = [
      'New booking $id · $selectedServiceLabel (₱${total.round()}) queued for pickup',
      ...liveAlerts,
    ].take(12).toList();

    notifyListeners();
    return order;
  }

  void completeDriverStop(String stopId) {
    DriverRouteStop? target;
    driverStops = [
      for (final s in driverStops)
        if (s.id == stopId)
          (() {
            final updated = s.copyWith(completed: !s.completed);
            target = updated;
            return updated;
          })()
        else
          s,
    ];
    if (target != null) {
      final t = target!;
      final nextStage = t.completed
          ? (t.type == 'PICKUP' ? OrderStage.pickedUp : OrderStage.delivered)
          : OrderStage.outForDelivery;
      final eta = t.completed
          ? (t.type == 'PICKUP'
              ? 'Picked up at ${AppDateUtils.formatTimeNow()} · En route to hub'
              : 'Dropped off today at ${AppDateUtils.formatTimeNow()}')
          : 'Driver en route · ${t.window}';
      orders = [
        for (final o in orders)
          if (o.id == t.orderId)
            o.copyWith(stage: nextStage, deliveryEta: eta)
          else
            o,
      ];
      if (t.completed) {
        liveAlerts = [
          'Order ${t.orderId} · ${t.type == 'PICKUP' ? 'Picked up' : 'Delivered'} by ${driverProfile.fullName.split(' ').first} at ${AppDateUtils.formatTimeNow()}',
          ...liveAlerts,
        ].take(12).toList();
      }
    }
    notifyListeners();
  }

  void addScannedBag(String entry) {
    scannedBags = [entry, ...scannedBags];
    notifyListeners();
  }

  void submitIncident({
    required String category,
    required String orderId,
    required String description,
  }) {
    incidents = [
      IncidentReport(
        id: '#INC-${2041 + incidents.length}',
        category: category,
        orderId: orderId,
        description: description,
        severity: 'Priority',
        timestamp: 'Just now',
        status: 'Logged',
      ),
      ...incidents,
    ];
    notifyListeners();
  }

  void updateDriverProfile({
    String? fullName,
    String? email,
    String? phone,
    String? vehicleInfo,
    String? licensePlate,
    String? licenseId,
  }) {
    driverProfile = driverProfile.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      vehicleInfo: vehicleInfo,
      licensePlate: licensePlate,
    );
    if (licenseId != null) driverLicenseId = licenseId;
    notifyListeners();
  }

  void updateDriverPayout({
    required String method,
    String? number,
    BankAccountInfo? bank,
  }) {
    driverPayoutMethod = method;
    if (number != null) driverPayoutNumber = number;
    if (bank != null) driverBank = bank;
    notifyListeners();
  }

  void setApplicantReview({required String status, String? note}) {
    applicantStatus = status;
    if (note != null) applicantReviewNote = note;
    notifyListeners();
  }

  void toggleShiftHandover() {
    shiftHandoverLogged = !shiftHandoverLogged;
    notifyListeners();
  }

  void completeIntakeAction(String orderId) {
    intakeQueue = [
      for (final item in intakeQueue)
        if (item.orderId == orderId) item.copyWith(actionDone: true) else item,
    ];
    // Sync the matching customer order stage forward
    orders = [
      for (final o in orders)
        if (o.id == orderId)
          (() {
            final next = switch (o.stage) {
              OrderStage.pickupScheduled => OrderStage.washing,
              OrderStage.pickedUp => OrderStage.washing,
              OrderStage.intakeWeighed => OrderStage.washing,
              OrderStage.washing => OrderStage.drying,
              OrderStage.drying => OrderStage.folding,
              OrderStage.folding => OrderStage.outForDelivery,
              OrderStage.outForDelivery => OrderStage.delivered,
              OrderStage.delivered => OrderStage.delivered,
            };
            return o.copyWith(
              stage: next,
              deliveryEta: '${next.label} · Updated ${AppDateUtils.formatTimeNow()}',
            );
          })()
        else
          o,
    ];
    liveAlerts = [
      'Staff updated $orderId stage at ${AppDateUtils.formatTimeNow()}',
      ...liveAlerts,
    ].take(12).toList();
    notifyListeners();
  }

  /// Starts a self-service kiosk machine live on the Machine Board & updates Owner Kiosk revenue.
  void startKioskMachine({
    required String machineId,
    required double pricePhp,
    required String washMode,
    required String payMethod,
  }) {
    final normId = machineId.toUpperCase();
    var matched = false;
    machines = [
      for (final m in machines)
        if (m.id.toUpperCase() == normId ||
            m.id.toUpperCase().contains(normId))
          (() {
            matched = true;
            return m.copyWith(
              status: MachineStatus.running,
              minutesRemaining: m.type == 'Dryer' ? 40 : 32,
              cycleName: '$washMode · Walk-In Kiosk',
              assignedOrderId: 'Kiosk · $payMethod',
            );
          })()
        else
          m,
    ];
    if (!matched && machines.isNotEmpty) {
      // Fallback: start first available machine
      for (var i = 0; i < machines.length; i++) {
        if (machines[i].status == MachineStatus.available) {
          final updated = List<LaundryMachine>.from(machines);
          updated[i] = updated[i].copyWith(
            status: MachineStatus.running,
            minutesRemaining: 32,
            cycleName: '$washMode · Walk-In Kiosk',
            assignedOrderId: 'Kiosk · $payMethod',
          );
          machines = updated;
          break;
        }
      }
    }
    sessionAddedRevenue += pricePhp;
    sessionAddedOrders += 1;
    sessionAddedKg += 8;
    sessionKioskRevenue += pricePhp;
    sessionKioskLoads += 1;
    if (payMethod == 'QR Ph') sessionGcashAdded += pricePhp;
    if (payMethod == 'Cash') sessionCodAdded += pricePhp;
    liveAlerts = [
      'Kiosk started $machineId ($washMode · ₱${pricePhp.round()} via $payMethod)',
      ...liveAlerts,
    ].take(12).toList();
    notifyListeners();
  }

  void cycleMachineState(String machineId) {
    machines = [
      for (final m in machines)
        if (m.id == machineId)
          m.status == MachineStatus.available
              ? m.copyWith(
                  status: MachineStatus.running,
                  minutesRemaining: 32,
                  assignedOrderId: '#TF-4095 · Walk-In',
                )
              : m.copyWith(
                  status: MachineStatus.available,
                  minutesRemaining: 0,
                  clearOrder: true,
                )
        else
          m,
    ];
    notifyListeners();
  }

  void updateOwnerEmail(String email) {
    ownerEmail = email.trim();
    notifyListeners();
  }

  void toggleStaffShift(String id) {
    staffRoster = [
      for (final s in staffRoster)
        if (s.id == id) s.copyWith(onShift: !s.onShift) else s,
    ];
    notifyListeners();
  }

  void addStaffMember({
    required String name,
    required String roleTitle,
    required String shift,
    required String email,
  }) {
    final nextNum = staffRoster.length + 2;
    staffRoster = [
      ...staffRoster,
      StaffMember(
        id: 'TF-STF-0$nextNum',
        name: name.trim(),
        email: email.trim(),
        roleTitle: roleTitle,
        shift: shift,
        onShift: true,
      ),
    ];
    notifyListeners();
  }

  void resolveClaim(String id) {
    careClaims = [
      for (final c in careClaims)
        if (c.id == id) c.copyWith(status: 'Resolved', resolved: true) else c,
    ];
    notifyListeners();
  }

  void updatePricingRates({
    required double washFold,
    required double express,
    required double dryClean,
    required double bedding,
  }) {
    rateWashFoldPerKg = washFold;
    rateExpressPerKg = express;
    rateDryCleanPiece = dryClean;
    rateBeddingPiece = bedding;
    notifyListeners();
  }

  void updateStaffAccessLimits({
    bool? lockRev,
    bool? ownerPin,
    bool? kioskCash,
  }) {
    if (lockRev != null) lockRevenuePricing = lockRev;
    if (ownerPin != null) requireOwnerPinRefunds = ownerPin;
    if (kioskCash != null) allowKioskCashDrawer = kioskCash;
    notifyListeners();
  }

  void setCapturedPhoto({
    Uint8List? stain,
    Uint8List? proof,
    Uint8List? avatar,
  }) {
    if (stain != null) stainPhotoBytes = stain;
    if (proof != null) proofPhotoBytes = proof;
    if (avatar != null) avatarPhotoBytes = avatar;
    notifyListeners();
  }

  void updateBackendConfig(BackendConfig config) {
    backendConfig = config;
    lastSyncStatus = 'Switched to ${config.mode.label}';
    notifyListeners();
  }

  Future<BackendSyncResult> testBackendConnection() async {
    final res = await _backend.healthCheck(backendConfig);
    lastSyncStatus = res.message;
    notifyListeners();
    return res;
  }

  Future<BackendSyncResult> authenticateUser({
    required String email,
    required String password,
    required String role,
  }) async {
    final res = await _backend.signIn(
      config: backendConfig,
      email: email,
      password: password,
      role: role,
    );
    lastSyncStatus = res.message;
    notifyListeners();
    return res;
  }

  Map<String, dynamic> toSnapshot() => {
        'isDark': isDarkMode,
        'portalSessionRole': _portalSessionRole,
        'selectedServiceId': selectedServiceId,
        'selectedPaymentMethod': selectedPaymentMethod,
        'appliedVoucherCode': appliedVoucherCode,
        'applicantStatus': applicantStatus,
        'applicantReviewNote': applicantReviewNote,
        'ownerEmail': ownerEmail,
        'rateWashFoldPerKg': rateWashFoldPerKg,
        'rateExpressPerKg': rateExpressPerKg,
        'rateDryCleanPiece': rateDryCleanPiece,
        'rateBeddingPiece': rateBeddingPiece,
        'driverPayoutMethod': driverPayoutMethod,
        'customerName': customerProfile.fullName,
        'customerEmail': customerProfile.email,
        'customerPhone': customerProfile.phone,
        'stainNotes': carePreference.stainNotes,
        'taggedStains': carePreference.taggedStains,
        'backendConfig': backendConfig.toJson(),
      };

  Future<void> hydrate() async {
    _hydrating = true;
    try {
      final snap = await _storage.loadSnapshot();
      if (snap == null) return;
      if (snap['isDark'] is bool) {
        _themeMode = (snap['isDark'] as bool) ? ThemeMode.dark : ThemeMode.light;
      }
      if (snap['portalSessionRole'] is String) {
        _portalSessionRole = snap['portalSessionRole'] as String;
      }
      if (snap['selectedServiceId'] is String) {
        selectedServiceId = snap['selectedServiceId'] as String;
      }
      if (snap['selectedPaymentMethod'] is String) {
        selectedPaymentMethod = snap['selectedPaymentMethod'] as String;
      }
      if (snap['appliedVoucherCode'] is String) {
        appliedVoucherCode = snap['appliedVoucherCode'] as String;
      }
      if (snap['applicantStatus'] is String) {
        applicantStatus = snap['applicantStatus'] as String;
      }
      if (snap['applicantReviewNote'] is String) {
        applicantReviewNote = snap['applicantReviewNote'] as String;
      }
      if (snap['ownerEmail'] is String) {
        ownerEmail = snap['ownerEmail'] as String;
      }
      if (snap['rateWashFoldPerKg'] is num) {
        rateWashFoldPerKg = (snap['rateWashFoldPerKg'] as num).toDouble();
      }
      if (snap['rateExpressPerKg'] is num) {
        rateExpressPerKg = (snap['rateExpressPerKg'] as num).toDouble();
      }
      if (snap['rateDryCleanPiece'] is num) {
        rateDryCleanPiece = (snap['rateDryCleanPiece'] as num).toDouble();
      }
      if (snap['rateBeddingPiece'] is num) {
        rateBeddingPiece = (snap['rateBeddingPiece'] as num).toDouble();
      }
      if (snap['driverPayoutMethod'] is String) {
        driverPayoutMethod = snap['driverPayoutMethod'] as String;
      }
      if (snap['customerName'] is String) {
        customerProfile = customerProfile.copyWith(
          fullName: snap['customerName'] as String,
          email: (snap['customerEmail'] as String?) ?? customerProfile.email,
          phone: (snap['customerPhone'] as String?) ?? customerProfile.phone,
        );
      }
      if (snap['stainNotes'] is String) {
        final rawStains = snap['taggedStains'];
        carePreference = carePreference.copyWith(
          stainNotes: snap['stainNotes'] as String,
          taggedStains: rawStains is List
              ? rawStains.map((e) => e.toString()).toList()
              : carePreference.taggedStains,
        );
      }
      if (snap['backendConfig'] is Map<String, dynamic>) {
        backendConfig = BackendConfig.fromJson(
          snap['backendConfig'] as Map<String, dynamic>,
        );
      }
      lastSyncStatus = 'Restored local state · ${backendConfig.mode.label}';
    } finally {
      _hydrating = false;
      super.notifyListeners();
    }
  }

  Future<void> resetLocalData() async {
    await _storage.clearSnapshot();
    _themeMode = ThemeMode.light;
    selectedServiceId = 'wash_fold';
    selectedPaymentMethod = 'gcash';
    appliedVoucherCode = null;
    applicantStatus = 'reupload';
    rateWashFoldPerKg = 45;
    rateExpressPerKg = 75;
    rateDryCleanPiece = 160;
    rateBeddingPiece = 220;
    stainPhotoBytes = null;
    proofPhotoBytes = null;
    avatarPhotoBytes = null;
    backendConfig = const BackendConfig();
    lastSyncStatus = 'Demo data reset cleanly';
    super.notifyListeners();
  }

  void setProductionRoleGuard(bool enabled) {
    productionRoleGuard = enabled;
    lastSyncStatus = enabled
        ? 'Production RBAC guard enabled (Role Hub hidden)'
        : 'Demo Role Hub enabled';
    notifyListeners();
  }

  void setAuthenticated(bool authed) {
    isAuthenticated = authed;
    notifyListeners();
  }

  void pushAlert(String message) {
    liveAlerts = [message, ...liveAlerts].take(12).toList();
    notifyListeners();
  }

  Future<void> flushPersistence() => _storage.flush();

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!_hydrating) {
      final snap = toSnapshot();
      _storage.saveSnapshot(snap);
      if (backendConfig.mode != BackendMode.localPersisted) {
        _backend.pushSnapshot(config: backendConfig, snapshot: snap);
      }
    }
  }

  @override
  void dispose() {
    _backend.dispose();
    paymentGateway.dispose();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
