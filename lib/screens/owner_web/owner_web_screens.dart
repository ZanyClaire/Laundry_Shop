import 'package:material_ui/material_ui.dart';
import '../../navigation/app_routes.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../widgets/tf_backend_sheet.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 38. Tide & Fold — Web & App Download (`tide_fold_web_app_download`)
class TideFoldWebAppDownloadScreen extends StatelessWidget {
  const TideFoldWebAppDownloadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    final heroLeft = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TfStatusPill(
          label: 'Pickup in 45 mins · Downtown & Midtown',
          color: c.brightCoral,
        ),
        const SizedBox(height: 14),
        Text(
          'Fresh laundry, folded right—booked from web or phone.',
          style: TideFoldTypography.display(context, size: 36),
        ),
        const SizedBox(height: 12),
        Text(
          'Schedule doorstep pickup, unlock self-service washers in-store, and track every garment from wash to drop-off in one calm workspace.',
          style: context.tfText.bodyLarge?.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            TfPrimaryButton(
              label: 'Schedule Pickup',
              fullWidth: false,
              onPressed: () =>
                  TfNav.go(context, AppRoutes.pickupDeliveryScheduler),
            ),
            TfOutlinedButton(
              label: 'Get Mobile App',
              icon: Icons.smartphone_rounded,
              fullWidth: false,
              onPressed: () => TfNav.go(context, AppRoutes.appLaunchIntro),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _HeroStat(
              value: '₱${state.rateWashFoldPerKg.round()}/kg',
              label: 'Wash & Fold',
            ),
            const _HeroStat(value: '2 hrs', label: 'Express Turnaround'),
            const _HeroStat(value: '4.9 ★', label: '12,400+ Local Orders'),
          ],
        ),
      ],
    );

    final heroRight = TfCard(
      padding: EdgeInsets.zero,
      borderRadius: 24,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Column(
          children: [
            TfPhotoBanner(
              height: 260,
              icon: Icons.checkroom_rounded,
              badgeText: 'Crisp Boutique Fold',
              label: 'Fresh cotton towels & pressed linen shirts',
              caption: 'Sorted by color · Hypoallergenic cold wash',
              accentColor: c.oceanBlue,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next pickup: Today 6:00 – 8:00 PM',
                          style: context.tfText.titleSmall,
                        ),
                        Text(
                          'Free reusable garment bag on first order',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TfStatusPill(label: '6 Slots Open', color: c.success),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final services = [
      (
        'Wash & Fold',
        '24-hour doorstep return',
        '₱${state.rateWashFoldPerKg.round()}/kg',
        'Sorted by color, washed cold with hypoallergenic detergent, and folded crisp.',
        AppRoutes.homeQuickOrder,
      ),
      (
        'Dry Cleaning',
        'Pressed & hung garments',
        'From ₱250',
        'Eco-solvent care for wool coats, tailored suits, and silk blouses.',
        AppRoutes.servicePricing,
      ),
      (
        'Self-Serve',
        'Tap-to-start machines',
        '₱120',
        'Check live washer availability and pay cashless by scanning the drum QR code.',
        AppRoutes.inStoreKiosk,
      ),
      (
        'Driver & Shop',
        'Live dispatch & intake',
        'Synced',
        'Route dispatch for drivers and tag-scan queues for store staff.',
        AppRoutes.driverDispatchRoute,
      ),
    ];

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Tide & Fold',
          subtitle: 'Web & App Download',
          currentRoute: AppRoutes.webAppDownload,
          leadingIcon: Icons.water_drop_rounded,
          extraActions: [
            FilledButton.icon(
              onPressed: () => TfNav.go(context, AppRoutes.appLaunchIntro),
              icon: const Icon(Icons.download_rounded, size: 17),
              label: const Text('Get App'),
            ),
          ],
        ),
        body: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 880;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: heroLeft),
                    const SizedBox(width: 32),
                    Expanded(child: heroRight),
                  ],
                )
              else ...[
                heroLeft,
                const SizedBox(height: 20),
                heroRight,
              ],
              const Divider(height: 44),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Built for every laundry routine',
                        style: TideFoldTypography.display(context, size: 26),
                      ),
                      Text(
                        'Doorstep pickup, in-store self-service machines, and real-time driver handoffs in one connected platform.',
                        style: context.tfText.bodySmall,
                      ),
                    ],
                  ),
                  TfStatusPill(
                    label: 'Same-Day Express',
                    icon: Icons.bolt_rounded,
                    color: c.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: wide ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: wide ? 1.15 : 1.05,
                children: services.map((s) {
                  return TfCard(
                    onTap: () => TfNav.go(context, s.$5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(s.$1,
                                  style: context.tfText.titleMedium,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            Text(
                              s.$3,
                              style: TideFoldTypography.mono(
                                context,
                                size: 12.5,
                                color: s.$3 == 'Synced'
                                    ? c.secondary
                                    : c.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(s.$2,
                            style: context.tfText.labelSmall
                                ?.copyWith(color: c.primary)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(s.$4, style: context.tfText.bodySmall),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              TfCard(
                tonal: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TfStatusPill(
                      label: 'Download from the Web App',
                      icon: Icons.install_mobile_rounded,
                      color: c.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Take Tide & Fold in your pocket—or install straight from your browser.',
                      style: TideFoldTypography.display(context, size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Book pickups in two taps, get live cycle alerts when your dryer finishes, and unlock in-store machines without carrying coins.',
                      style: context.tfText.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        TfPrimaryButton(
                          label: 'Download for iOS',
                          icon: Icons.phone_iphone_rounded,
                          fullWidth: false,
                          onPressed: () =>
                              TfNav.go(context, AppRoutes.appLaunchIntro),
                        ),
                        TfOutlinedButton(
                          label: 'Download for Android',
                          icon: Icons.android_rounded,
                          fullWidth: false,
                          onPressed: () =>
                              TfNav.go(context, AppRoutes.appLaunchIntro),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              TfNav.go(context, AppRoutes.homeQuickOrder),
                          icon: const Icon(Icons.install_desktop_rounded,
                              size: 18),
                          label: const Text('Install Web App (PWA)'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TfCard(
                      onTap: () => TfNav.go(context, AppRoutes.inStoreKiosk),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Downtown Hub',
                                    style: context.tfText.titleSmall),
                                Text(
                                  '4 Washers · 2 Dryers open',
                                  style: TideFoldTypography.mono(context,
                                      size: 12),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.qr_code_2_rounded,
                              size: 32, color: c.primary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Tide & Fold Laundry Co. · Open daily 6:00 AM – 11:00 PM',
                style: context.tfText.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TideFoldTypography.mono(context, size: 18)),
        Text(label, style: context.tfText.labelSmall),
      ],
    );
  }
}

/// 39. Shop Owner Sign In (`shop_owner_sign_in`)
class ShopOwnerSignInScreen extends StatefulWidget {
  const ShopOwnerSignInScreen({super.key});

  @override
  State<ShopOwnerSignInScreen> createState() => _ShopOwnerSignInScreenState();
}

class _ShopOwnerSignInScreenState extends State<ShopOwnerSignInScreen> {
  final _emailCtrl = TextEditingController(text: 'owner@tidefold.app');
  final _passCtrl = TextEditingController(text: '••••••••••••');
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TfStatusPill(
          label: 'Pre-Registered Owner Access',
          color: c.primary,
          showDot: false,
        ),
        const SizedBox(height: 14),
        Text(
          'Manage Downtown Hub sales, fleet & customers',
          style: TideFoldTypography.display(context, size: 32),
        ),
        const SizedBox(height: 10),
        Text(
          'Sign in with your pre-registered owner email to review daily, monthly, and annual revenue, approve new drivers, and update your owner email anytime.',
          style: context.tfText.bodyLarge?.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(
              child: TfMetricCard(
                label: "Today's gross sales",
                value: '₱18,450',
                icon: Icons.payments_rounded,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: TfMetricCard(
                label: 'Active fleet & claims',
                value: '4 drivers · 2 claims',
                icon: Icons.local_shipping_rounded,
              ),
            ),
          ],
        ),
      ],
    );

    final right = TfCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Owner sign in',
              style: TideFoldTypography.display(context, size: 24)),
          const SizedBox(height: 4),
          Text('Pre-registered account · Change email inside Owner Settings',
              style: context.tfText.bodySmall),
          const SizedBox(height: 18),
          Text('Owner email', style: context.tfText.labelMedium),
          const SizedBox(height: 6),
          TextField(controller: _emailCtrl),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Password', style: context.tfText.labelMedium),
              InkWell(
                onTap: () => TfNav.push(context, AppRoutes.forgotPassword),
                child: Text(
                  'Forgot password?',
                  style: context.tfText.labelSmall?.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _passCtrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TfPrimaryButton(
            label: 'Sign In to Owner Console',
            onPressed: () {
              state.setPortalSessionRole('owner');
              TfNav.go(context, AppRoutes.shopOwnerRevenueOps);
            },
          ),
          const Divider(height: 28),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: () {
                  state.setPortalSessionRole('owner');
                  TfNav.go(context, AppRoutes.ownerDriverCustomerMonitor);
                },
                child: const Text('Drivers & Customers Monitor'),
              ),
              TextButton(
                onPressed: () =>
                    TfNav.go(context, AppRoutes.shopStaffIntakeQueue),
                child: Text('Staff Intake Queue',
                    style: TextStyle(color: c.onSurfaceVariant)),
              ),
            ],
          ),
        ],
      ),
    );

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Tide & Fold',
          subtitle: 'Owner & Hub Management Portal',
          currentRoute: AppRoutes.shopOwnerSignIn,
          leadingIcon: Icons.water_drop_rounded,
        ),
        body: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 820;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 32),
                      Expanded(child: right),
                    ],
                  )
                else ...[
                  left,
                  const SizedBox(height: 20),
                  right,
                ],
                const SizedBox(height: 26),
                Text(
                  'Tide & Fold Downtown Hub · Pre-registered owner portal',
                  style: context.tfText.labelSmall,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// 40. Shop Owner Revenue & Ops Summary (`shop_owner_revenue_ops_summary`)
class ShopOwnerRevenueOpsSummaryScreen extends StatefulWidget {
  const ShopOwnerRevenueOpsSummaryScreen({super.key});

  @override
  State<ShopOwnerRevenueOpsSummaryScreen> createState() =>
      _ShopOwnerRevenueOpsSummaryScreenState();
}

class _ShopOwnerRevenueOpsSummaryScreenState
    extends State<ShopOwnerRevenueOpsSummaryScreen> {
  String _period = 'Today';

  static const _periodData = {
    'Today': (
      gross: '₱18,450',
      trend: '+14% vs daily avg',
      kg: '364 kg',
      orders: '48 completed orders',
      chartTitle: 'Hourly sales trend',
      peak: 'Peak window: 4 PM – 6 PM (₱4,820)',
      avgTicket: '₱384 / order',
      labels: ['8a', '10a', '12p', '2p', '4p', '6p', '8p'],
      values: [1400.0, 2300.0, 2800.0, 2100.0, 4820.0, 3400.0, 1630.0],
      peakIdx: 4,
      rows: [
        ('Wash & Fold (Standard)', '22', '186 kg', '₱380', '₱8,360'),
        ('Express 3-Hour', '9', '64 kg', '₱475', '₱4,280'),
        ('Dry Clean & Delicates', '6', '18 pcs', '₱415', '₱2,490'),
        ('In-Store Self-Service', '11', '114 kg', '₱302', '₱3,320'),
      ],
    ),
    'This Week': (
      gross: '₱118,920',
      trend: '+19% vs last week',
      kg: '2,410 kg',
      orders: '312 completed orders',
      chartTitle: 'Daily sales trend',
      peak: 'Peak day: Saturday (₱22,840)',
      avgTicket: '₱381 / order',
      labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      values: [13200.0, 15800.0, 14500.0, 16900.0, 18400.0, 22840.0, 17280.0],
      peakIdx: 5,
      rows: [
        ('Wash & Fold (Standard)', '146', '1,240 kg', '₱378', '₱55,180'),
        ('Express 3-Hour', '58', '412 kg', '₱472', '₱27,370'),
        ('Dry Clean & Delicates', '39', '116 pcs', '₱418', '₱16,300'),
        ('In-Store Self-Service', '69', '758 kg', '₱291', '₱20,070'),
      ],
    ),
    'This Month': (
      gross: '₱486,200',
      trend: '+18% vs Oct',
      kg: '9,640 kg',
      orders: '1,248 completed orders',
      chartTitle: 'Monthly sales trend (Nov)',
      peak: 'Peak stretch: Nov 21 – 24 (₱84,500)',
      avgTicket: '₱390 / order',
      labels: ['N1-4', 'N5-8', 'N9-12', 'N13-16', 'N17-20', 'N21-24', 'N25-28'],
      values: [58000.0, 64000.0, 61000.0, 72000.0, 76000.0, 84500.0, 70700.0],
      peakIdx: 5,
      rows: [
        ('Wash & Fold (Standard)', '584', '4,980 kg', '₱382', '₱223,080'),
        ('Express 3-Hour', '232', '1,650 kg', '₱478', '₱110,900'),
        ('Dry Clean & Delicates', '156', '468 pcs', '₱425', '₱66,300'),
        ('In-Store Self-Service', '276', '3,010 kg', '₱311', '₱85,920'),
      ],
    ),
    'This Year': (
      gross: '₱5,640,800',
      trend: '+24% YoY (2026)',
      kg: '112,800 kg',
      orders: '14,620 completed orders',
      chartTitle: 'Annual sales trend (2026)',
      peak: 'Peak month: October (₱524,600)',
      avgTicket: '₱386 / order',
      labels: ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov'],
      values: [390000.0, 425000.0, 448000.0, 462000.0, 495000.0, 524600.0, 486200.0],
      peakIdx: 5,
      rows: [
        ('Wash & Fold (Standard)', '6,840', '58,200 kg', '₱380', '₱2,599,200'),
        ('Express 3-Hour', '2,710', '19,300 kg', '₱476', '₱1,289,960'),
        ('Dry Clean & Delicates', '1,820', '5,460 pcs', '₱422', '₱768,040'),
        ('In-Store Self-Service', '3,250', '35,300 kg', '₱303', '₱983,600'),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final d = _periodData[_period]!;
    final isStaffBlocked = state.portalSessionRole == 'staff';

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Daily Revenue & Ops Summary',
          subtitle: 'Downtown Hub · Nov 28, 2026',
          currentRoute: AppRoutes.shopOwnerRevenueOps,
          backFallbackRoute: AppRoutes.liveWasherDryerBoard,
          extraActions: [
            if (MediaQuery.sizeOf(context).width > 760) ...[
              TfOutlinedButton(
                label: 'Floor Queue',
                icon: Icons.storefront_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () =>
                    TfNav.go(context, AppRoutes.shopStaffIntakeQueue),
              ),
              const SizedBox(width: 6),
              TfOutlinedButton(
                label: 'Drivers & Customers',
                icon: Icons.group_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () =>
                    TfNav.go(context, AppRoutes.ownerDriverCustomerMonitor),
              ),
              const SizedBox(width: 6),
              TfOutlinedButton(
                label: 'Account',
                icon: Icons.manage_accounts_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () =>
                    TfNav.go(context, AppRoutes.staffOwnerSettings),
              ),
            ],
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (isStaffBlocked) ...[
              TfCard(
                tonal: true,
                borderColor: c.secondary,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(Icons.lock_rounded, color: c.secondary),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Owner-only view · Staff session detected',
                            style: context.tfText.titleSmall
                                ?.copyWith(color: c.secondary),
                          ),
                          Text(
                            'Revenue, payouts, and staff permission limits are restricted to pre-registered Owner accounts.',
                            style: context.tfText.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TfOutlinedButton(
                      label: 'Back to Staff Queue',
                      fullWidth: false,
                      compact: true,
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.shopStaffIntakeQueue),
                    ),
                    TfPrimaryButton(
                      label: 'Switch to Owner',
                      fullWidth: false,
                      onPressed: () => state.setPortalSessionRole('owner'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Period Switcher + Quick Links
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 6,
                  children: _periodData.keys.map((p) {
                    final active = _period == p;
                    return ChoiceChip(
                      label: Text(p),
                      selected: active,
                      labelStyle: TextStyle(
                        color: active ? Colors.white : c.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _period = p),
                    );
                  }).toList(),
                ),
                if (MediaQuery.sizeOf(context).width <= 760)
                  ActionChip(
                    avatar: const Icon(Icons.group_rounded, size: 16),
                    label: const Text('Drivers & Customers'),
                    onPressed: () =>
                        TfNav.go(context, AppRoutes.ownerDriverCustomerMonitor),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // KPI Strip
            LayoutBuilder(builder: (context, box) {
              final cols = box.maxWidth >= 820 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: cols == 4 ? 1.85 : 1.5,
                children: [
                  TfMetricCard(
                    label: 'Gross revenue',
                    value: d.gross,
                    trendLabel: d.trend,
                    accentColor: c.success,
                  ),
                  TfMetricCard(
                    label: 'Laundry processed',
                    value: d.kg,
                    subtitle: d.orders,
                  ),
                  TfMetricCard(
                    label: 'On-time delivery',
                    value: '98.2%',
                    subtitle: 'Avg 2h 18m turnaround',
                    accentColor: c.primary,
                  ),
                  TfMetricCard(
                    label: 'Weekly plan members',
                    value: '34',
                    trendLabel: '₱10,880/wk',
                    accentColor: c.primary,
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),

            // Payment Split & Channel Mix
            LayoutBuilder(builder: (context, box) {
              final wide = box.maxWidth >= 820;
              final paymentCard = TfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment method split',
                        style: context.tfText.titleMedium),
                    const SizedBox(height: 14),
                    _SplitBar(
                      label: 'GCash (QR Ph)',
                      value: '₱9,840 · 53%',
                      fraction: 0.53,
                      color: c.primary,
                    ),
                    const SizedBox(height: 10),
                    _SplitBar(
                      label: 'Maya Wallet',
                      value: '₱5,120 · 28%',
                      fraction: 0.28,
                      color: c.oceanBlue,
                    ),
                    const SizedBox(height: 10),
                    _SplitBar(
                      label: 'Cash on Delivery (COD)',
                      value: '₱3,490 · 19%',
                      fraction: 0.19,
                      color: c.outline,
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('COD cash reconciliation',
                                  style: context.tfText.titleSmall),
                              Text(
                                '₱2,200 remitted · ₱1,290 with Marcus R. (#D-12)',
                                style: context.tfText.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        TfStatusPill(label: '63% settled', color: c.warning),
                      ],
                    ),
                  ],
                ),
              );

              final channelCard = TfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Channel & service mix',
                        style: context.tfText.titleMedium),
                    const SizedBox(height: 12),
                    TfCard(
                      tonal: true,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mobile Pickup & Delivery',
                                    style: context.tfText.titleSmall),
                                Text('31 orders · Wash & Fold',
                                    style: context.tfText.bodySmall),
                              ],
                            ),
                          ),
                          Text('₱12,640',
                              style: TideFoldTypography.mono(context, size: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TfCard(
                      tonal: true,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('In-Store Self-Service Kiosk',
                                    style: context.tfText.titleSmall),
                                Text('17 loads · Walk-in',
                                    style: context.tfText.bodySmall),
                              ],
                            ),
                          ),
                          Text('₱5,810',
                              style: TideFoldTypography.mono(context, size: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: paymentCard),
                    const SizedBox(width: 14),
                    Expanded(flex: 5, child: channelCard),
                  ],
                );
              }
              return Column(
                children: [
                  paymentCard,
                  const SizedBox(height: 14),
                  channelCard,
                ],
              );
            }),
            const SizedBox(height: 16),

            // Sales Trend Bar Chart + Service Matrix
            LayoutBuilder(builder: (context, box) {
              final wide = box.maxWidth >= 880;
              final chartCard = TfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.chartTitle,
                                  style: context.tfText.titleMedium),
                              Text(d.peak, style: context.tfText.labelSmall),
                            ],
                          ),
                        ),
                        TfStatusPill(
                          label: d.trend.split(' ').first,
                          color: c.success,
                          showDot: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TfBarChart(
                      labels: d.labels,
                      values: d.values,
                      highlightIndex: d.peakIdx,
                    ),
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Avg ticket size', style: context.tfText.bodySmall),
                        Text(d.avgTicket,
                            style: TideFoldTypography.mono(context, size: 13)),
                      ],
                    ),
                  ],
                ),
              );

              final matrixCard = TfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Service & sales matrix',
                        style: context.tfText.titleMedium),
                    Text('Revenue breakdown by service tier and volume',
                        style: context.tfText.bodySmall),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 18,
                        headingRowHeight: 36,
                        dataRowMinHeight: 42,
                        dataRowMaxHeight: 48,
                        columns: const [
                          DataColumn(label: Text('Service')),
                          DataColumn(label: Text('Orders')),
                          DataColumn(label: Text('Volume')),
                          DataColumn(label: Text('Avg')),
                          DataColumn(label: Text('Sales')),
                        ],
                        rows: d.rows.map((r) {
                          return DataRow(cells: [
                            DataCell(Text(r.$1,
                                style: context.tfText.titleSmall)),
                            DataCell(Text(r.$2,
                                softWrap: false,
                                style: TideFoldTypography.mono(context,
                                    size: 12.5))),
                            DataCell(Text(r.$3,
                                softWrap: false,
                                style: TideFoldTypography.mono(context,
                                    size: 12.5))),
                            DataCell(Text(r.$4,
                                softWrap: false,
                                style: TideFoldTypography.mono(context,
                                    size: 12.5))),
                            DataCell(Text(
                              r.$5,
                              softWrap: false,
                              style: TideFoldTypography.mono(
                                context,
                                size: 13,
                                color: c.primary,
                              ),
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: chartCard),
                    const SizedBox(width: 14),
                    Expanded(flex: 7, child: matrixCard),
                  ],
                );
              }
              return Column(
                children: [
                  chartCard,
                  const SizedBox(height: 14),
                  matrixCard,
                ],
              );
            }),
            const SizedBox(height: 16),

            // Staff access limits & shift control
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Staff access limits & shift control',
                              style: context.tfText.titleMedium),
                          Text(
                            'Owner-only permissions separating floor operations from revenue, pricing & payouts',
                            style: context.tfText.bodySmall,
                          ),
                        ],
                      ),
                      TfStatusPill(
                        label: 'Policy synced to floor terminals',
                        color: c.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: state.lockRevenuePricing,
                    title: const Text('Lock revenue & pricing'),
                    subtitle: const Text(
                        'Hide sales, claims & driver payouts from Staff'),
                    onChanged: (v) =>
                        state.updateStaffAccessLimits(lockRev: v ?? true),
                  ),
                  CheckboxListTile(
                    value: state.requireOwnerPinRefunds,
                    title: const Text('Owner PIN for refunds'),
                    subtitle: const Text('Require Owner approval for COD voids'),
                    onChanged: (v) =>
                        state.updateStaffAccessLimits(ownerPin: v ?? true),
                  ),
                  CheckboxListTile(
                    value: state.allowKioskCashDrawer,
                    title: const Text('Allow Kiosk cash drawer'),
                    subtitle: const Text(
                        'Permit Shift Lead to reconcile walk-in cash'),
                    onChanged: (v) =>
                        state.updateStaffAccessLimits(kioskCash: v ?? false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String value;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: context.tfText.bodySmall),
            Text(value, style: TideFoldTypography.mono(context, size: 12.5)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            backgroundColor: c.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

/// 41. Owner Driver & Customer Monitor (`owner_driver_customer_monitor`)
class OwnerDriverCustomerMonitorScreen extends StatefulWidget {
  const OwnerDriverCustomerMonitorScreen({super.key});

  @override
  State<OwnerDriverCustomerMonitorScreen> createState() =>
      _OwnerDriverCustomerMonitorScreenState();
}

class _OwnerDriverCustomerMonitorScreenState
    extends State<OwnerDriverCustomerMonitorScreen> {
  int _tab = 0; // 0 Drivers, 1 Staff, 2 Customers, 3 Claims, 4 Pricing
  bool _showEmailDrawer = false;
  bool _showAddStaff = false;
  bool _showReviewDrawer = false;
  bool _reviewIsReject = false;
  bool _ratesSaved = false;

  final _newOwnerEmailCtrl =
      TextEditingController(text: 'elena.santos@tidefold.app');
  final _ownerOtpCtrl = TextEditingController(text: '849210');
  final _reviewNoteCtrl = TextEditingController(
    text: 'Glare on license front — please retake in bright light',
  );
  final _staffNameCtrl = TextEditingController();
  final _staffEmailCtrl = TextEditingController();
  String _staffRole = 'Front Desk & Intake';
  String _staffShift = '7:00 AM – 4:00 PM';

  late TextEditingController _rateWashCtrl;
  late TextEditingController _rateExpCtrl;
  late TextEditingController _rateDryCtrl;
  late TextEditingController _rateBedCtrl;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      final state = AppStateScope.of(context);
      _rateWashCtrl =
          TextEditingController(text: state.rateWashFoldPerKg.round().toString());
      _rateExpCtrl =
          TextEditingController(text: state.rateExpressPerKg.round().toString());
      _rateDryCtrl =
          TextEditingController(text: state.rateDryCleanPiece.round().toString());
      _rateBedCtrl =
          TextEditingController(text: state.rateBeddingPiece.round().toString());
      _inited = true;
    }
  }

  @override
  void dispose() {
    _newOwnerEmailCtrl.dispose();
    _ownerOtpCtrl.dispose();
    _reviewNoteCtrl.dispose();
    _staffNameCtrl.dispose();
    _staffEmailCtrl.dispose();
    _rateWashCtrl.dispose();
    _rateExpCtrl.dispose();
    _rateDryCtrl.dispose();
    _rateBedCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final pendingCount = state.applicantStatus == 'pending' ||
            state.applicantStatus == 'reupload'
        ? 1
        : 0;
    final openClaims = state.careClaims.where((cl) => !cl.resolved).length;

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Drivers, Customers & Owner Account',
          subtitle: 'Downtown Hub · Pre-registered owner console',
          currentRoute: AppRoutes.ownerDriverCustomerMonitor,
          backFallbackRoute: AppRoutes.shopOwnerRevenueOps,
          extraActions: [
            TfOutlinedButton(
              label: 'Account',
              icon: Icons.manage_accounts_rounded,
              fullWidth: false,
              compact: true,
              onPressed: () =>
                  TfNav.go(context, AppRoutes.staffOwnerSettings),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Pre-registered owner card
            TfCard(
              child: Column(
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.admin_panel_settings_rounded,
                                color: c.onPrimary),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('${state.ownerName} · Shop Owner',
                                      style: context.tfText.titleMedium),
                                  const SizedBox(width: 8),
                                  TfStatusPill(
                                    label: 'Pre-registered',
                                    color: c.primary,
                                    showDot: false,
                                  ),
                                ],
                              ),
                              Text('Account email: ${state.ownerEmail}',
                                  style: context.tfText.bodySmall),
                            ],
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => setState(() {
                              _tab = 1;
                              _showAddStaff = true;
                            }),
                            icon: const Icon(Icons.person_add_rounded, size: 17),
                            label: const Text('Add New Staff'),
                          ),
                          TfOutlinedButton(
                            label: 'Change Owner Email',
                            icon: Icons.mail_rounded,
                            fullWidth: false,
                            compact: true,
                            onPressed: () => setState(
                                () => _showEmailDrawer = !_showEmailDrawer),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_showEmailDrawer) ...[
                    const Divider(height: 22),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _newOwnerEmailCtrl,
                            decoration: const InputDecoration(
                              labelText: 'New owner email',
                              isDense: true,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: TextField(
                            controller: _ownerOtpCtrl,
                            style: TideFoldTypography.mono(context),
                            decoration: const InputDecoration(
                              labelText: 'Verification code',
                              isDense: true,
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: () {
                            state.updateOwnerEmail(_newOwnerEmailCtrl.text);
                            setState(() => _showEmailDrawer = false);
                          },
                          child: const Text('Update Email'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4 KPI Cards
            LayoutBuilder(builder: (context, box) {
              final cols = box.maxWidth >= 780 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: cols == 4 ? 1.9 : 1.5,
                children: [
                  TfMetricCard(
                    label: 'Active drivers',
                    value: pendingCount == 0 ? '4 / 4' : '3 / 4',
                    subtitle: '$pendingCount pending approval',
                  ),
                  TfMetricCard(
                    label: 'Active pickups now',
                    value: '14',
                    subtitle: 'All routes on schedule',
                    accentColor: c.primary,
                  ),
                  TfMetricCard(
                    label: 'Registered customers',
                    value: '428',
                    trendLabel: '34 Tide+',
                    accentColor: c.primary,
                  ),
                  TfMetricCard(
                    label: 'Customer care flags',
                    value: '$openClaims',
                    subtitle: 'Collar stain note · #TF-4082',
                    accentColor: c.warning,
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),

            // 5 Tab Switcher
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in [
                    (0, 'Drivers (4)'),
                    (1, 'Staff (${state.staffRoster.length})'),
                    (2, 'Customers (428)'),
                    (3, 'Claims ($openClaims)'),
                    (4, 'Pricing'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _tab == item.$1,
                        labelStyle: TextStyle(
                          color: _tab == item.$1 ? Colors.white : c.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _tab = item.$1),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (_tab == 0) _buildDriversPanel(context, state),
            if (_tab == 1) _buildStaffPanel(context, state),
            if (_tab == 2) _buildCustomersPanel(context),
            if (_tab == 3) _buildClaimsPanel(context, state),
            if (_tab == 4) _buildPricingPanel(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildDriversPanel(BuildContext context, AppState state) {
    final c = context.tfColors;
    final appStatus = state.applicantStatus;

    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TfSectionHeader(
            title: 'Driver fleet & onboarding',
            trailingText: 'Open Driver Sign-Up Form',
            onTrailingTap: () =>
                TfNav.push(context, AppRoutes.driverRegistration),
          ),
          const Divider(height: 22),
          for (final d in const [
            (
              'Marcus Reyes',
              'Van · NGR 4821 · 4.9 ★ · GCash',
              'Makati North Route · 6 stops left',
              'On Route',
              'Track Route',
            ),
            (
              'Jeric Dela Cruz',
              'Moto · 712-UQX · 4.8 ★',
              'BGC Express Zone · 4 stops left',
              'On Route',
              'Track Route',
            ),
            (
              'Paolo Villanueva',
              'Van · NBA 9032 · 4.9 ★',
              'Downtown Hub Standby · 12 trips today',
              'Available',
              'Assign Batch',
            ),
          ]) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(d.$1, style: context.tfText.titleSmall),
              subtitle: Text('${d.$2}\n${d.$3}'),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TfStatusPill(label: d.$4, color: c.success),
                  TfOutlinedButton(
                    label: d.$5,
                    fullWidth: false,
                    compact: true,
                    onPressed: () =>
                        TfNav.go(context, AppRoutes.driverDispatchRoute),
                  ),
                ],
              ),
            ),
            const Divider(),
          ],

          // Carlo Mendoza Applicant Review Row
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Carlo Mendoza · New Applicant',
                            style: context.tfText.titleSmall),
                        Text(
                          'Van · NGR 4821 · License N04-18-029411 · 4 verification photos attached',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                    TfStatusPill(
                      label: switch (appStatus) {
                        'approved' => 'Approved · Active',
                        'rejected' => 'Rejected',
                        'reupload' => 'Re-upload Requested',
                        _ => 'Pending Approval',
                      },
                      color: switch (appStatus) {
                        'approved' => c.success,
                        'rejected' => c.error,
                        _ => c.secondary,
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final doc in [
                      'Vehicle · Van',
                      'Plate · NGR 4821',
                      'License · Front',
                      'License · Back',
                    ])
                      ActionChip(
                        avatar: const Icon(Icons.photo_rounded, size: 16),
                        label: Text(doc),
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(doc),
                              content: TfPhotoBanner(
                                height: 180,
                                icon: Icons.verified_user_rounded,
                                label: doc,
                                caption: 'Carlo Mendoza · Verification Photo',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TfOutlinedButton(
                      label: 'Request Re-upload',
                      fullWidth: false,
                      compact: true,
                      onPressed: () => setState(() {
                        _showReviewDrawer = true;
                        _reviewIsReject = false;
                        _reviewNoteCtrl.text =
                            'Glare on license front — please retake in bright light';
                      }),
                    ),
                    TfOutlinedButton(
                      label: 'Reject',
                      fullWidth: false,
                      compact: true,
                      onPressed: () => setState(() {
                        _showReviewDrawer = true;
                        _reviewIsReject = true;
                        _reviewNoteCtrl.text =
                            'Expired or mismatched license details';
                      }),
                    ),
                    FilledButton(
                      onPressed: () {
                        state.setApplicantReview(status: 'approved');
                        setState(() => _showReviewDrawer = false);
                      },
                      child: const Text('Approve Driver'),
                    ),
                  ],
                ),
                if (_showReviewDrawer) ...[
                  const SizedBox(height: 12),
                  TfCard(
                    tonal: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _reviewIsReject
                              ? 'Rejection reason'
                              : 'Re-upload instruction for Carlo',
                          style: context.tfText.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        TextField(controller: _reviewNoteCtrl),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  setState(() => _showReviewDrawer = false),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    _reviewIsReject ? c.error : c.primary,
                              ),
                              onPressed: () {
                                state.setApplicantReview(
                                  status:
                                      _reviewIsReject ? 'rejected' : 'reupload',
                                  note: _reviewNoteCtrl.text.trim(),
                                );
                                setState(() => _showReviewDrawer = false);
                              },
                              child: Text(_reviewIsReject
                                  ? 'Confirm Reject'
                                  : 'Send Re-upload Request'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffPanel(BuildContext context, AppState state) {
    final c = context.tfColors;
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TfSectionHeader(
            title: 'Shop staff roster & shifts',
            trailingWidget: FilledButton.icon(
              onPressed: () => setState(() => _showAddStaff = !_showAddStaff),
              icon: const Icon(Icons.person_add_rounded, size: 16),
              label: const Text('Add Staff Member'),
            ),
          ),
          if (_showAddStaff) ...[
            const SizedBox(height: 12),
            TfCard(
              tonal: true,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _staffNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            hintText: 'e.g. Marco Tan',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _staffEmailCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Staff email',
                            hintText: 'marco@tidefold.app',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _staffRole,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                                value: 'Front Desk & Intake',
                                child: Text('Front Desk & Intake')),
                            DropdownMenuItem(
                                value: 'Washer & Dryer Tech',
                                child: Text('Washer & Dryer Tech')),
                            DropdownMenuItem(
                                value: 'QC & Folding',
                                child: Text('QC & Folding')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _staffRole = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _staffShift,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                                value: '7:00 AM – 4:00 PM',
                                child: Text('7:00 AM – 4:00 PM')),
                            DropdownMenuItem(
                                value: '10:00 AM – 7:00 PM',
                                child: Text('10:00 AM – 7:00 PM')),
                            DropdownMenuItem(
                                value: '1:00 PM – 10:00 PM',
                                child: Text('1:00 PM – 10:00 PM')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _staffShift = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () {
                        if (_staffNameCtrl.text.trim().isEmpty) return;
                        state.addStaffMember(
                          name: _staffNameCtrl.text,
                          roleTitle: _staffRole,
                          shift: _staffShift,
                          email: _staffEmailCtrl.text.trim().isEmpty
                              ? 'staff.new@tidefold.app'
                              : _staffEmailCtrl.text,
                        );
                        _staffNameCtrl.clear();
                        _staffEmailCtrl.clear();
                        setState(() => _showAddStaff = false);
                      },
                      child: const Text('Create Staff'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 22),
          for (final s in state.staffRoster)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${s.name} · ${s.id}',
                  style: context.tfText.titleSmall),
              subtitle: Text('${s.email}\n${s.roleTitle} · ${s.shift}'),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TfStatusPill(
                    label: s.onShift ? 'On Shift' : 'Off Shift',
                    color: s.onShift ? c.success : c.outline,
                  ),
                  TfOutlinedButton(
                    label: s.onShift ? 'End Shift' : 'Start Shift',
                    fullWidth: false,
                    compact: true,
                    onPressed: () => state.toggleStaffShift(s.id),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomersPanel(BuildContext context) {
    final c = context.tfColors;
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TfSectionHeader(
            title: 'Customer accounts & order activity',
            trailingText: '428 registered',
          ),
          const Divider(height: 22),
          for (final cust in const [
            (
              'Maya Lin',
              '+63 917 ••• 4829 · Tide+ Weekly Plan',
              'Last order #TF-4095 · ₱360',
              'Active · 14 orders',
            ),
            (
              'Liam K.',
              '+63 917 ••• 1192 · Express 3-Hour',
              'Last order #TF-4085 · ₱490',
              'Active · 6 orders',
            ),
            (
              'Priya S.',
              '+63 918 ••• 3304 · Wash & Fold',
              'Last order #TF-4079 · ₱740',
              'Ready · 9 orders',
            ),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(cust.$1, style: context.tfText.titleSmall),
              subtitle: Text('${cust.$2}\n${cust.$3}'),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TfStatusPill(label: cust.$4, color: c.primary),
                  TfOutlinedButton(
                    label: 'View Queue',
                    fullWidth: false,
                    compact: true,
                    onPressed: () =>
                        TfNav.go(context, AppRoutes.shopStaffIntakeQueue),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildClaimsPanel(BuildContext context, AppState state) {
    final c = context.tfColors;
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TfSectionHeader(title: 'Lost & found and care claims'),
          const Divider(height: 22),
          for (final cl in state.careClaims)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${cl.orderId} · ${cl.customerName} (${cl.category})',
                  style: context.tfText.titleSmall),
              subtitle: Text('${cl.summary}\n${cl.detail}'),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TfStatusPill(
                    label: cl.status,
                    color: cl.resolved ? c.success : c.warning,
                  ),
                  FilledButton(
                    onPressed:
                        cl.resolved ? null : () => state.resolveClaim(cl.id),
                    child: Text(cl.resolved ? 'Closed' : 'Mark Resolved'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPricingPanel(BuildContext context, AppState state) {
    final c = context.tfColors;
    return TfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TfSectionHeader(
            title: 'Service catalog & ₱/kg rates',
            trailingWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_ratesSaved) ...[
                  Text('Rates saved',
                      style: context.tfText.labelSmall
                          ?.copyWith(color: c.success)),
                  const SizedBox(width: 8),
                ],
                FilledButton(
                  onPressed: () {
                    state.updatePricingRates(
                      washFold: double.tryParse(_rateWashCtrl.text) ?? 45,
                      express: double.tryParse(_rateExpCtrl.text) ?? 75,
                      dryClean: double.tryParse(_rateDryCtrl.text) ?? 160,
                      bedding: double.tryParse(_rateBedCtrl.text) ?? 220,
                    );
                    setState(() => _ratesSaved = true);
                  },
                  child: const Text('Save Rates'),
                ),
              ],
            ),
          ),
          const Divider(height: 22),
          for (final row in [
            ('Wash & Fold', 'Everyday clothes · 4 kg minimum', 'per kg', _rateWashCtrl),
            ('Express 3-Hour', 'Priority washer & dryer lane', 'per kg', _rateExpCtrl),
            ('Delicates & Dry Clean', 'Barong, blazers & silk', 'per piece', _rateDryCtrl),
            ('Comforter & Bedding', 'Heavy-load sanitize cycle', 'per piece', _rateBedCtrl),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(row.$1, style: context.tfText.titleSmall),
                        Text('${row.$2} · Unit: ${row.$3}',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: row.$4,
                      keyboardType: TextInputType.number,
                      style: TideFoldTypography.mono(context),
                      decoration: const InputDecoration(
                        prefixText: '₱ ',
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 42. Staff & Owner Account Settings (`staff_owner_account_settings`)
class StaffOwnerAccountSettingsScreen extends StatefulWidget {
  const StaffOwnerAccountSettingsScreen({super.key});

  @override
  State<StaffOwnerAccountSettingsScreen> createState() =>
      _StaffOwnerAccountSettingsScreenState();
}

class _StaffOwnerAccountSettingsScreenState
    extends State<StaffOwnerAccountSettingsScreen> {
  String _roleTab = 'Staff';
  bool _saved = false;
  final _nameCtrl = TextEditingController(text: 'Elena Cruz');
  final _phoneCtrl = TextEditingController(text: '+63 917 555 0175');
  final _emailCtrl = TextEditingController(text: 'elena.cruz@tidefold.app');
  final _branchCtrl = TextEditingController(text: 'Downtown Hub');
  final _pinCtrl = TextEditingController();

  void _switchTab(String role) {
    setState(() {
      _roleTab = role;
      _saved = false;
      if (role == 'Staff') {
        _nameCtrl.text = 'Elena Cruz';
        _phoneCtrl.text = '+63 917 555 0175';
        _emailCtrl.text = 'elena.cruz@tidefold.app';
      } else {
        _nameCtrl.text = 'Daniel Tan';
        _phoneCtrl.text = '+63 917 555 0101';
        _emailCtrl.text = 'daniel.owner@tidefold.app';
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _branchCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final isOwner = _roleTab == 'Owner';

    final leftCol = Column(
      children: [
        TfCard(
          borderRadius: 22,
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: c.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.badge_rounded, color: c.onPrimary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_nameCtrl.text, style: context.tfText.titleLarge),
                        Text(
                          isOwner
                              ? 'Shop Owner · Downtown Hub'
                              : 'Shift Lead · Downtown Hub',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _InfoLine(
                label: 'Employee ID',
                value: isOwner ? 'TF-OWN-01' : 'TF-STF-04',
              ),
              const SizedBox(height: 8),
              const _InfoLine(
                label: 'Assigned branch',
                value: 'Downtown Hub',
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Access status', style: context.tfText.bodySmall),
                  TfStatusPill(label: 'Active', color: c.success),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TfCard(
          borderRadius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Role access & limits',
                      style: context.tfText.titleSmall),
                  TfStatusPill(
                    label: isOwner ? 'Full Owner Access' : 'Floor Only',
                    color: isOwner ? c.success : c.primary,
                    showDot: false,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                isOwner
                    ? 'Allowed: Revenue & Sales, Driver Approvals, Staff Limits, Pricing, Floor Queue'
                    : 'Allowed: Intake Queue, Machine Board, Self-Service Kiosk, Bag Weigh-In',
                style: context.tfText.bodySmall,
              ),
              const SizedBox(height: 6),
              Text(
                isOwner
                    ? 'Restricted: None (Pre-registered Owner)'
                    : 'Restricted: Revenue & Sales, Driver Payouts, Claims, Pricing',
                style: context.tfText.bodySmall?.copyWith(
                  color: isOwner ? c.onSurfaceVariant : c.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TfCard(
          padding: EdgeInsets.zero,
          borderRadius: 22,
          child: Column(
            children: [
              ListTile(
                title: const Text('Machine Board'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => TfNav.go(context, AppRoutes.liveWasherDryerBoard),
              ),
              if (isOwner) ...[
                const Divider(),
                ListTile(
                  title: const Text('Revenue & Ops Summary'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      TfNav.go(context, AppRoutes.shopOwnerRevenueOps),
                ),
              ],
              const Divider(),
              ListTile(
                leading: Icon(Icons.cloud_sync_rounded, color: c.primary),
                title: const Text('Backend & Cloud Sync'),
                subtitle: const Text('Local, REST API, Supabase, or Firebase'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showBackendSettingsSheet(context),
              ),
            ],
          ),
        ),
      ],
    );

    final rightCol = Column(
      children: [
        if (_saved) ...[
          TfCard(
            borderColor: c.success,
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: c.success),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Account details updated for Downtown Hub.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        TfCard(
          borderRadius: 22,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit account details', style: context.tfText.titleLarge),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full name'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      style: TideFoldTypography.mono(context),
                      decoration:
                          const InputDecoration(labelText: 'Mobile number'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _emailCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Work email'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _branchCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Primary branch'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New POS / Intake PIN (optional)',
                  hintText: '••••••',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TfOutlinedButton(
                    label: 'Cancel',
                    fullWidth: false,
                    onPressed: () => TfNav.backOrGo(
                      context,
                      AppRoutes.shopStaffIntakeQueue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  TfPrimaryButton(
                    label: _saved ? 'Account Saved' : 'Save Account',
                    icon: Icons.check_circle_rounded,
                    fullWidth: false,
                    onPressed: () => setState(() => _saved = true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Account & Profile Settings',
          subtitle: 'Downtown Hub · Shop Staff & Owner',
          currentRoute: AppRoutes.staffOwnerSettings,
          backFallbackRoute: AppRoutes.shopStaffIntakeQueue,
          extraActions: [
            ChoiceChip(
              label: const Text('Staff'),
              selected: !isOwner,
              labelStyle: TextStyle(
                color: !isOwner ? Colors.white : c.onSurface,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => _switchTab('Staff'),
            ),
            const SizedBox(width: 6),
            ChoiceChip(
              label: const Text('Owner'),
              selected: isOwner,
              labelStyle: TextStyle(
                color: isOwner ? Colors.white : c.onSurface,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => _switchTab('Owner'),
            ),
          ],
        ),
        body: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 820;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: leftCol),
                      const SizedBox(width: 18),
                      Expanded(flex: 7, child: rightCol),
                    ],
                  )
                : Column(
                    children: [
                      leftCol,
                      const SizedBox(height: 16),
                      rightCol,
                    ],
                  ),
          );
        }),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.tfText.bodySmall),
        Text(value, style: TideFoldTypography.mono(context, size: 13)),
      ],
    );
  }
}
