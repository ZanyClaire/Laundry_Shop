import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../models/app_models.dart';
import '../../navigation/app_routes.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../widgets/tf_backend_sheet.dart';
import '../../widgets/tf_qr_and_map.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 17. Profile & Account Settings (`profile_account_settings`)
class ProfileAccountSettingsScreen extends StatelessWidget {
  const ProfileAccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final p = state.customerProfile;
    final addr = state.selectedAddress;

    Widget rowTile({
      required IconData icon,
      required String title,
      required String subtitle,
      bool monoSub = false,
      Widget? trailing,
      VoidCallback? onTap,
    }) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: c.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.tfText.titleSmall),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: monoSub
                          ? TideFoldTypography.mono(
                              context,
                              size: 12,
                              weight: FontWeight.w500,
                              color: c.onSurfaceVariant,
                            )
                          : context.tfText.bodySmall,
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
            ],
          ),
        ),
      );
    }

    Widget groupCard(String label, List<Widget> rows) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: context.tfText.labelMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
          ),
          TfCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < rows.length; i++) ...[
                  rows[i],
                  if (i < rows.length - 1) const Divider(),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Profile & Settings',
          currentRoute: AppRoutes.profileAccountSettings,
          backFallbackRoute: AppRoutes.homeQuickOrder,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Identity card
            TfCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.oceanBlue.withValues(alpha: 0.16),
                    child: Text(
                      'ML',
                      style: TideFoldTypography.display(
                        context,
                        size: 20,
                        color: c.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.fullName, style: context.tfText.titleLarge),
                        Text(p.email, style: context.tfText.bodySmall),
                        const SizedBox(height: 6),
                        TfStatusPill(
                          label: p.memberTier,
                          color: c.primary,
                          showDot: false,
                        ),
                      ],
                    ),
                  ),
                  TfOutlinedButton(
                    label: 'Edit',
                    fullWidth: false,
                    compact: true,
                    onPressed: () =>
                        TfNav.push(context, AppRoutes.editCustomerProfile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            groupCard('Plan & orders', [
              rowTile(
                icon: Icons.receipt_long_rounded,
                title: 'Order history',
                subtitle: 'Past receipts & 1-tap rebook',
                onTap: () => TfNav.push(context, AppRoutes.orderHistoryRebook),
              ),
              rowTile(
                icon: Icons.event_repeat_rounded,
                title: 'Weekly plan',
                subtitle:
                    '${state.weeklyPlan.nextPickupLabel} · ${state.weeklyPlan.active ? 'Active' : 'Paused'}',
                onTap: () => TfNav.push(context, AppRoutes.recurringWeeklyPlan),
              ),
            ]),
            const SizedBox(height: 16),
            groupCard('Laundry preferences', [
              rowTile(
                icon: Icons.science_rounded,
                title: 'Detergent',
                subtitle: state.preferredDetergent,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Detergent: ${state.preferredDetergent}'),
                    ),
                  );
                },
              ),
              rowTile(
                icon: Icons.ac_unit_rounded,
                title: 'Wash temperature',
                subtitle: state.preferredWashTemp,
                onTap: () =>
                    TfNav.push(context, AppRoutes.garmentCareStainNotes),
              ),
            ]),
            const SizedBox(height: 16),
            groupCard('Delivery & payment', [
              rowTile(
                icon: Icons.home_outlined,
                title: 'Saved address',
                subtitle: '${addr.street} · ${addr.label}',
                onTap: () => TfNav.push(context, AppRoutes.savedAddressesPin),
              ),
              rowTile(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Payment method',
                subtitle: 'GCash · Maya · COD',
                monoSub: true,
                onTap: () => TfNav.push(context, AppRoutes.checkoutPayment),
              ),
              rowTile(
                icon: Icons.account_balance_rounded,
                title: 'Bank account',
                subtitle:
                    'BPI •••• ${state.customerBank.accountLast4} · InstaPay',
                monoSub: true,
                onTap: () => TfNav.push(context, AppRoutes.customerBankSetup),
              ),
            ]),
            const SizedBox(height: 16),
            groupCard('App settings', [
              rowTile(
                icon: Icons.contrast_rounded,
                title: 'Dark mode',
                subtitle: 'Deep ocean navy surface',
                trailing: Switch(
                  value: state.isDarkMode,
                  onChanged: state.setDarkMode,
                ),
              ),
              rowTile(
                icon: Icons.notifications_active_rounded,
                title: 'Cycle & driver alerts',
                subtitle: 'Washer done & ETA updates',
                trailing: Switch(
                  value: state.cycleAlertsEnabled,
                  onChanged: (v) {
                    state.cycleAlertsEnabled = v;
                    state.setDarkMode(state.isDarkMode);
                  },
                ),
              ),
              rowTile(
                icon: Icons.cloud_sync_rounded,
                title: 'Backend & cloud sync',
                subtitle:
                    '${state.backendConfig.mode.label} · ${state.lastSyncStatus}',
                onTap: () => showBackendSettingsSheet(context),
              ),
            ]),
            const SizedBox(height: 16),
            groupCard('Help & support', [
              rowTile(
                icon: Icons.support_agent_rounded,
                title: 'Customer service',
                subtitle: 'Live chat & voice call support',
                onTap: () =>
                    TfNav.push(context, AppRoutes.customerServiceChatCall),
              ),
              rowTile(
                icon: Icons.call_rounded,
                title: 'Call support hotline',
                subtitle: '+63 2 8842 1940 · 7 AM–10 PM',
                monoSub: true,
                onTap: () =>
                    TfNav.push(context, AppRoutes.customerServiceChatCall),
              ),
            ]),
            const SizedBox(height: 16),
            groupCard('Work & shop portals', [
              rowTile(
                icon: Icons.local_shipping_rounded,
                title: 'Driver portal',
                subtitle: 'Sign in or apply as a courier',
                onTap: () => TfNav.go(context, AppRoutes.driverSignIn),
              ),
              rowTile(
                icon: Icons.badge_rounded,
                title: 'Staff portal',
                subtitle: 'Front-desk & machine operations',
                onTap: () => TfNav.go(context, AppRoutes.shopStaffSignIn),
              ),
              rowTile(
                icon: Icons.storefront_rounded,
                title: 'Owner portal',
                subtitle: 'Sales, team & hub management',
                onTap: () => TfNav.go(context, AppRoutes.shopOwnerSignIn),
              ),
              rowTile(
                icon: Icons.language_rounded,
                title: 'Web & App Download',
                subtitle: 'Public web landing & in-store kiosk',
                onTap: () => TfNav.go(context, AppRoutes.webAppDownload),
              ),
            ]),
            const SizedBox(height: 22),
            TfOutlinedButton(
              label: 'Sign Out',
              icon: Icons.logout_rounded,
              onPressed: () => TfNav.go(context, AppRoutes.signIn),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Account deletion requires email confirmation.',
                      ),
                    ),
                  );
                },
                child: Text(
                  'Delete Account',
                  style: TextStyle(color: c.error, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: TfCustomerBottomNav(
          currentIndex: 4,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 18. Edit Customer Profile (`edit_customer_profile`)
class EditCustomerProfileScreen extends StatefulWidget {
  const EditCustomerProfileScreen({super.key});

  @override
  State<EditCustomerProfileScreen> createState() =>
      _EditCustomerProfileScreenState();
}

class _EditCustomerProfileScreenState extends State<EditCustomerProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _noteCtrl;
  bool _saved = false;
  bool _photoReady = false;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      final state = AppStateScope.of(context);
      _nameCtrl = TextEditingController(text: state.customerProfile.fullName);
      _emailCtrl = TextEditingController(text: state.customerProfile.email);
      _phoneCtrl = TextEditingController(text: state.customerProfile.phone);
      _addrCtrl = TextEditingController(text: state.selectedAddress.street);
      _noteCtrl = TextEditingController(
        text: 'Hypoallergenic unscented · Leave with concierge',
      );
      _inited = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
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
          title: 'Edit Profile',
          currentRoute: AppRoutes.editCustomerProfile,
          backFallbackRoute: AppRoutes.profileAccountSettings,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (_saved) ...[
              TfCard(
                borderColor: c.success,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: c.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Profile changes saved for ${_nameCtrl.text}.',
                        style: context.tfText.bodySmall?.copyWith(
                          color: c.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            TfCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: c.oceanBlue.withValues(alpha: 0.16),
                    child: Icon(Icons.person_rounded,
                        size: 30, color: c.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile photo', style: context.tfText.titleSmall),
                        Text(
                          'Shown to your rider at pickup',
                          style: context.tfText.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TfOutlinedButton(
                    label: _photoReady ? 'Photo ready' : 'Change',
                    fullWidth: false,
                    compact: true,
                    onPressed: () => setState(() => _photoReady = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Full name', style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(controller: _nameCtrl),
                  const SizedBox(height: 12),
                  Text('Email address', style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(controller: _emailCtrl),
                  const SizedBox(height: 12),
                  Text('Mobile number', style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneCtrl,
                    style: TideFoldTypography.mono(context),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Default pickup address',
                    style: context.tfText.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  TextField(controller: _addrCtrl),
                  const SizedBox(height: 12),
                  Text(
                    'Default care & drop-off note',
                    style: context.tfText.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  TextField(controller: _noteCtrl, maxLines: 2),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TfCard(
              onTap: () => TfNav.push(context, AppRoutes.forgotPassword),
              child: Row(
                children: [
                  Icon(Icons.lock_reset_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password & security',
                          style: context.tfText.titleSmall,
                        ),
                        Text(
                          'Reset password via email or SMS',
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
              label: _saved ? 'Changes Saved' : 'Save Changes',
              icon: Icons.check_circle_rounded,
              onPressed: () {
                state.updateCustomerProfile(
                  fullName: _nameCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                );
                setState(() => _saved = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 19. Saved Addresses & Delivery Pin (`saved_addresses_delivery_pin`)
class SavedAddressesPinScreen extends StatefulWidget {
  const SavedAddressesPinScreen({super.key});

  @override
  State<SavedAddressesPinScreen> createState() =>
      _SavedAddressesPinScreenState();
}

class _SavedAddressesPinScreenState extends State<SavedAddressesPinScreen> {
  bool _showAddForm = false;
  final _labelCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _streetCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  IconData _iconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('home')) return Icons.home_rounded;
    if (l.contains('condo')) return Icons.apartment_rounded;
    if (l.contains('office')) return Icons.work_rounded;
    return Icons.location_on_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Saved Addresses',
          currentRoute: AppRoutes.savedAddressesPin,
          backFallbackRoute: AppRoutes.pickupDeliveryScheduler,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Text(
              'Pickup & delivery spots',
              style: TideFoldTypography.display(context, size: 25),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose a saved pin and gate instructions so couriers find your bag without calling.',
              style: context.tfText.bodySmall,
            ),
            const SizedBox(height: 14),
            TfInteractiveMap(
              height: 170,
              allowPinDrop: true,
              pinLabel: state.selectedAddress.label,
            ),
            const SizedBox(height: 14),
            for (final addr in state.addresses) ...[
              TfCard(
                highlighted: addr.isDefault,
                onTap: () => state.selectAddress(addr.id),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: addr.isDefault
                            ? c.primary
                            : c.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _iconForLabel(addr.label),
                        color: addr.isDefault ? c.onPrimary : c.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(addr.label,
                                  style: context.tfText.titleSmall),
                              if (addr.isDefault) ...[
                                const SizedBox(width: 8),
                                TfStatusPill(
                                  label: 'Default',
                                  color: c.primary,
                                  showDot: false,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(addr.street, style: context.tfText.bodyMedium),
                          const SizedBox(height: 2),
                          Text(addr.unitNotes, style: context.tfText.bodySmall),
                        ],
                      ),
                    ),
                    Icon(
                      addr.isDefault
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: addr.isDefault ? c.primary : c.outline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            TfOutlinedButton(
              label: _showAddForm ? 'Close New Address Form' : 'Add New Address',
              icon: Icons.add_location_alt_rounded,
              onPressed: () => setState(() => _showAddForm = !_showAddForm),
            ),
            if (_showAddForm) ...[
              const SizedBox(height: 12),
              TfCard(
                tonal: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Label', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _labelCtrl,
                      decoration: const InputDecoration(
                        hintText: "e.g. Gym, Parents' House",
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Street, building & unit',
                      style: context.tfText.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _streetCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. 220 Salcedo St, Unit 8A',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Gate / lobby instructions',
                      style: context.tfText.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _notesCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Ring bell twice · Leave with guard',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TfPrimaryButton(
                      label: 'Save & Pin Address',
                      onPressed: () {
                        if (_streetCtrl.text.trim().isEmpty) return;
                        state.addAddress(
                          label: _labelCtrl.text,
                          street: _streetCtrl.text,
                          unitNotes: _notesCtrl.text,
                        );
                        _labelCtrl.clear();
                        _streetCtrl.clear();
                        _notesCtrl.clear();
                        setState(() => _showAddForm = false);
                      },
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            TfPrimaryButton(
              label: 'Use Selected Address',
              onPressed: () => TfNav.backOrGo(
                context,
                AppRoutes.pickupDeliveryScheduler,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 20. Customer Bank Account Setup (`customer_bank_account_setup`)
class CustomerBankSetupScreen extends StatefulWidget {
  const CustomerBankSetupScreen({super.key});

  @override
  State<CustomerBankSetupScreen> createState() =>
      _CustomerBankSetupScreenState();
}

class _CustomerBankSetupScreenState extends State<CustomerBankSetupScreen> {
  static const _banks = [
    'BPI (Bank of the Philippine Islands)',
    'BDO Unibank',
    'UnionBank of the Philippines',
    'Metrobank',
    'RCBC',
    'LandBank',
  ];
  String _selectedBank = 'BPI (Bank of the Philippine Islands)';
  String _accountType = 'Savings';
  final _holderCtrl = TextEditingController(text: 'Maya Lin');
  final _acctCtrl = TextEditingController(text: '1029 4481 9203');

  @override
  void dispose() {
    _holderCtrl.dispose();
    _acctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Bank Setup',
          currentRoute: AppRoutes.customerBankSetup,
          backFallbackRoute: AppRoutes.checkoutPayment,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          child: Column(
            children: [
              TfCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 22,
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
                            Icons.account_balance_rounded,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Link bank account',
                              style: context.tfText.titleLarge,
                            ),
                            Text(
                              'InstaPay & online checkout',
                              style: context.tfText.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Popular banks', style: context.tfText.labelMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final pair in [
                          ('BPI', _banks[0]),
                          ('BDO', _banks[1]),
                          ('UnionBank', _banks[2]),
                        ])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Center(child: Text(pair.$1)),
                                selected: _selectedBank == pair.$2,
                                labelStyle: TextStyle(
                                  color: _selectedBank == pair.$2
                                      ? Colors.white
                                      : c.onSurface,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedBank = pair.$2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Bank name', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedBank,
                      isExpanded: true,
                      items: _banks
                          .map((b) =>
                              DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedBank = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Account holder name',
                      style: context.tfText.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(controller: _holderCtrl),
                    const SizedBox(height: 12),
                    Text('Account number', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _acctCtrl,
                      style: TideFoldTypography.mono(context),
                    ),
                    const SizedBox(height: 14),
                    Text('Account type', style: context.tfText.labelMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Savings', 'Checking'].map((t) {
                        final active = _accountType == t;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: t == 'Savings' ? 8 : 0),
                            child: ChoiceChip(
                              label: Center(child: Text(t)),
                              selected: active,
                              labelStyle: TextStyle(
                                color: active ? Colors.white : c.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  setState(() => _accountType = t),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    TfPrimaryButton(
                      label: 'Verify & Link Bank Account',
                      icon: Icons.verified_user_rounded,
                      onPressed: () {
                        final digits =
                            _acctCtrl.text.replaceAll(RegExp(r'\D'), '');
                        final last4 = digits.length >= 4
                            ? digits.substring(digits.length - 4)
                            : '9203';
                        state.updateCustomerBank(
                          BankAccountInfo(
                            bankName: _selectedBank,
                            accountHolder: _holderCtrl.text.trim(),
                            routingNumber: 'InstaPay',
                            accountLast4: last4,
                            accountType: _accountType,
                            verified: true,
                          ),
                        );
                        state.configureOtp(
                          context: 'checkout-bank',
                          channel: 'phone',
                          target: state.customerProfile.phone,
                        );
                        TfNav.push(context, AppRoutes.otpVerification);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '256-bit encrypted · Verified via 6-digit OTP',
                style: context.tfText.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 21. Driver–Customer Chat (`driver_customer_chat`)
class DriverCustomerChatScreen extends StatefulWidget {
  const DriverCustomerChatScreen({super.key});

  @override
  State<DriverCustomerChatScreen> createState() =>
      _DriverCustomerChatScreenState();
}

class _DriverCustomerChatScreenState extends State<DriverCustomerChatScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send(AppState state, String text) {
    if (text.trim().isEmpty) return;
    state.addDriverCustomerMessage(senderRole: 'customer', text: text);
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Marcus R. · Driver',
          subtitle: 'Order #TF-4082 · Active now',
          currentRoute: AppRoutes.driverCustomerChat,
          backFallbackRoute: AppRoutes.activeOrderTracker,
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'TODAY · 6:21 PM',
                        style: TideFoldTypography.mono(
                          context,
                          size: 11,
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0;
                      i < state.driverCustomerMessages.length;
                      i++) ...[
                    _ChatBubble(
                      message: state.driverCustomerMessages[i],
                      isOutgoing:
                          state.driverCustomerMessages[i].senderRole ==
                              'customer',
                      showDispatchPhoto: i == 2,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            // Sticky composer dock
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: c.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(
                    color: c.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final reply in [
                            'Got it, thank you!',
                            'On my way down',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(reply),
                                onPressed: () => _send(state, reply),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _msgCtrl,
                            onSubmitted: (v) => _send(state, v),
                            decoration: InputDecoration(
                              hintText: 'Message Marcus R...',
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide(
                                  color: c.outlineVariant.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TfCircleIconButton(
                          size: 44,
                          filled: true,
                          icon: Icons.send_rounded,
                          onTap: () => _send(state, _msgCtrl.text),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.isOutgoing,
    this.showDispatchPhoto = false,
    this.headerLabel,
  });

  final ChatMessage message;
  final bool isOutgoing;
  final bool showDispatchPhoto;
  final String? headerLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          decoration: BoxDecoration(
            color: isOutgoing ? c.primary : c.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: isOutgoing
                ? null
                : Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showDispatchPhoto)
                TfPhotoBanner(
                  height: 120,
                  icon: Icons.verified_rounded,
                  label: 'Concierge drop-off proof',
                  caption: '2 garment bags · Lobby desk',
                  accentColor: c.success,
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (headerLabel != null && !isOutgoing) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.support_agent_rounded,
                              size: 14, color: c.primary),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              headerLabel!,
                              overflow: TextOverflow.ellipsis,
                              style: context.tfText.labelSmall?.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      message.text,
                      style: context.tfText.bodyMedium?.copyWith(
                        color: isOutgoing ? c.onPrimary : c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message.timestamp,
                      style: TideFoldTypography.mono(
                        context,
                        size: 10.5,
                        color: isOutgoing
                            ? c.onPrimary.withValues(alpha: 0.78)
                            : c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 22. Customer Service — Chat & Call (`customer_service_chat_call`)
class CustomerServiceChatCallScreen extends StatefulWidget {
  const CustomerServiceChatCallScreen({super.key});

  @override
  State<CustomerServiceChatCallScreen> createState() =>
      _CustomerServiceChatCallScreenState();
}

class _CustomerServiceChatCallScreenState
    extends State<CustomerServiceChatCallScreen> {
  int _tab = 0; // 0 = Live Chat, 1 = Voice Call
  final _msgCtrl = TextEditingController();
  bool _inCall = false;
  bool _muted = false;
  bool _speaker = false;
  bool _callbackRequested = false;
  int _callSeconds = 0;
  Timer? _timer;

  void _startCall() {
    setState(() {
      _inCall = true;
      _callSeconds = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callSeconds++);
    });
  }

  void _endCall() {
    _timer?.cancel();
    setState(() => _inCall = false);
  }

  String _fmtDuration(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Tide & Fold Support',
          subtitle: 'Online · Avg reply under 2 mins',
          currentRoute: AppRoutes.customerServiceChatCall,
          backFallbackRoute: AppRoutes.profileAccountSettings,
          extraActions: [
            TfCircleIconButton(
              size: 36,
              filled: _tab == 1,
              icon: Icons.call_rounded,
              tooltip: 'Voice Call',
              onTap: () => setState(() => _tab = 1),
            ),
          ],
        ),
        body: Column(
          children: [
            // Mode Switcher
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(
                  bottom: BorderSide(
                    color: c.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    for (final item in [
                      (0, Icons.chat_rounded, 'Live Chat'),
                      (1, Icons.call_rounded, 'Voice Call'),
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = item.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _tab == item.$1
                                  ? c.surfaceContainerLowest
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  item.$2,
                                  size: 16,
                                  color: _tab == item.$1
                                      ? c.primary
                                      : c.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item.$3,
                                  style: context.tfText.labelMedium?.copyWith(
                                    color: _tab == item.$1
                                        ? c.primary
                                        : c.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (_tab == 0)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          TfCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: c.surfaceContainerHigh,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.local_laundry_service_rounded,
                                    color: c.primary,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Order #TF-4082 · Downtown Hub',
                                        style: TideFoldTypography.mono(
                                          context,
                                          size: 12.5,
                                        ),
                                      ),
                                      Text(
                                        'Delivered today · 8 kg Wash & Fold',
                                        style: context.tfText.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => TfNav.go(
                                    context,
                                    AppRoutes.activeOrderTracker,
                                  ),
                                  child: const Text('View'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 42,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final topic in [
                                  'Missing item',
                                  'Stain or care',
                                  'Refund or billing',
                                  'Reschedule',
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ActionChip(
                                      label: Text(topic),
                                      onPressed: () => state.addSupportMessage(
                                        'Need help with: $topic on #TF-4082',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final m in state.supportMessages) ...[
                            _ChatBubble(
                              message: m,
                              isOutgoing: m.senderRole == 'customer',
                              headerLabel: m.senderName,
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLowest,
                        border: Border(
                          top: BorderSide(
                            color: c.outlineVariant.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 42,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final r in [
                                    'All good, thank you!',
                                    'Call me please',
                                    'Open care claim',
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ActionChip(
                                        label: Text(r),
                                        onPressed: () =>
                                            state.addSupportMessage(r),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _msgCtrl,
                                    onSubmitted: (v) {
                                      state.addSupportMessage(v);
                                      _msgCtrl.clear();
                                    },
                                    decoration: InputDecoration(
                                      hintText:
                                          'Message Tide & Fold Support...',
                                      isDense: true,
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TfCircleIconButton(
                                  size: 44,
                                  filled: true,
                                  icon: Icons.send_rounded,
                                  onTap: () {
                                    state.addSupportMessage(_msgCtrl.text);
                                    _msgCtrl.clear();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TfCard(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: c.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.support_agent_rounded,
                              size: 40,
                              color: c.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Downtown Hub Care Desk',
                            style: TideFoldTypography.display(context, size: 22),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _inCall
                                ? 'Connected with Hannah · Care Desk'
                                : 'Hannah & Care Team · Ready to connect',
                            style: context.tfText.bodySmall,
                          ),
                          if (_inCall) ...[
                            const SizedBox(height: 10),
                            Text(
                              _fmtDuration(_callSeconds),
                              style: TideFoldTypography.mono(
                                context,
                                size: 22,
                                color: c.success,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TfOutlinedButton(
                                    label: 'Mute',
                                    icon: _muted
                                        ? Icons.mic_off_rounded
                                        : Icons.mic_rounded,
                                    compact: true,
                                    onPressed: () =>
                                        setState(() => _muted = !_muted),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TfOutlinedButton(
                                    label: 'Speaker',
                                    icon: Icons.volume_up_rounded,
                                    compact: true,
                                    onPressed: () =>
                                        setState(() => _speaker = !_speaker),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TfOutlinedButton(
                                    label: 'Chat',
                                    icon: Icons.chat_rounded,
                                    compact: true,
                                    onPressed: () => setState(() => _tab = 0),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TfPrimaryButton(
                              label: 'End Call',
                              icon: Icons.call_end_rounded,
                              destructive: true,
                              onPressed: _endCall,
                            ),
                          ] else ...[
                            const SizedBox(height: 18),
                            TfPrimaryButton(
                              label: 'Start In-App Call',
                              icon: Icons.call_rounded,
                              onPressed: _startCall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Wait time: ~30 seconds',
                              style: context.tfText.labelSmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TfCard(
                      child: Row(
                        children: [
                          Icon(Icons.phone_in_talk_rounded, color: c.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Direct Hotline',
                                  style: context.tfText.titleSmall,
                                ),
                                Text(
                                  '+63 2 8842 1940 · 7 AM–10 PM',
                                  style: TideFoldTypography.mono(
                                    context,
                                    size: 12,
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TfOutlinedButton(
                            label: 'Dial',
                            fullWidth: false,
                            compact: true,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Dialing +63 2 8842 1940...'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TfCard(
                      child: Row(
                        children: [
                          Icon(Icons.phone_callback_rounded, color: c.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Request a callback',
                                  style: context.tfText.titleSmall,
                                ),
                                Text(
                                  _callbackRequested
                                      ? 'Callback queued · Care team will ring shortly'
                                      : 'We call +63 917 555 0194 in 5 mins',
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () =>
                                setState(() => _callbackRequested = true),
                            child: Text(
                              _callbackRequested ? 'Requested' : 'Request',
                            ),
                          ),
                        ],
                      ),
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
