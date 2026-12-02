import 'package:material_ui/material_ui.dart';
import '../../models/app_models.dart';
import '../../navigation/app_routes.dart';
import '../../services/thermal_label_service.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../widgets/tf_qr_and_map.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 34. Shop Staff Sign In (`shop_staff_sign_in`)
class ShopStaffSignInScreen extends StatefulWidget {
  const ShopStaffSignInScreen({super.key});

  @override
  State<ShopStaffSignInScreen> createState() => _ShopStaffSignInScreenState();
}

class _ShopStaffSignInScreenState extends State<ShopStaffSignInScreen> {
  final _emailCtrl = TextEditingController(text: 'staff@tidefold.app');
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

    final overview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TfStatusPill(
          label: 'Downtown Hub · Shift Terminal',
          color: c.primary,
          showDot: false,
        ),
        const SizedBox(height: 14),
        Text(
          'Clock in to intake bags, weigh loads & run machines',
          style: TideFoldTypography.display(context, size: 32),
        ),
        const SizedBox(height: 10),
        Text(
          'Sign in with your staff operator account to process walk-in drop-offs, assign washers and dryers, and mark orders ready for dispatch.',
          style: context.tfText.bodyLarge?.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(
              child: TfMetricCard(
                label: 'Intake queue',
                value: '6 bags waiting',
                icon: Icons.inventory_2_rounded,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: TfMetricCard(
                label: 'Live machines',
                value: '11 / 14 active',
                icon: Icons.local_laundry_service_rounded,
              ),
            ),
          ],
        ),
      ],
    );

    final formCard = TfCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Staff sign in',
              style: TideFoldTypography.display(context, size: 24)),
          const SizedBox(height: 4),
          Text('Front-desk & laundry operator credentials',
              style: context.tfText.bodySmall),
          const SizedBox(height: 18),
          Text('Staff email', style: context.tfText.labelMedium),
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
            label: 'Sign In to Intake Queue',
            onPressed: () {
              state.setPortalSessionRole('staff');
              TfNav.go(context, AppRoutes.shopStaffIntakeQueue);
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
                  state.setPortalSessionRole('staff');
                  TfNav.go(context, AppRoutes.liveWasherDryerBoard);
                },
                child: const Text('Open Live Machine Board'),
              ),
              TextButton(
                onPressed: () => TfNav.go(context, AppRoutes.shopOwnerSignIn),
                child: Text(
                  'Owner Sign In',
                  style: TextStyle(color: c.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return TfResponsiveFrame(
      isWide: true,
      showDesktopSidebar: false,
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Tide & Fold',
          subtitle: 'Front-Desk & Machine Operations Portal',
          currentRoute: AppRoutes.shopStaffSignIn,
          useBrandLogo: true,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: overview),
                        const SizedBox(width: 32),
                        Expanded(child: formCard),
                      ],
                    )
                  else ...[
                    overview,
                    const SizedBox(height: 20),
                    formCard,
                  ],
                  const SizedBox(height: 28),
                  Text(
                    'Tide & Fold Downtown Hub · Front-desk operator terminal',
                    style: context.tfText.labelSmall,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 35. Shop Staff Intake Queue (`shop_staff_intake_queue`)
class ShopStaffIntakeQueueScreen extends StatefulWidget {
  const ShopStaffIntakeQueueScreen({super.key});

  @override
  State<ShopStaffIntakeQueueScreen> createState() =>
      _ShopStaffIntakeQueueScreenState();
}

class _ShopStaffIntakeQueueScreenState
    extends State<ShopStaffIntakeQueueScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final isOwner = state.portalSessionRole == 'owner';
    final stainTag = state.carePreference.taggedStains.isEmpty
        ? 'Coffee / Tea'
        : state.carePreference.taggedStains.first;

    final filtered = state.intakeQueue
        .where((q) => _filter == 'all' || q.categoryTags.contains(_filter))
        .toList();

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Downtown Hub · Staff Queue',
          subtitle: 'Intake, machine assignment & folding QC',
          currentRoute: AppRoutes.shopStaffIntakeQueue,
          leadingIcon: Icons.storefront_rounded,
          extraActions: [
            if (MediaQuery.sizeOf(context).width > 740) ...[
              TfOutlinedButton(
                label: 'Kiosk',
                icon: Icons.tablet_mac_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () => TfNav.go(context, AppRoutes.inStoreKiosk),
              ),
              const SizedBox(width: 6),
              TfOutlinedButton(
                label: 'Machine Board',
                icon: Icons.local_laundry_service_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () =>
                    TfNav.go(context, AppRoutes.liveWasherDryerBoard),
              ),
              const SizedBox(width: 6),
              if (isOwner) ...[
                TfOutlinedButton(
                  label: 'Revenue',
                  icon: Icons.bar_chart_rounded,
                  fullWidth: false,
                  compact: true,
                  onPressed: () =>
                      TfNav.go(context, AppRoutes.shopOwnerRevenueOps),
                ),
                const SizedBox(width: 6),
              ] else ...[
                TfStatusPill(
                  label: 'Staff Floor',
                  icon: Icons.badge_rounded,
                  color: c.primary,
                ),
                const SizedBox(width: 6),
              ],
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
            // Quick nav strip for narrow viewports
            if (MediaQuery.sizeOf(context).width <= 740) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.tablet_mac_rounded, size: 16),
                      label: const Text('Kiosk'),
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.inStoreKiosk),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.local_laundry_service_rounded,
                          size: 16),
                      label: const Text('Machine Board'),
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.liveWasherDryerBoard),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar:
                          const Icon(Icons.qr_code_scanner_rounded, size: 16),
                      label: const Text('Scan Bag'),
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.driverScanBag),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar:
                          const Icon(Icons.manage_accounts_rounded, size: 16),
                      label: const Text('Account'),
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.staffOwnerSettings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // 4 Live KPI Cards computed directly from AppState
            LayoutBuilder(builder: (context, box) {
              final cols = box.maxWidth >= 760 ? 4 : 2;
              final cardW = (box.maxWidth - (cols - 1) * 12) / cols;
              final cards = [
                TfMetricCard(
                  label: 'Active Orders',
                  value: '${state.activeQueueCount}',
                  subtitle: 'In floor queue',
                  icon: Icons.inventory_2_rounded,
                ),
                TfMetricCard(
                  label: 'Washers Free',
                  value:
                      '${state.washersAvailableCount} / ${state.washersTotalCount}',
                  subtitle: 'Live floor status',
                  icon: Icons.local_laundry_service_rounded,
                  accentColor: c.primary,
                ),
                TfMetricCard(
                  label: 'Dryers Free',
                  value:
                      '${state.dryersAvailableCount} / ${state.dryersTotalCount}',
                  subtitle: 'Live floor status',
                  icon: Icons.air_rounded,
                  accentColor: c.primary,
                ),
                TfMetricCard(
                  label: 'Ready for Driver',
                  value: '${state.readyForDriverCount}',
                  subtitle: 'Staged for dispatch',
                  icon: Icons.local_shipping_rounded,
                  accentColor: c.secondary,
                ),
              ];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final card in cards) SizedBox(width: cardW, child: card),
                ],
              );
            }),
            const SizedBox(height: 14),

            // Shift Handover & Scale Check bar
            TfCard(
              tonal: true,
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: c.surfaceContainerLowest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.scale_rounded, color: c.primary),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shift Handover & Scale Check · Elena Cruz',
                              style: context.tfText.titleSmall,
                            ),
                            Text(
                              state.shiftHandoverLogged
                                  ? 'Shift log sent to Owner · ${state.activeQueueCount} bags tracked · Ready for next shift'
                                  : 'Scale zeroed · ${state.activeQueueCount} active bags · Floor-only access (Revenue locked to Owner)',
                              style: context.tfText.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: state.toggleShiftHandover,
                    icon: const Icon(Icons.task_alt_rounded, size: 17),
                    label: Text(state.shiftHandoverLogged
                        ? 'Handover Logged'
                        : 'Log Shift Handover'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Active Order Queue Card
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Active order queue',
                          style: context.tfText.titleLarge),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final f in [
                            ('all', 'All (${state.intakeQueue.length})'),
                            (
                              'intake',
                              'Intake (${state.intakeQueue.where((q) => q.categoryTags.contains('intake')).length})'
                            ),
                            (
                              'express',
                              'Express (${state.intakeQueue.where((q) => q.categoryTags.contains('express')).length})'
                            ),
                            (
                              'cod',
                              'COD Due (${state.intakeQueue.where((q) => q.isCod).length})'
                            ),
                          ])
                            ChoiceChip(
                              label: Text(f.$2),
                              selected: _filter == f.$1,
                              labelStyle: TextStyle(
                                color: _filter == f.$1
                                    ? Colors.white
                                    : c.onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  setState(() => _filter = f.$1),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  for (int i = 0; i < filtered.length; i++) ...[
                    Builder(builder: (context) {
                      final item = filtered[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 190,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.orderId,
                                    style: TideFoldTypography.mono(
                                      context,
                                      size: 13.5,
                                      color: c.primary,
                                    ),
                                  ),
                                  Text(
                                    '${item.customerName} · ${item.weightKg} kg',
                                    style: context.tfText.titleSmall,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 190,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.station,
                                      style: context.tfText.titleSmall),
                                  Text(item.stationNote,
                                      style: context.tfText.bodySmall),
                                ],
                              ),
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                TfStatusPill(
                                  label: item.actionDone
                                      ? item.doneStatusLabel
                                      : item.statusLabel,
                                  color: item.actionDone
                                      ? c.success
                                      : item.statusLabel == 'Waiting'
                                          ? c.secondary
                                          : c.primary,
                                ),
                                TfStatusPill(
                                  label: item.paymentLabel,
                                  color: item.isCod ? c.warning : c.success,
                                ),
                                if (item.hasCareNote)
                                  TfStatusPill(
                                    label: 'Stain: $stainTag',
                                    icon: Icons.dry_cleaning_rounded,
                                    color: c.primary,
                                  ),
                              ],
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                IconButton.outlined(
                                  tooltip: 'Print 58mm thermal bag tag',
                                  onPressed: () =>
                                      ThermalLabelService.showBagTagPreviewDialog(
                                    context,
                                    orderId: item.orderId,
                                    bagTag:
                                        '${item.orderId.replaceAll('#', '')}-A',
                                    customerName: item.customerName,
                                    weightKg: item.weightKg,
                                    station: item.station,
                                    careNote: item.hasCareNote
                                        ? 'Stain: $stainTag'
                                        : item.stationNote,
                                  ),
                                  icon: const Icon(Icons.print_rounded, size: 18),
                                ),
                                FilledButton(
                                  onPressed: item.actionDone
                                      ? null
                                      : () => state
                                          .completeIntakeAction(item.orderId),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: item.orderId == '#TF-4088'
                                        ? c.primary
                                        : c.surfaceContainerHigh,
                                    foregroundColor: item.orderId == '#TF-4088'
                                        ? c.onPrimary
                                        : c.onSurface,
                                  ),
                                  child: Text(item.actionDone
                                      ? item.doneCtaLabel
                                      : item.ctaLabel),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                    if (i < filtered.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 36. In-Store Self-Service Kiosk (`in_store_self_service_kiosk`)
class InStoreSelfServiceKioskScreen extends StatefulWidget {
  const InStoreSelfServiceKioskScreen({super.key});

  @override
  State<InStoreSelfServiceKioskScreen> createState() =>
      _InStoreSelfServiceKioskScreenState();
}

class _InStoreSelfServiceKioskScreenState
    extends State<InStoreSelfServiceKioskScreen> {
  String _filter = 'All';
  int _selectedIdx = 2; // WASHER #06 (available)
  String _temp = 'Cold';
  String _payment = 'QR Ph';
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final liveMachines = state.machines;

    final openList = [
      for (int i = 0; i < liveMachines.length; i++)
        if (liveMachines[i].status == MachineStatus.available) i,
    ];
    final safeIdx = _selectedIdx < liveMachines.length
        ? _selectedIdx
        : (openList.isNotEmpty ? openList.first : 0);
    final sel = liveMachines[safeIdx];
    final selOpen = sel.status == MachineStatus.available;
    final selPrice = sel.type == 'Dryer' ? 90 : 120;

    final filteredIndices = <int>[];
    for (int i = 0; i < liveMachines.length; i++) {
      final m = liveMachines[i];
      final open = m.status == MachineStatus.available;
      if (_filter == 'All' ||
          (_filter == 'Open' && open) ||
          (_filter == 'Washers' && m.type == 'Washer') ||
          (_filter == 'Dryers' && m.type == 'Dryer')) {
        filteredIndices.add(i);
      }
    }

    final payInfo = switch (_payment) {
      'Cash' => (Icons.payments_rounded, 'Pay Cash', 'Counter or coin-bill slot'),
      'Card' => (Icons.contactless_rounded, 'Tap Card', 'Debit, credit, or NFC'),
      _ => (Icons.qr_code_2_rounded, 'Scan QR Ph', 'GCash or Maya · No app login'),
    };

    final selectorPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Select a machine', style: context.tfText.titleLarge),
            Wrap(
              spacing: 6,
              children: [
                for (final f in [
                  ('All', 'All (${liveMachines.length})'),
                  ('Open', 'Open (${openList.length})'),
                  ('Washers', 'Washers'),
                  ('Dryers', 'Dryers'),
                ])
                  ChoiceChip(
                    label: Text(f.$2),
                    selected: _filter == f.$1,
                    labelStyle: TextStyle(
                      color: _filter == f.$1 ? Colors.white : c.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _filter = f.$1),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.25,
          children: filteredIndices.map((idx) {
            final m = liveMachines[idx];
            final open = m.status == MachineStatus.available;
            final price = m.type == 'Dryer' ? 90 : 120;
            final active = idx == safeIdx;
            return TfCard(
              tonal: !open,
              highlighted: active,
              padding: const EdgeInsets.all(14),
              onTap: () => setState(() {
                _selectedIdx = idx;
                _started = false;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        m.type == 'Washer'
                            ? Icons.local_laundry_service_rounded
                            : Icons.air_rounded,
                        size: 20,
                        color: open ? c.primary : c.outline,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m.id,
                          style: context.tfText.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        open ? '₱$price' : '${m.minutesRemaining}m left',
                        style: TideFoldTypography.mono(
                          context,
                          size: 12.5,
                          weight: FontWeight.w700,
                          color: open ? c.primary : c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    open
                        ? (active
                            ? 'Selected · ${m.capacityLbs} kg Open'
                            : 'Available · ${m.capacityLbs} kg')
                        : '${m.status.label} · ${m.cycleName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tfText.bodySmall?.copyWith(
                      color: active && open ? c.primary : c.onSurfaceVariant,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );

    final payPanel = TfCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SELECTED MACHINE',
            style: TideFoldTypography.mono(
              context,
              size: 11.5,
              color: c.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${sel.id} · ${sel.capacityLbs} kg',
            style: TideFoldTypography.display(context, size: 22),
          ),
          Text(
            selOpen
                ? '${sel.type == 'Dryer' ? '40-minute dry' : '32-minute cycle'} · Door unlocked'
                : 'In use · ${sel.cycleName}',
            style: context.tfText.bodySmall,
          ),
          const SizedBox(height: 16),
          Text('Wash temperature', style: context.tfText.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: ['Cold', 'Warm', 'Heavy'].map((t) {
              final active = _temp == t;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: t == 'Heavy' ? 0 : 8),
                  child: ChoiceChip(
                    label: Center(child: Text(t)),
                    selected: active,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : c.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _temp = t),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Walk-in payment', style: context.tfText.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: ['QR Ph', 'Cash', 'Card'].map((p) {
              final active = _payment == p;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: p == 'Card' ? 0 : 8),
                  child: ChoiceChip(
                    label: Center(child: Text(p)),
                    selected: active,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : c.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _payment = p),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TfCard(
            tonal: true,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(payInfo.$2, style: context.tfText.titleSmall),
                          Text(payInfo.$3, style: context.tfText.bodySmall),
                        ],
                      ),
                    ),
                    Icon(payInfo.$1, size: 30, color: c.primary),
                  ],
                ),
                if (_payment == 'QR Ph') ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TfQrCodeWidget(
                      data:
                          'QRPH:TIDEFOLD:KIOSK02:${sel.id.replaceAll(' ', '')}:PHP$selPrice',
                      size: 112,
                      caption: 'QR Ph · ${sel.id} · ₱$selPrice',
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          TfPrimaryButton(
            label: !selOpen
                ? '${sel.id} Running (${sel.minutesRemaining}m left)'
                : 'Start ${sel.id} · ₱$selPrice',
            onPressed: selOpen
                ? () {
                    state.startKioskMachine(
                      machineId: sel.id,
                      pricePhp: selPrice.toDouble(),
                      washMode: _temp,
                      payMethod: _payment,
                    );
                    setState(() => _started = true);
                  }
                : null,
          ),
          if (_started) ...[
            const SizedBox(height: 12),
            TfCard(
              borderColor: c.success,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: c.success),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('Walk-in cycle live on Machine Board'),
                      ),
                      Text(
                        _payment,
                        style: TideFoldTypography.mono(
                          context,
                          size: 12,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${sel.id} started ($_temp) · Synced to Hub Board & Daily Sales.',
                    style: context.tfText.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Tide & Fold · Kiosk #02',
          subtitle: 'Tap an open machine to start a live cycle',
          currentRoute: AppRoutes.inStoreKiosk,
          useBrandLogo: true,
          extraActions: [
            TfStatusPill(
              label:
                  '${state.washersAvailableCount} ${state.washersAvailableCount == 1 ? 'Washer' : 'Washers'} · ${state.dryersAvailableCount} ${state.dryersAvailableCount == 1 ? 'Dryer' : 'Dryers'} Open',
              color: c.success,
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
                      Expanded(flex: 7, child: selectorPanel),
                      const SizedBox(width: 20),
                      Expanded(flex: 5, child: payPanel),
                    ],
                  )
                : Column(
                    children: [
                      selectorPanel,
                      const SizedBox(height: 18),
                      payPanel,
                    ],
                  ),
          );
        }),
      ),
    );
  }
}

/// 37. Live Washer & Dryer Board (`live_washer_dryer_board`)
class LiveWasherDryerBoardScreen extends StatefulWidget {
  const LiveWasherDryerBoardScreen({super.key});

  @override
  State<LiveWasherDryerBoardScreen> createState() =>
      _LiveWasherDryerBoardScreenState();
}

class _LiveWasherDryerBoardScreenState
    extends State<LiveWasherDryerBoardScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final filtered = state.machines.where((m) {
      if (_filter == 'All') return true;
      if (_filter == 'Washers') return m.type == 'Washer';
      return m.type == 'Dryer';
    }).toList();

    return TfResponsiveFrame(
      isWide: true,
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Live Washer & Dryer Board',
          subtitle: 'Downtown Hub · 8 active · 4 available',
          currentRoute: AppRoutes.liveWasherDryerBoard,
          backFallbackRoute: AppRoutes.shopStaffIntakeQueue,
          extraActions: [
            if (state.portalSessionRole == 'owner')
              TfOutlinedButton(
                label: 'Revenue',
                icon: Icons.bar_chart_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () =>
                    TfNav.go(context, AppRoutes.shopOwnerRevenueOps),
              )
            else
              TfStatusPill(
                label: 'Staff Floor',
                icon: Icons.badge_rounded,
                color: c.primary,
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 6,
                  children: ['All', 'Washers', 'Dryers'].map((f) {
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
                Text(
                  'Tap any machine card to toggle Available / Running',
                  style: context.tfText.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(builder: (context, box) {
              final cols = box.maxWidth >= 900
                  ? 3
                  : box.maxWidth >= 560
                      ? 2
                      : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: cols == 1 ? 2.1 : 1.55,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final m = filtered[i];
                  final isAlert = m.status == MachineStatus.finishingSoon;
                  final isOpen = m.status == MachineStatus.available;
                  return TfCard(
                    highlighted: isAlert,
                    borderColor: isAlert ? c.tertiary : null,
                    onTap: () => state.cycleMachineState(m.id),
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
                                    m.id,
                                    style: TideFoldTypography.mono(
                                      context,
                                      size: 12,
                                      color: isAlert
                                          ? c.tertiary
                                          : isOpen
                                              ? c.success
                                              : c.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    m.assignedOrderId ?? 'Available',
                                    style: context.tfText.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${m.capacityLbs} kg · ${m.cycleName}',
                                    style: context.tfText.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isOpen)
                              TfStatusPill(label: 'Ready', color: c.success)
                            else
                              Text(
                                isAlert
                                    ? '00:00'
                                    : '${m.minutesRemaining.toString().padLeft(2, '0')}:40',
                                style: TideFoldTypography.mono(
                                  context,
                                  size: 18,
                                  color: isAlert ? c.tertiary : c.onSurface,
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                m.tempLabel,
                                style: context.tfText.labelSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isOpen
                                  ? 'Open'
                                  : isAlert
                                      ? 'Unload now'
                                      : m.type == 'Washer'
                                          ? 'Spinning'
                                          : 'Tumbling',
                              style: context.tfText.labelSmall?.copyWith(
                                color: isAlert
                                    ? c.tertiary
                                    : isOpen
                                        ? c.success
                                        : c.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
