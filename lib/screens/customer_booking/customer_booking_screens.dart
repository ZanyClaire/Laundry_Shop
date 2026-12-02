import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../models/app_models.dart';
import '../../navigation/app_routes.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/tf_qr_and_map.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 6. Home & Quick Order Booking (`home_quick_order_booking`)
class HomeQuickOrderScreen extends StatelessWidget {
  const HomeQuickOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final firstName = state.customerProfile.fullName.split(' ').first;
    final activeOrder = state.primaryActiveOrder;

    final services = [
      (
        id: 'wash_fold',
        icon: Icons.local_laundry_service_rounded,
        price: '₱${state.rateWashFoldPerKg.round()}/kg',
        title: 'Wash & Fold',
        sub: '24h turnaround',
        accent: c.primary,
      ),
      (
        id: 'dry_clean',
        icon: Icons.checkroom_rounded,
        price: 'From ₱${state.rateDryCleanPiece.round()}',
        title: 'Dry Clean',
        sub: 'Pressed & hung',
        accent: c.primary,
      ),
      (
        id: 'self_service',
        icon: Icons.qr_code_scanner_rounded,
        price: '₱120/load',
        title: 'Self-Service',
        sub: 'Scan washer QR',
        accent: c.secondary,
      ),
      (
        id: 'bedding',
        icon: Icons.bed_rounded,
        price: '₱480 flat',
        title: 'Bedding',
        sub: 'Duvets & sheets',
        accent: c.primary,
      ),
    ];

    final estPrice = state.bookingTotal.round();
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    final stageColor = activeOrder.stage == OrderStage.delivered
        ? c.success
        : c.oceanBlue;

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfCustomerHeader(currentRoute: AppRoutes.homeQuickOrder),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            Text(
              'Good evening, $firstName',
              style: TideFoldTypography.display(context, size: 28),
            ),
            const SizedBox(height: 4),
            Text(
              'Ready for a fresh load? Book a pickup or scan a machine in-store.',
              style: context.tfText.bodySmall,
            ),
            const SizedBox(height: 16),

            // Active Order Live Card (synced 1:1 with ActiveOrderTrackerScreen)
            TfCard(
              onTap: () {
                state.selectTrackedOrder(activeOrder.id);
                TfNav.go(context, '/track/${activeOrder.cleanId}');
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: c.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          activeOrder.stage.icon,
                          color: stageColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order ${activeOrder.id}',
                              style: context.tfText.titleMedium,
                            ),
                            Text(
                              activeOrder.deliveryEta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.tfText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TfStatusPill(
                        label: activeOrder.stage.label,
                        color: stageColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: activeOrder.stage.progress,
                      minHeight: 8,
                      backgroundColor: c.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation(stageColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${activeOrder.serviceName} · ₱${activeOrder.totalPrice.round()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TideFoldTypography.mono(
                            context,
                            size: 12,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: () {
                          state.selectTrackedOrder(activeOrder.id);
                          TfNav.go(context, '/track/${activeOrder.cleanId}');
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: const Text('Track'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            TfSectionHeader(
              title: 'Quick booking',
              trailingText: 'From ₱${state.rateWashFoldPerKg.round()}/kg',
              onTrailingTap: () => TfNav.go(context, AppRoutes.servicePricing),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isDesktop ? 4 : 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: isDesktop ? 1.42 : 1.58,
              children: services.map((s) {
                final active = state.selectedServiceId == s.id;
                return TfCard(
                  highlighted: active,
                  padding: const EdgeInsets.all(13),
                  onTap: () => state.selectService(s.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(s.icon, color: s.accent, size: 20),
                          const Spacer(),
                          Text(
                            s.price,
                            style: TideFoldTypography.mono(
                              context,
                              size: 11.5,
                              color: c.primary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(s.title, style: context.tfText.titleSmall),
                      const SizedBox(height: 2),
                      Text(s.sub, style: context.tfText.labelSmall),
                    ],
                  ),
                );
              }).toList(),
            ),
            if (state.selectedServiceId == 'wash_fold') ...[
              const SizedBox(height: 12),
              TfCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.scale_rounded, size: 18, color: c.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Estimated load weight',
                              style: context.tfText.titleSmall),
                          Text(
                            '₱${state.rateWashFoldPerKg.round()}/kg · Final bill adjusts on pickup scale',
                            style: context.tfText.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          state.setEstimatedKg(state.estimatedKg - 1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      '${state.estimatedKg} kg',
                      style: TideFoldTypography.mono(
                        context,
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          state.setEstimatedKg(state.estimatedKg + 1),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            Text('Pickup window', style: context.tfText.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Today · 6–8 PM'),
                  selected: !state.addonExpress &&
                      state.selectedPickupWindow == '6:00 – 8:00 PM',
                  labelStyle: TextStyle(
                    color: (!state.addonExpress &&
                            state.selectedPickupWindow == '6:00 – 8:00 PM')
                        ? Colors.white
                        : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    state.toggleAddon(express: false);
                    state.updateSchedule(
                      day: AppDateUtils.todayLabel(),
                      window: '6:00 – 8:00 PM',
                    );
                  },
                ),
                ChoiceChip(
                  label: const Text('Tomorrow · 8–10 AM'),
                  selected: !state.addonExpress &&
                      state.selectedPickupWindow == '8:00 – 10:00 AM',
                  labelStyle: TextStyle(
                    color: (!state.addonExpress &&
                            state.selectedPickupWindow == '8:00 – 10:00 AM')
                        ? Colors.white
                        : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    state.toggleAddon(express: false);
                    state.updateSchedule(
                      day: AppDateUtils.tomorrowLabel(),
                      window: '8:00 – 10:00 AM',
                    );
                  },
                ),
                ChoiceChip(
                  avatar: Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: state.addonExpress ? Colors.white : c.secondary,
                  ),
                  label: const Text('2h Express (+₱150)'),
                  selected: state.addonExpress,
                  labelStyle: TextStyle(
                    color: state.addonExpress ? Colors.white : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    state.toggleAddon(express: true);
                    state.updateSchedule(
                      day: AppDateUtils.todayLabel(),
                      window: 'Express 45m',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            TfPrimaryButton(
              label: 'Schedule Pickup · ₱$estPrice Est.',
              onPressed: () =>
                  TfNav.go(context, AppRoutes.pickupDeliveryScheduler),
            ),
            const SizedBox(height: 16),

            // Garment care link card
            TfCard(
              onTap: () => TfNav.push(context, AppRoutes.garmentCareStainNotes),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.dry_cleaning_rounded, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Garment care & stain notes',
                          style: context.tfText.titleSmall,
                        ),
                        Text(
                          'Add fabric tags & spot-treat photos',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Nearby Self-Service Hub Card
            TfCard(
              tonal: true,
              onTap: () => TfNav.go(context, AppRoutes.inStoreKiosk),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Downtown Hub · 0.3 mi',
                          style: context.tfText.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${state.washersAvailableCount} ${state.washersAvailableCount == 1 ? 'Washer' : 'Washers'} · ${state.dryersAvailableCount} ${state.dryersAvailableCount == 1 ? 'Dryer' : 'Dryers'} open',
                          style: TideFoldTypography.mono(
                            context,
                            size: 12,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TfStatusPill(label: 'Open Now', color: c.success),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: 0,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 7. Service & Pricing Selector (`service_pricing_selector`)
class ServicePricingSelectorScreen extends StatefulWidget {
  const ServicePricingSelectorScreen({super.key});

  @override
  State<ServicePricingSelectorScreen> createState() =>
      _ServicePricingSelectorScreenState();
}

class _ServicePricingSelectorScreenState
    extends State<ServicePricingSelectorScreen> {
  String _filter = 'All Services';

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    final allServices = [
      (
        id: 'wash_fold',
        cat: 'Doorstep',
        icon: Icons.local_laundry_service_rounded,
        title: 'Wash & Fold',
        sub: '24-hour doorstep return',
        price: '₱${state.rateWashFoldPerKg.round()}/kg',
        footerLeft: 'Estimated bag',
        footerRight:
            '${state.estimatedKg} kg · ₱${(state.rateWashFoldPerKg * state.estimatedKg).round()}',
        accent: c.primary,
      ),
      (
        id: 'dry_clean',
        cat: 'Doorstep',
        icon: Icons.checkroom_rounded,
        title: 'Dry Cleaning',
        sub: 'Suits, coats & delicates',
        price: 'From ₱250',
        footerLeft: null,
        footerRight: null,
        accent: c.primary,
      ),
      (
        id: 'self_service',
        cat: 'In-Store',
        icon: Icons.qr_code_scanner_rounded,
        title: 'Self-Service Scan',
        sub: 'Unlock in-store washers',
        price: '₱120/load',
        footerLeft: null,
        footerRight: null,
        accent: c.secondary,
      ),
      (
        id: 'bedding',
        cat: 'Doorstep',
        icon: Icons.bed_rounded,
        title: 'Bedding & Duvets',
        sub: 'Comforters & sheet sets',
        price: '₱480 flat',
        footerLeft: null,
        footerRight: null,
        accent: c.primary,
      ),
    ];

    final visible = allServices
        .where((s) => _filter == 'All Services' || s.cat == _filter)
        .toList();

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfCustomerHeader(currentRoute: AppRoutes.servicePricing),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Text(
              'Services & pricing',
              style: TideFoldTypography.display(context, size: 28),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose your care type, estimate load weight, and add preferences.',
              style: context.tfText.bodySmall,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['All Services', 'Doorstep', 'In-Store'].map((f) {
                final active = _filter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: active,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : c.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            for (final s in visible) ...[
              TfCard(
                highlighted: state.selectedServiceId == s.id,
                onTap: () => state.selectService(s.id),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: s.accent.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(s.icon, color: s.accent),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.title, style: context.tfText.titleMedium),
                              Text(s.sub, style: context.tfText.bodySmall),
                            ],
                          ),
                        ),
                        Text(
                          s.price,
                          style: TideFoldTypography.mono(
                            context,
                            size: 13.5,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                    if (s.footerLeft != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.footerLeft!, style: context.tfText.bodySmall),
                          Text(
                            s.footerRight!,
                            style: TideFoldTypography.mono(context, size: 13),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Text('Care add-ons', style: context.tfText.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Hypoallergenic · Free'),
                  selected: state.addonHypoallergenic,
                  labelStyle: TextStyle(
                    color:
                        state.addonHypoallergenic ? Colors.white : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (v) => state.toggleAddon(hypo: v),
                ),
                FilterChip(
                  label: const Text('Hang Dry +₱80'),
                  selected: state.addonHangDry,
                  labelStyle: TextStyle(
                    color: state.addonHangDry ? Colors.white : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (v) => state.toggleAddon(hangDry: v),
                ),
                FilterChip(
                  avatar: Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: state.addonExpress ? Colors.white : c.secondary,
                  ),
                  label: const Text('2h Express +₱150'),
                  selected: state.addonExpress,
                  labelStyle: TextStyle(
                    color: state.addonExpress ? Colors.white : c.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (v) => state.toggleAddon(express: v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TfCard(
              onTap: () => TfNav.push(context, AppRoutes.garmentCareStainNotes),
              child: Row(
                children: [
                  Icon(Icons.dry_cleaning_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Garment care & stain notes',
                          style: context.tfText.titleSmall,
                        ),
                        Text(
                          'Tag delicate items & collar stains',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TfPrimaryButton(
              label: 'Continue to Schedule · ₱${state.bookingTotal.round()}',
              onPressed: () =>
                  TfNav.go(context, AppRoutes.pickupDeliveryScheduler),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: 1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 8. Pickup & Delivery Scheduler (`pickup_delivery_scheduler`)
class PickupDeliverySchedulerScreen extends StatefulWidget {
  const PickupDeliverySchedulerScreen({super.key});

  @override
  State<PickupDeliverySchedulerScreen> createState() =>
      _PickupDeliverySchedulerScreenState();
}

class _PickupDeliverySchedulerScreenState
    extends State<PickupDeliverySchedulerScreen> {
  int _dayIdx = 0;

  List<(String, String, String, String)> _buildDays() {
    final now = DateTime.now();
    return List.generate(4, (i) {
      final d = now.add(Duration(days: i));
      final ret = d.add(const Duration(days: 1));
      final top = i == 0 ? 'Today' : AppDateUtils.weekdayShort(d);
      final dayNum = d.day.toString().padLeft(2, '0');
      final full = i == 0
          ? AppDateUtils.todayLabel(d)
          : '${AppDateUtils.weekdayShort(d)} · ${AppDateUtils.shortMonthDay(d)}';
      final retStr =
          '${AppDateUtils.weekdayShort(ret)}, ${AppDateUtils.shortMonthDay(ret)}';
      return (top, dayNum, full, retStr);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final days = _buildDays();
    final selectedDay = days[_dayIdx];

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfCustomerHeader(
          currentRoute: AppRoutes.pickupDeliveryScheduler,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Text(
              'Pickup & delivery',
              style: TideFoldTypography.display(context, size: 28),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick a doorstep collection window and your preferred return time.',
              style: context.tfText.bodySmall,
            ),
            const SizedBox(height: 16),
            Text('Pickup day', style: context.tfText.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: List.generate(days.length, (i) {
                final d = days[i];
                final active = i == _dayIdx;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 3 ? 0 : 8),
                    child: InkWell(
                      onTap: () {
                        setState(() => _dayIdx = i);
                        state.updateSchedule(day: d.$3);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color:
                              active ? c.primary : c.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: active
                                ? c.primary
                                : c.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              d.$1,
                              style: context.tfText.labelSmall?.copyWith(
                                color: active
                                    ? c.onPrimary.withValues(alpha: 0.85)
                                    : c.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              d.$2,
                              style: TideFoldTypography.mono(
                                context,
                                size: 18,
                                color: active ? c.onPrimary : c.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text('Collection window', style: context.tfText.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in [
                  '6:00 – 8:00 PM',
                  '8:00 – 10:00 PM',
                  'Express 45m',
                ])
                  ChoiceChip(
                    avatar: w.startsWith('Express')
                        ? Icon(
                            Icons.bolt_rounded,
                            size: 16,
                            color: state.selectedPickupWindow == w
                                ? Colors.white
                                : c.secondary,
                          )
                        : null,
                    label: Text(w),
                    selected: state.selectedPickupWindow == w,
                    labelStyle: TextStyle(
                      color: state.selectedPickupWindow == w
                          ? Colors.white
                          : c.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => state.updateSchedule(window: w),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Delivery Return Card
            TfCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimated delivery',
                                style: context.tfText.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${selectedDay.$4} · ${state.selectedPickupWindow}',
                                style: context.tfText.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.event_available_rounded, color: c.primary),
                      ],
                    ),
                  ),
                  const Divider(),
                  InkWell(
                    onTap: () =>
                        TfNav.push(context, AppRoutes.savedAddressesPin),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Drop-off instructions',
                                  style: context.tfText.labelSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.dropOffInstruction,
                                  style: context.tfText.titleSmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.edit_rounded,
                              size: 18, color: c.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            TfCard(
              tonal: true,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Repeat weekly', style: context.tfText.titleSmall),
                        Text(
                          'Auto-book every Saturday evening',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: state.repeatWeeklyBooking,
                    onChanged: (v) => state.updateSchedule(repeatWeekly: v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            TfCard(
              onTap: () => TfNav.push(context, AppRoutes.garmentCareStainNotes),
              child: Row(
                children: [
                  Icon(Icons.dry_cleaning_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Garment care & stain notes',
                          style: context.tfText.titleSmall,
                        ),
                        Text(
                          'Attach fabric tags & stain photos',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 18),

            TfPrimaryButton(
              label:
                  'Confirm Pickup · ${selectedDay.$1} ${state.selectedPickupWindow}',
              onPressed: () => TfNav.push(context, AppRoutes.checkoutPayment),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: 3,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 9. Garment Care & Stain Notes (`garment_care_stain_notes`)
class GarmentCareStainNotesScreen extends StatefulWidget {
  const GarmentCareStainNotesScreen({super.key});

  @override
  State<GarmentCareStainNotesScreen> createState() =>
      _GarmentCareStainNotesScreenState();
}

class _GarmentCareStainNotesScreenState
    extends State<GarmentCareStainNotesScreen> {
  static const _stainOptions = [
    'Coffee / Tea',
    'Oil / Grease',
    'Ink',
    'Collar / Cuff',
  ];
  late Set<String> _selectedStains;
  bool _hangDry = true;
  bool _hypo = true;
  late TextEditingController _noteCtrl;
  bool _saved = false;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      final pref = AppStateScope.of(context).carePreference;
      _selectedStains = pref.taggedStains.toSet();
      _hypo = pref.hypoallergenic;
      _noteCtrl = TextEditingController(text: pref.stainNotes);
      _inited = true;
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Garment Care',
          subtitle: 'Pre-wash stain & fabric notes',
          currentRoute: AppRoutes.garmentCareStainNotes,
          backFallbackRoute: AppRoutes.servicePricing,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  children: [
                    if (state.stainPhotoBytes != null)
                      Image.memory(
                        state.stainPhotoBytes!,
                        height: 156,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    else
                      TfPhotoBanner(
                        height: 156,
                        icon: Icons.dry_cleaning_rounded,
                        badgeText: 'Spot Pretreat',
                        label: 'White Oxford Shirt',
                        caption: 'Left collar coffee mark captured',
                        accentColor: c.tertiary,
                      ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'White Oxford Shirt',
                                  style: context.tfText.titleSmall,
                                ),
                                Text(
                                  state.stainPhotoBytes != null
                                      ? 'Custom photo attached · Spot pretreatment'
                                      : 'Collar edge · Spot pretreatment',
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          TfOutlinedButton(
                            label: 'Retake',
                            icon: Icons.photo_camera_rounded,
                            fullWidth: false,
                            compact: true,
                            onPressed: () async {
                              final bytes = await TfMediaCapture.pickPhoto();
                              if (!context.mounted) return;
                              if (bytes != null) {
                                state.setCapturedPhoto(stain: bytes);
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    bytes != null
                                        ? 'New garment stain photo attached.'
                                        : 'Garment stain preview refreshed.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stain type', style: context.tfText.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _stainOptions.map((s) {
                      final active = _selectedStains.contains(s);
                      return FilterChip(
                        label: Text(s),
                        selected: active,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : c.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedStains.add(s);
                            } else {
                              _selectedStains.remove(s);
                            }
                            _saved = false;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text('Handling preferences', style: context.tfText.titleSmall),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _hangDry,
                    title: const Text('Hang dry delicates'),
                    onChanged: (v) => setState(() {
                      _hangDry = v ?? true;
                      _saved = false;
                    }),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _hypo,
                    title: const Text('Hypoallergenic detergent'),
                    onChanged: (v) => setState(() {
                      _hypo = v ?? true;
                      _saved = false;
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text('Staff note', style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    onChanged: (_) => setState(() => _saved = false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TfPrimaryButton(
              label: _saved ? 'Care Notes Saved' : 'Save Care Notes',
              icon: Icons.check_circle_rounded,
              onPressed: () {
                state.updateCarePreference(
                  state.carePreference.copyWith(
                    hypoallergenic: _hypo,
                    stainNotes: _noteCtrl.text.trim(),
                    taggedStains: _selectedStains.isEmpty
                        ? ['Coffee / Tea']
                        : _selectedStains.toList(),
                  ),
                );
                setState(() => _saved = true);
              },
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: -1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 10. Checkout & Payment (`checkout_payment`)
class CheckoutPaymentScreen extends StatefulWidget {
  const CheckoutPaymentScreen({super.key});

  @override
  State<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends State<CheckoutPaymentScreen> {
  LaundryOrder? _placedOrder;

  String _ctaLabel(AppState state) {
    final amt = state.bookingTotal.round();
    switch (state.selectedPaymentMethod) {
      case 'maya':
        return 'Pay ₱$amt via Maya';
      case 'bank':
        return 'Pay ₱$amt via Bank Account';
      case 'cod':
        return 'Book Pickup · Pay COD ₱$amt';
      default:
        return 'Pay ₱$amt via GCash';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final total = state.bookingTotal.round();
    final stainTag = state.carePreference.taggedStains.isEmpty
        ? 'Coffee / Tea'
        : state.carePreference.taggedStains.first;

    final methods = [
      (
        id: 'gcash',
        icon: Icons.account_balance_wallet_rounded,
        title: 'GCash (E-Wallet)',
        sub: '+63 917 ••• 4829',
        accent: c.primary,
      ),
      (
        id: 'maya',
        icon: Icons.wallet_rounded,
        title: 'Maya (E-Wallet)',
        sub: 'Instant wallet checkout',
        accent: c.primary,
      ),
      (
        id: 'bank',
        icon: Icons.account_balance_rounded,
        title: 'Bank Account (InstaPay)',
        sub: 'BPI •••• ${state.customerBank.accountLast4} · Instant transfer',
        accent: c.primary,
      ),
      (
        id: 'cod',
        icon: Icons.payments_rounded,
        title: 'Cash on Delivery (COD)',
        sub: 'Pay driver on pickup or drop-off',
        accent: c.secondary,
      ),
    ];

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Checkout',
          currentRoute: AppRoutes.checkoutPayment,
          backFallbackRoute: AppRoutes.pickupDeliveryScheduler,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Order summary
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order summary',
                                style: context.tfText.titleMedium),
                            Text(
                              'Pickup ${state.selectedPickupDay} · ${state.selectedPickupWindow}',
                              style: context.tfText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        state.selectedAddress.street.split(',').first,
                        style: TideFoldTypography.mono(
                          context,
                          size: 12,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 10),
                  _PriceRow(
                    label: state.selectedServiceLabel,
                    value: '₱${state.baseServiceTotal.round()}',
                  ),
                  if (state.addonHangDry)
                    const _PriceRow(label: 'Hang dry delicates', value: '₱80'),
                  if (state.addonExpress)
                    const _PriceRow(label: '2h Express service', value: '₱150'),
                  const _PriceRow(
                    label: 'Hypoallergenic detergent',
                    value: 'Free',
                  ),
                  const _PriceRow(
                    label: 'Doorstep pickup & return',
                    value: 'Free',
                  ),
                  if (state.voucherDiscount > 0)
                    _PriceRow(
                      label: 'Promo (${state.appliedVoucherCode})',
                      value: '-₱${state.voucherDiscount.round()}',
                      highlight: true,
                    ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () =>
                        TfNav.push(context, AppRoutes.garmentCareStainNotes),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.dry_cleaning_rounded,
                              size: 18, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Collar pretreatment · Hang dry',
                              style: context.tfText.labelSmall?.copyWith(
                                color: c.onSurface,
                              ),
                            ),
                          ),
                          TfStatusPill(
                            label: stainTag,
                            color: c.primary,
                            showDot: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Estimated total',
                          style: context.tfText.titleMedium),
                      Text(
                        '₱$total',
                        style: TideFoldTypography.mono(
                          context,
                          size: 18,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('Payment method', style: context.tfText.titleMedium),
            const SizedBox(height: 10),
            for (final m in methods) ...[
              TfCard(
                highlighted: state.selectedPaymentMethod == m.id,
                padding: const EdgeInsets.all(14),
                onTap: () => state.setPaymentMethod(m.id),
                child: Row(
                  children: [
                    Icon(m.icon, color: m.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.title, style: context.tfText.titleSmall),
                          Text(m.sub, style: context.tfText.bodySmall),
                        ],
                      ),
                    ),
                    Icon(
                      state.selectedPaymentMethod == m.id
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: state.selectedPaymentMethod == m.id
                          ? c.primary
                          : c.outline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            TfCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => TfNav.push(context, AppRoutes.customerBankSetup),
              child: Row(
                children: [
                  Icon(Icons.add_card_rounded, color: c.primary, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Set up or link bank account'),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TfCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () =>
                  TfNav.push(context, AppRoutes.promoVouchersReferrals),
              child: Row(
                children: [
                  Icon(Icons.confirmation_number_rounded,
                      color: c.secondary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Vouchers & promos',
                            style: context.tfText.titleSmall),
                        Text(
                          state.appliedVoucherCode != null
                              ? 'Applied: ${state.appliedVoucherCode} (-₱${state.voucherDiscount.round()})'
                              : 'Apply ₱50 off or referral credit',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_rounded, size: 15, color: c.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  'Final charge adjusts to exact weighed load',
                  style: context.tfText.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_placedOrder == null) ...[
              TfPrimaryButton(
                label: _ctaLabel(state),
                onPressed: () {
                  final created = state.placeBookingOrder();
                  setState(() => _placedOrder = created);
                },
              ),
              const SizedBox(height: 10),
              TfOutlinedButton(
                label: 'Open Payment Confirmation',
                icon: Icons.qr_code_2_rounded,
                onPressed: () =>
                    TfNav.push(context, AppRoutes.eWalletConfirmation),
              ),
            ] else
              TfCard(
                borderColor: c.success,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: c.success),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pickup confirmed · ${_placedOrder!.id}',
                            style: context.tfText.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_placedOrder!.driverName} assigned for ${state.selectedPickupDay} (${state.selectedPickupWindow}). Synced to Staff Queue & Driver Route.',
                      style: context.tfText.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    TfPrimaryButton(
                      label: 'View Live Tracker (${_placedOrder!.id})',
                      onPressed: () =>
                          TfNav.go(context, '/track/${_placedOrder!.cleanId}'),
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

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: context.tfText.bodySmall),
          Text(
            value,
            style: TideFoldTypography.mono(
              context,
              size: 13,
              color: highlight ? c.success : c.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// 11. E-Wallet Payment Confirmation (`e_wallet_payment_confirmation`)
class EWalletConfirmationScreen extends StatelessWidget {
  const EWalletConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final m = state.selectedPaymentMethod;
    final amountStr = '₱${state.bookingTotal.toStringAsFixed(2)}';

    final titleMap = {
      'gcash': 'Pay with GCash',
      'maya': 'Pay with Maya',
      'bank': 'Pay via Bank',
      'cod': 'Cash on Delivery',
    };
    final promptMap = {
      'gcash': 'Scan with GCash app',
      'maya': 'Scan with Maya app',
      'bank': 'InstaPay bank transfer',
      'cod': 'Pay cash at your doorstep',
    };
    final refMap = {
      'gcash': 'TF-GC-908412',
      'maya': 'TF-MY-908412',
      'bank': 'TF-BK-908412',
      'cod': 'TF-COD-908412',
    };
    final ctaMap = {
      'gcash': 'Confirm $amountStr GCash Payment',
      'maya': 'Confirm $amountStr Maya Payment',
      'bank': 'Confirm $amountStr Bank Transfer',
      'cod': 'Confirm $amountStr COD Order',
    };
    final footMap = {
      'gcash': 'Instant confirmation · Powered by QR Ph',
      'maya': 'Instant confirmation · Powered by QR Ph',
      'bank': '256-bit encrypted · Powered by InstaPay',
      'cod': 'Exact change appreciated when rider arrives',
    };

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: titleMap[m] ?? 'Pay with GCash',
          subtitle: 'ORDER #TF-4082',
          currentRoute: AppRoutes.eWalletConfirmation,
          backFallbackRoute: AppRoutes.checkoutPayment,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              // 4-col segmented switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: c.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    for (final item in [
                      ('gcash', 'GCash'),
                      ('maya', 'Maya'),
                      ('bank', 'Bank'),
                      ('cod', 'COD'),
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => state.setPaymentMethod(item.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: m == item.$1
                                  ? c.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.$2,
                              style: context.tfText.labelSmall?.copyWith(
                                color: m == item.$1
                                    ? c.onPrimary
                                    : c.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Payment details card
              TfCard(
                borderRadius: 24,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Text(promptMap[m]!, style: context.tfText.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      amountStr,
                      style: TideFoldTypography.mono(
                        context,
                        size: 30,
                        weight: FontWeight.w700,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (m == 'gcash' || m == 'maya')
                      TfQrCodeWidget(
                        data:
                            '00020101021227580012ph.ppmi.p2m0111TIDEFOLDHUB5204721153036085406${state.bookingTotal.toStringAsFixed(2)}5802PH62160512${refMap[m]}6304',
                        size: 162,
                        caption:
                            m == 'gcash' ? 'QR Ph · GCash' : 'QR Ph · Maya',
                      )
                    else if (m == 'bank')
                      TfCard(
                        tonal: true,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.account_balance_rounded,
                                    color: c.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'BPI · •••• ${state.customerBank.accountLast4}',
                                        style: context.tfText.titleSmall,
                                      ),
                                      Text(
                                        '${state.customerBank.accountHolder} · ${state.customerBank.accountType}',
                                        style: context.tfText.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => TfNav.push(
                                    context,
                                    AppRoutes.customerBankSetup,
                                  ),
                                  child: const Text('Change'),
                                ),
                              ],
                            ),
                            const Divider(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('InstaPay fee',
                                    style: context.tfText.bodySmall),
                                Text(
                                  '₱0.00 · Instant',
                                  style: TideFoldTypography.mono(
                                    context,
                                    size: 12.5,
                                    color: c.success,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else
                      TfCard(
                        tonal: true,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.payments_rounded,
                                    color: c.secondary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pay driver on arrival',
                                        style: context.tfText.titleSmall,
                                      ),
                                      Text(
                                        'Marcus R. · Route #D-12',
                                        style: context.tfText.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Collection window',
                                    style: context.tfText.bodySmall),
                                Text(
                                  state.selectedPickupWindow,
                                  style:
                                      TideFoldTypography.mono(context, size: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Reference', style: context.tfText.labelSmall),
                          Text(
                            refMap[m]!,
                            style: TideFoldTypography.mono(context, size: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TfPrimaryButton(
                label: ctaMap[m]!,
                icon: Icons.check_circle_rounded,
                onPressed: () {
                  final created = state.placeBookingOrder();
                  TfNav.go(context, '/track/${created.cleanId}');
                },
              ),
              const SizedBox(height: 8),
              Text(footMap[m]!, style: context.tfText.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// 12. Active Order Tracker (`active_order_tracker`)
class ActiveOrderTrackerScreen extends StatefulWidget {
  const ActiveOrderTrackerScreen({super.key});

  @override
  State<ActiveOrderTrackerScreen> createState() =>
      _ActiveOrderTrackerScreenState();
}

class _ActiveOrderTrackerScreenState extends State<ActiveOrderTrackerScreen> {
  int _stars = 5;
  final Set<String> _tags = {'Fresh & neat'};
  int _tip = 50;
  bool _ratingSent = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final order = state.trackedOrder;
    final m = order.paymentMethod;
    final stainTag = state.carePreference.taggedStains.isEmpty
        ? 'Coffee / Tea'
        : state.carePreference.taggedStains.first;
    final stageColor =
        order.stage == OrderStage.delivered ? c.success : c.oceanBlue;

    final payTitle = switch (m) {
      'maya' => 'Paid via Maya',
      'bank' => 'Paid via BPI •••• ${state.customerBank.accountLast4}',
      'cod' => 'Cash on Delivery',
      _ => 'Paid via GCash',
    };
    final paySub = switch (m) {
      'maya' => 'TF-MY-${order.cleanId} · Confirmed',
      'bank' => 'TF-BK-${order.cleanId} · InstaPay',
      'cod' => 'TF-COD-${order.cleanId} · Pay ${order.driverName}',
      _ => 'TF-GC-${order.cleanId} · Confirmed',
    };

    final stageIdx = order.stage.index;
    final timeline = [
      (
        'Pickup scheduled',
        order.pickupWindow,
        stageIdx >= OrderStage.pickupScheduled.index ? 'Done' : 'Queued',
        stageIdx >= OrderStage.pickupScheduled.index,
      ),
      (
        'Picked up & weighed',
        '${order.weightLbs.round()} kg tagged (${order.bagTag})',
        stageIdx >= OrderStage.pickedUp.index ? 'Done' : 'Upcoming',
        stageIdx >= OrderStage.pickedUp.index,
      ),
      (
        'Washing & pretreatment',
        'Hypoallergenic cold cycle · Downtown Hub',
        stageIdx >= OrderStage.washing.index ? 'Done' : 'Upcoming',
        stageIdx >= OrderStage.washing.index,
      ),
      (
        'Drying & fabric care',
        '${order.machineId} · Low heat tumble',
        stageIdx >= OrderStage.drying.index
            ? (stageIdx == OrderStage.drying.index ? 'In progress' : 'Done')
            : 'Upcoming',
        stageIdx >= OrderStage.drying.index,
      ),
      (
        'Folding, QC & dispatch',
        'Crisp boutique fold · ${order.addressLabel}',
        stageIdx >= OrderStage.folding.index ? 'Active' : 'Upcoming',
        stageIdx >= OrderStage.folding.index,
      ),
      (
        'Delivered',
        'Concierge drop-off · ${order.addressLabel}',
        stageIdx >= OrderStage.delivered.index ? 'Completed' : 'Est. soon',
        stageIdx >= OrderStage.delivered.index,
      ),
    ];

    return TfResponsiveFrame(
      child: Scaffold(
        appBar:
            const TfCustomerHeader(currentRoute: AppRoutes.activeOrderTracker),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            // Switch between active/recent orders cleanly
            if (state.orders.length > 1) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in state.orders)
                    ChoiceChip(
                      label: Text('${o.id} · ${o.stage.label}'),
                      selected: o.id == order.id,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      labelStyle: context.tfText.labelMedium?.copyWith(
                        color: o.id == order.id ? Colors.white : c.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => state.selectTrackedOrder(o.id),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Order Header (100% synced with Home & Staff Queue)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order ${order.id}',
                        style: TideFoldTypography.display(context, size: 26),
                      ),
                      Text(
                        order.deliveryEta,
                        style: context.tfText.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TfStatusPill(label: order.stage.label, color: stageColor),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: order.stage.progress,
                minHeight: 8,
                backgroundColor: c.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation(stageColor),
              ),
            ),
            const SizedBox(height: 14),

            // Payment summary
            TfCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    m == 'bank'
                        ? Icons.account_balance_rounded
                        : m == 'cod'
                            ? Icons.payments_rounded
                            : Icons.qr_code_2_rounded,
                    color: c.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(payTitle, style: context.tfText.titleSmall),
                        Text(
                          paySub,
                          style: TideFoldTypography.mono(
                            context,
                            size: 11.5,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₱${order.totalPrice.toStringAsFixed(2)}',
                        style: TideFoldTypography.mono(context, size: 13.5),
                      ),
                      const SizedBox(height: 3),
                      TfStatusPill(
                        label: m == 'cod' ? 'Due on delivery' : 'Paid',
                        color: m == 'cod' ? c.warning : c.success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Garment care row
            TfCard(
              padding: const EdgeInsets.all(14),
              onTap: () => TfNav.push(context, AppRoutes.garmentCareStainNotes),
              child: Row(
                children: [
                  Icon(Icons.dry_cleaning_rounded, color: c.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Garment care note',
                            style: context.tfText.titleSmall),
                        Text(
                          order.careNote.isEmpty
                              ? 'Hypoallergenic cold wash · Crisp boutique fold'
                              : order.careNote,
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TfStatusPill(
                    label: stainTag,
                    color: c.primary,
                    showDot: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Live Rider Route Map
            TfInteractiveMap(
              height: 170,
              showRoute: true,
              pinLabel: order.addressLabel.split(',').first,
            ),
            const SizedBox(height: 12),

            // Proof of dispatch / Studio care card with REAL photo
            TfCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  children: [
                    TfPhotoBanner(
                      height: 165,
                      icon: Icons.verified_rounded,
                      badgeText: order.stage == OrderStage.delivered
                          ? 'Proof of dispatch'
                          : 'Active hub care',
                      label: order.stage == OrderStage.delivered
                          ? 'Left with concierge · 2 garment bags'
                          : '${order.stage.label} · ${order.machineId}',
                      caption: '${order.addressLabel} · Tag ${order.bagTag}',
                      accentColor: stageColor,
                      imageAsset: order.stage == OrderStage.delivered
                          ? 'assets/images/concierge_delivery.jpg'
                          : 'assets/images/modern_washers.jpg',
                      imageBytes: state.proofPhotoBytes,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(Icons.verified_rounded, color: stageColor),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.stage == OrderStage.delivered
                                      ? 'Proof of dispatch verified'
                                      : 'Live hub telemetry',
                                  style: context.tfText.titleSmall,
                                ),
                                Text(
                                  order.deliveryEta,
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            order.bagTag,
                            style: TideFoldTypography.mono(
                              context,
                              size: 11.5,
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Live Order Timeline synced to order.stage
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TfSectionHeader(
                    title: 'Order timeline',
                    trailingText: order.stage.label,
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < timeline.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: timeline[i].$4
                                    ? (i == timeline.length - 1
                                        ? c.success
                                        : c.primary)
                                    : c.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                timeline[i].$4
                                    ? Icons.check_rounded
                                    : Icons.circle_outlined,
                                size: 14,
                                color: timeline[i].$4
                                    ? Colors.white
                                    : c.outline,
                              ),
                            ),
                            if (i < timeline.length - 1)
                              Container(
                                width: 2,
                                height: 26,
                                color: timeline[i].$4
                                    ? c.primary.withValues(alpha: 0.45)
                                    : c.outlineVariant.withValues(alpha: 0.4),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                timeline[i].$1,
                                style: context.tfText.titleSmall?.copyWith(
                                  color: timeline[i].$4
                                      ? c.onSurface
                                      : c.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                timeline[i].$2,
                                style: context.tfText.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          timeline[i].$3,
                          style: TideFoldTypography.mono(
                            context,
                            size: 11.5,
                            color: timeline[i].$4
                                ? c.primary
                                : c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (i < timeline.length - 1) const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Driver Card
            TfCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(Icons.directions_car_rounded, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Marcus R. · Driver',
                            style: context.tfText.titleSmall),
                        Text('White Transit Van · 4.9 ★',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  TfOutlinedButton(
                    label: 'Message',
                    icon: Icons.chat_rounded,
                    fullWidth: false,
                    compact: true,
                    onPressed: () =>
                        TfNav.push(context, AppRoutes.driverCustomerChat),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Customer service bar
            TfCard(
              padding: const EdgeInsets.all(14),
              onTap: () =>
                  TfNav.push(context, AppRoutes.customerServiceChatCall),
              child: Row(
                children: [
                  Icon(Icons.support_agent_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Need help with #TF-4082?',
                            style: context.tfText.titleSmall),
                        Text('Chat or call Customer Service',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Inline Rating & Tip card
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rate your delivery',
                                style: context.tfText.titleMedium),
                            Text('How were your garments & drop-off?',
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      Text(
                        '$_stars / 5',
                        style: TideFoldTypography.mono(
                          context,
                          size: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(5, (i) {
                      final filled = i + 1 <= _stars;
                      return IconButton(
                        onPressed: () => setState(() {
                          _stars = i + 1;
                          _ratingSent = false;
                        }),
                        icon: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: filled ? c.warning : c.outline,
                          size: 28,
                        ),
                      );
                    }),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      'Fresh & neat',
                      'On-time rider',
                      'Careful handling',
                    ].map((t) {
                      final active = _tags.contains(t);
                      return FilterChip(
                        label: Text(t),
                        selected: active,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : c.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (v) => setState(() {
                          if (v) {
                            _tags.add(t);
                          } else {
                            _tags.remove(t);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Add a tip for Marcus R.',
                          style: context.tfText.titleSmall),
                      Text(
                        _tip == 0 ? 'None' : '₱$_tip',
                        style: TideFoldTypography.mono(
                          context,
                          size: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [0, 20, 50, 100].map((v) {
                      final active = _tip == v;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: v == 100 ? 0 : 6),
                          child: ChoiceChip(
                            label: Center(
                              child: Text(v == 0 ? 'None' : '₱$v'),
                            ),
                            selected: active,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            onSelected: (_) => setState(() {
                              _tip = v;
                              _ratingSent = false;
                            }),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TfPrimaryButton(
                    label: _ratingSent
                        ? (_tip > 0
                            ? 'Thanks! $_stars/5 & ₱$_tip tip sent'
                            : 'Thanks for rating $_stars / 5!')
                        : (_tip > 0
                            ? 'Send Rating & ₱$_tip Tip'
                            : 'Send Rating'),
                    icon: Icons.thumb_up_rounded,
                    onPressed: () {
                      state.submitOrderRating(
                        orderId: '#TF-4082',
                        rating: _stars,
                        tip: _tip.toDouble(),
                      );
                      setState(() => _ratingSent = true);
                    },
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          TfNav.push(context, AppRoutes.orderRatingDriverTip),
                      child: const Text('Write full garment & rider review'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: 2,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 13. Order History & Quick Rebook (`order_history_quick_rebook`)
class OrderHistoryRebookScreen extends StatelessWidget {
  const OrderHistoryRebookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Order History',
          subtitle:
              '${state.customerProfile.fullName} · ${state.orders.length} orders',
          currentRoute: AppRoutes.orderHistoryRebook,
          backFallbackRoute: AppRoutes.profileAccountSettings,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            for (int i = 0; i < state.orders.length; i++) ...[
              Builder(builder: (context) {
                final o = state.orders[i];
                final isActive = o.stage != OrderStage.delivered;
                final payLabel = switch (o.paymentMethod) {
                  'maya' => 'Maya Wallet',
                  'bank' => 'Bank Transfer',
                  'cod' => 'Cash on Delivery',
                  _ => 'GCash',
                };
                return TfCard(
                  highlighted: i == 0 && isActive,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'ORDER ${o.id} · ${o.createdDate}',
                                      style: TideFoldTypography.mono(
                                        context,
                                        size: 11.5,
                                        color: isActive
                                            ? c.primary
                                            : c.onSurfaceVariant,
                                      ),
                                    ),
                                    TfStatusPill(
                                      label: o.stage.label,
                                      color: isActive
                                          ? c.oceanBlue
                                          : c.success,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  o.serviceName,
                                  style: i == 0
                                      ? context.tfText.titleLarge
                                      : context.tfText.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$payLabel · ${o.deliveryEta}',
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '₱${o.totalPrice.toStringAsFixed(2)}',
                            style: TideFoldTypography.mono(
                              context,
                              size: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            TfOutlinedButton(
                              label: isActive ? 'Track Live' : 'Receipt',
                              icon: isActive
                                  ? Icons.radar_rounded
                                  : Icons.receipt_long_rounded,
                              fullWidth: false,
                              compact: true,
                              onPressed: () {
                                state.selectTrackedOrder(o.id);
                                TfNav.go(context, '/track/${o.cleanId}');
                              },
                            ),
                            if (!isActive)
                              TfOutlinedButton(
                                label: 'Rate & Tip',
                                icon: Icons.star_rounded,
                                fullWidth: false,
                                compact: true,
                                onPressed: () {
                                  state.selectTrackedOrder(o.id);
                                  TfNav.push(
                                    context,
                                    AppRoutes.orderRatingDriverTip,
                                  );
                                },
                              ),
                            FilledButton.tonalIcon(
                              onPressed: () {
                                state.setEstimatedKg(o.weightLbs.round());
                                TfNav.go(
                                  context,
                                  AppRoutes.pickupDeliveryScheduler,
                                );
                              },
                              icon: const Icon(Icons.replay_rounded, size: 16),
                              label: const Text('Reorder'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: -1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 14. Recurring Weekly Plan (`recurring_weekly_plan`)
class RecurringWeeklyPlanScreen extends StatefulWidget {
  const RecurringWeeklyPlanScreen({super.key});

  @override
  State<RecurringWeeklyPlanScreen> createState() =>
      _RecurringWeeklyPlanScreenState();
}

class _RecurringWeeklyPlanScreenState extends State<RecurringWeeklyPlanScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final plan = state.weeklyPlan;

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Weekly Plan',
          subtitle: 'Save ₱5/kg on standing pickups',
          currentRoute: AppRoutes.recurringWeeklyPlan,
          backFallbackRoute: AppRoutes.profileAccountSettings,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WASH & FOLD · 8 KG/WK',
                              style: TideFoldTypography.mono(
                                context,
                                size: 11.5,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '₱320',
                                  style: TideFoldTypography.display(
                                    context,
                                    size: 32,
                                  ),
                                ),
                                Text('/wk', style: context.tfText.bodyMedium),
                              ],
                            ),
                            Text(
                              '₱40/kg member rate · Free pickup',
                              style: context.tfText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TfStatusPill(
                        label: plan.active ? 'Active' : 'Paused',
                        color: plan.active ? c.success : c.warning,
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pause weekly pickups',
                                style: context.tfText.titleSmall),
                            Text('Skip weeks anytime with no fee',
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      Switch(
                        value: !plan.active,
                        onChanged: (paused) {
                          state.updateWeeklyPlan(
                            plan.copyWith(active: !paused),
                          );
                          setState(() => _saved = false);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pickup day', style: context.tfText.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Sun', 'Tue', 'Thu', 'Sat'].map((d) {
                      final active = plan.pickupDay == d;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: d == 'Sat' ? 0 : 6),
                          child: ChoiceChip(
                            label: Center(child: Text(d)),
                            selected: active,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) {
                              state.updateWeeklyPlan(
                                plan.copyWith(
                                  pickupDay: d,
                                  nextPickupLabel:
                                      'Every $d · ${plan.pickupWindow}',
                                ),
                              );
                              setState(() => _saved = false);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text('Time window', style: context.tfText.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: ['9–11 AM', '2–4 PM', '6–8 PM'].map((w) {
                      final active = plan.pickupWindow == w;
                      return Expanded(
                        child: Padding(
                          padding:
                              EdgeInsets.only(right: w == '6–8 PM' ? 0 : 6),
                          child: ChoiceChip(
                            label: Center(child: Text(w)),
                            selected: active,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              state.updateWeeklyPlan(
                                plan.copyWith(
                                  pickupWindow: w,
                                  nextPickupLabel:
                                      'Every ${plan.pickupDay} · $w',
                                ),
                              );
                              setState(() => _saved = false);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.event_repeat_rounded,
                            color: c.primary, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            plan.active
                                ? 'Next pickup: Every ${plan.pickupDay} · ${plan.pickupWindow}'
                                : 'Plan paused · Resume anytime',
                            style: context.tfText.titleSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TfPrimaryButton(
              label: _saved
                  ? (plan.active
                      ? 'Saved: Every ${plan.pickupDay} · ${plan.pickupWindow}'
                      : 'Weekly Plan Paused')
                  : 'Save Weekly Plan',
              icon: Icons.check_circle_rounded,
              onPressed: () => setState(() => _saved = true),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: -1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 15. Order Rating & Driver Tip (`order_rating_driver_tip`)
class OrderRatingDriverTipScreen extends StatefulWidget {
  const OrderRatingDriverTipScreen({super.key});

  @override
  State<OrderRatingDriverTipScreen> createState() =>
      _OrderRatingDriverTipScreenState();
}

class _OrderRatingDriverTipScreenState
    extends State<OrderRatingDriverTipScreen> {
  int _careStars = 5;
  int _courierStars = 5;
  final Set<String> _careTags = {'Stain gone'};
  int _tip = 50;
  bool _submitted = false;
  final _reviewCtrl = TextEditingController(
    text:
        'Collar espresso stain came out completely and Marcus left it neatly with the concierge.',
  );

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final order = state.trackedOrder;

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Rate & Tip',
          currentRoute: AppRoutes.orderRatingDriverTip,
          backFallbackRoute: AppRoutes.orderHistoryRebook,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ORDER ${order.id} · ${order.stage.label.toUpperCase()}',
                          style: TideFoldTypography.mono(
                            context,
                            size: 11.5,
                            color: c.primary,
                          ),
                        ),
                        Text(order.serviceName,
                            style: context.tfText.titleMedium),
                        Text('Downtown Hub · Rider: ${order.driverName}',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  Text('₱${order.totalPrice.toStringAsFixed(2)}',
                      style: TideFoldTypography.mono(context)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Garment care rating
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Garment care & folding',
                                style: context.tfText.titleMedium),
                            Text('Cleanliness, scent & collar stain removal',
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      Text(
                        '$_careStars / 5',
                        style: TideFoldTypography.mono(
                          context,
                          size: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (i) {
                      final active = i + 1 <= _careStars;
                      return IconButton(
                        onPressed: () => setState(() => _careStars = i + 1),
                        icon: Icon(
                          active
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: active ? c.warning : c.outline,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                  Wrap(
                    spacing: 8,
                    children: ['Stain gone', 'Crisp fold', 'Gentle scent']
                        .map((t) {
                      final active = _careTags.contains(t);
                      return FilterChip(
                        label: Text(t),
                        selected: active,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : c.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (v) => setState(() {
                          if (v) {
                            _careTags.add(t);
                          } else {
                            _careTags.remove(t);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Courier rating & tip
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Courier · Marcus R.',
                                style: context.tfText.titleMedium),
                            Text('On-time pickup & concierge drop-off',
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      Text(
                        '$_courierStars / 5',
                        style: TideFoldTypography.mono(
                          context,
                          size: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (i) {
                      final active = i + 1 <= _courierStars;
                      return IconButton(
                        onPressed: () => setState(() => _courierStars = i + 1),
                        icon: Icon(
                          active
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: active ? c.warning : c.outline,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('100% of tip goes to Marcus R.',
                          style: context.tfText.bodySmall),
                      Text(
                        _tip == 0 ? 'None' : '₱$_tip',
                        style: TideFoldTypography.mono(
                          context,
                          size: 13,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [0, 20, 50, 100].map((v) {
                      final active = _tip == v;
                      return ChoiceChip(
                        label: Text(v == 0 ? 'None' : '₱$v'),
                        selected: active,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : c.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setState(() => _tip = v),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Text('Optional review note', style: context.tfText.labelMedium),
            const SizedBox(height: 6),
            TextField(controller: _reviewCtrl, maxLines: 2),
            const SizedBox(height: 16),

            if (!_submitted)
              TfPrimaryButton(
                label: _tip > 0
                    ? 'Submit Review & ₱$_tip Tip'
                    : 'Submit Review',
                icon: Icons.thumb_up_rounded,
                onPressed: () {
                  state.submitOrderRating(
                    orderId: order.id,
                    rating: _careStars,
                    tip: _tip.toDouble(),
                  );
                  setState(() => _submitted = true);
                },
              )
            else
              TfCard(
                borderColor: c.success,
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: c.success),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Thanks! Your review & tip were sent.'),
                    ),
                    TextButton(
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.orderHistoryRebook),
                      child: const Text('Done'),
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

/// 16. Promo Vouchers & Referrals (`promo_vouchers_referrals`)
class PromoVouchersReferralsScreen extends StatefulWidget {
  const PromoVouchersReferralsScreen({super.key});

  @override
  State<PromoVouchersReferralsScreen> createState() =>
      _PromoVouchersReferralsScreenState();
}

class _PromoVouchersReferralsScreenState
    extends State<PromoVouchersReferralsScreen> {
  final _codeCtrl = TextEditingController();
  bool _copied = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Vouchers',
          subtitle: '₱150 in available promos',
          currentRoute: AppRoutes.promoVouchersReferrals,
          backFallbackRoute: AppRoutes.checkoutPayment,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'REFERRAL BONUS',
                              style: TideFoldTypography.mono(
                                context,
                                size: 11.5,
                                color: c.secondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text('Give ₱100, Get ₱100',
                                style: context.tfText.titleLarge),
                            Text("Share your code for a friend's first wash.",
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: c.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.redeem_rounded, color: c.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'MAYA-TIDE100',
                            style: TideFoldTypography.mono(context, size: 14),
                          ),
                        ),
                        FilledButton(
                          onPressed: () {
                            Clipboard.setData(
                              const ClipboardData(text: 'MAYA-TIDE100'),
                            );
                            setState(() => _copied = true);
                          },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: Text(_copied ? 'Copied!' : 'Copy Code'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeCtrl,
                    decoration: InputDecoration(
                      hintText: 'Enter promo code',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: () {
                    final code = _codeCtrl.text.trim().toUpperCase();
                    if (code.isNotEmpty) {
                      state.toggleVoucher(code);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Promo $code updated')),
                      );
                    }
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Available vouchers', style: context.tfText.titleMedium),
            const SizedBox(height: 10),
            for (final v in state.vouchers) ...[
              Builder(builder: (context) {
                final applied = state.appliedVoucherCode == v.code;
                return TfCard(
                  highlighted: applied,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.code,
                              style: TideFoldTypography.mono(
                                context,
                                size: 12,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(v.title, style: context.tfText.titleSmall),
                            Text(v.description,
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () => state.toggleVoucher(v.code),
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              applied ? c.success : c.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: Text(applied ? 'Applied' : 'Apply'),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
            ],
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: -1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}
