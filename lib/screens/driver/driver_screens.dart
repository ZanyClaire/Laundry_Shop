import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../models/app_models.dart';
import '../../navigation/app_routes.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../widgets/tf_qr_and_map.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 23. Driver Sign In (`driver_sign_in`)
class DriverSignInScreen extends StatefulWidget {
  const DriverSignInScreen({super.key});

  @override
  State<DriverSignInScreen> createState() => _DriverSignInScreenState();
}

class _DriverSignInScreenState extends State<DriverSignInScreen> {
  final _emailCtrl = TextEditingController(text: 'marcus.driver@tidefold.app');
  final _passCtrl = TextEditingController(text: '••••••••••••');
  bool _obscure = true;
  bool _selectedApplicant = false;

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
    final isCarlo = _selectedApplicant ||
        _emailCtrl.text.trim().toLowerCase().contains('carlo');
    final carloApproved = state.applicantStatus == 'approved';
    final blocked = isCarlo && !carloApproved;

    return TfResponsiveFrame(
      showDesktopSidebar: false,
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Tide & Fold Driver',
          currentRoute: AppRoutes.driverSignIn,
          useBrandLogo: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
          child: Column(
            children: [
              TfCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Courier sign in',
                      style: TideFoldTypography.display(context, size: 26),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign in with your approved driver email to start your pickup & delivery shift.',
                      style: context.tfText.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Text('Driver email', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailCtrl,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Marcus · Approved'),
                          selected: !isCarlo,
                          labelStyle: TextStyle(
                            color: !isCarlo ? Colors.white : c.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() {
                            _selectedApplicant = false;
                            _emailCtrl.text = 'marcus.driver@tidefold.app';
                          }),
                        ),
                        ChoiceChip(
                          label: const Text('Carlo · Applicant'),
                          selected: isCarlo,
                          labelStyle: TextStyle(
                            color: isCarlo ? Colors.white : c.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() {
                            _selectedApplicant = true;
                            _emailCtrl.text = 'carlo.driver@tidefold.app';
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Password', style: context.tfText.labelMedium),
                        InkWell(
                          onTap: () =>
                              TfNav.push(context, AppRoutes.forgotPassword),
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
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TfPrimaryButton(
                      label: 'Start Shift & View Route',
                      onPressed: blocked
                          ? null
                          : () => TfNav.go(
                                context,
                                AppRoutes.driverDispatchRoute,
                              ),
                    ),
                    if (blocked) ...[
                      const SizedBox(height: 14),
                      _ApprovalGateCard(
                        status: state.applicantStatus,
                        note: state.applicantReviewNote,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('New courier? ', style: context.tfText.bodySmall),
                  TextButton(
                    onPressed: () =>
                        TfNav.push(context, AppRoutes.driverRegistration),
                    child: const Text('Apply as a driver'),
                  ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Customer or Owner? ', style: context.tfText.bodySmall),
                  TextButton(
                    onPressed: () => TfNav.go(context, AppRoutes.signIn),
                    child: const Text('Switch account type'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApprovalGateCard extends StatelessWidget {
  const _ApprovalGateCard({required this.status, required this.note});

  final String status;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final isRejected = status == 'rejected';
    final isReupload = status == 'reupload';
    final tone = isRejected ? c.error : c.secondary;

    return TfCard(
      tonal: true,
      borderColor: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isRejected
                    ? Icons.block_rounded
                    : isReupload
                        ? Icons.photo_camera_rounded
                        : Icons.hourglass_top_rounded,
                color: tone,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isRejected
                      ? 'Application not approved'
                      : isReupload
                          ? 'Re-upload requested by owner'
                          : 'Application pending owner review',
                  style: context.tfText.titleSmall?.copyWith(color: tone),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isRejected
                ? note
                : isReupload
                    ? note
                    : 'Downtown Hub is reviewing your vehicle, plate, and license photos.',
            style: context.tfText.bodySmall,
          ),
          const SizedBox(height: 10),
          TfOutlinedButton(
            label: isRejected
                ? 'Contact Hub Support'
                : isReupload
                    ? 'Update Verification Photos'
                    : 'Review Submitted Photos',
            compact: true,
            onPressed: () => TfNav.push(
              context,
              isRejected
                  ? AppRoutes.driverIncidentSupport
                  : AppRoutes.driverRegistration,
            ),
          ),
        ],
      ),
    );
  }
}

/// 24. Driver Registration & Onboarding (`driver_registration_onboarding`)
class DriverRegistrationOnboardingScreen extends StatefulWidget {
  const DriverRegistrationOnboardingScreen({super.key});

  @override
  State<DriverRegistrationOnboardingScreen> createState() =>
      _DriverRegistrationOnboardingScreenState();
}

class _DriverRegistrationOnboardingScreenState
    extends State<DriverRegistrationOnboardingScreen> {
  final _nameCtrl = TextEditingController(text: 'Carlo Mendoza');
  final _emailCtrl = TextEditingController(text: 'carlo.driver@tidefold.app');
  final _phoneCtrl = TextEditingController(text: '+63 918 442 7104');
  final _plateCtrl = TextEditingController(text: 'NGR 4821');
  final _licenseCtrl = TextEditingController(text: 'N04-18-029411');
  final _payoutCtrl = TextEditingController(text: '+63 918 442 7104');
  final _bankAcctCtrl = TextEditingController(text: '1029 4481 9203');
  String _vehicleType = 'Delivery Van';
  String _payoutMethod = 'GCash';
  String _bankName = 'BPI (Bank of the Philippine Islands)';
  bool _licenseFrontWarning = true;
  bool _submitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _plateCtrl.dispose();
    _licenseCtrl.dispose();
    _payoutCtrl.dispose();
    _bankAcctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      showDesktopSidebar: false,
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Driver Sign Up',
          currentRoute: AppRoutes.driverRegistration,
          backFallbackRoute: AppRoutes.driverSignIn,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Apply as a courier',
                      style: TideFoldTypography.display(context, size: 25)),
                  const SizedBox(height: 4),
                  Text(
                    'Register your email, vehicle, and payout details for hub owner approval.',
                    style: context.tfText.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Text('Full name', style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(controller: _nameCtrl),
                  const SizedBox(height: 12),
                  Text('Email account', style: context.tfText.labelMedium),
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
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Vehicle type',
                                style: context.tfText.labelMedium),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _vehicleType,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                    value: 'Delivery Van',
                                    child: Text('Delivery Van')),
                                DropdownMenuItem(
                                    value: 'Motorcycle Box',
                                    child: Text('Motorcycle Box')),
                                DropdownMenuItem(
                                    value: 'Compact Hatchback',
                                    child: Text('Compact Hatchback')),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _vehicleType = v);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Plate number',
                                style: context.tfText.labelMedium),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _plateCtrl,
                              style: TideFoldTypography.mono(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text("Driver's license ID",
                      style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _licenseCtrl,
                    style: TideFoldTypography.mono(context),
                  ),
                  const SizedBox(height: 18),

                  const TfSectionHeader(
                    title: 'Verification photos',
                    trailingText: '4 / 4 attached',
                  ),
                  const SizedBox(height: 10),
                  if (_licenseFrontWarning) ...[
                    TfCard(
                      tonal: true,
                      borderColor: c.secondary,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.photo_camera_rounded, color: c.secondary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Re-upload requested · License Front',
                                  style: context.tfText.titleSmall
                                      ?.copyWith(color: c.secondary),
                                ),
                                Text(
                                  state.applicantReviewNote,
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  _VerificationPhotoTile(
                    title: 'Proof of vehicle',
                    subtitle: 'White Transit Van',
                    icon: Icons.local_shipping_rounded,
                    flagged: false,
                    onRetake: () {},
                  ),
                  const SizedBox(height: 8),
                  _VerificationPhotoTile(
                    title: 'Proof of plate number',
                    subtitle: 'Plate ${_plateCtrl.text}',
                    icon: Icons.directions_car_rounded,
                    flagged: false,
                    onRetake: () {},
                  ),
                  const SizedBox(height: 8),
                  Text("Driver's license (front & back)",
                      style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _VerificationPhotoTile(
                          title: 'Front',
                          subtitle: _licenseFrontWarning ? 'Retake' : 'Clear',
                          icon: Icons.badge_rounded,
                          flagged: _licenseFrontWarning,
                          onRetake: () =>
                              setState(() => _licenseFrontWarning = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _VerificationPhotoTile(
                          title: 'Back',
                          subtitle: 'Verified',
                          icon: Icons.credit_card_rounded,
                          flagged: false,
                          onRetake: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Text('Payout e-wallet', style: context.tfText.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['GCash', 'Maya', 'GoTyme', 'Bank'].map((m) {
                      final active = _payoutMethod == m;
                      return ChoiceChip(
                        label: Text(m),
                        selected: active,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : c.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setState(() => _payoutMethod = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  if (_payoutMethod != 'Bank') ...[
                    Text('$_payoutMethod payout number',
                        style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _payoutCtrl,
                      style: TideFoldTypography.mono(context),
                    ),
                  ] else
                    TfCard(
                      tonal: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TfSectionHeader(
                            title: 'Bank account setup',
                            trailingText: 'Full bank setup',
                            onTrailingTap: () =>
                                TfNav.push(context, AppRoutes.driverBankSetup),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _bankName,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                  value: 'BPI (Bank of the Philippine Islands)',
                                  child: Text('BPI')),
                              DropdownMenuItem(
                                  value: 'BDO Unibank', child: Text('BDO')),
                              DropdownMenuItem(
                                  value: 'UnionBank', child: Text('UnionBank')),
                              DropdownMenuItem(
                                  value: 'Metrobank', child: Text('Metrobank')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _bankName = v);
                            },
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _bankAcctCtrl,
                            style: TideFoldTypography.mono(context),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),

                  if (!_submitted)
                    TfPrimaryButton(
                      label: 'Submit Driver Application',
                      onPressed: () {
                        state.setApplicantReview(status: 'pending');
                        setState(() => _submitted = true);
                      },
                    )
                  else
                    TfCard(
                      borderColor: c.success,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified_user_rounded,
                                  color: c.success),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Application sent to Downtown Hub',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'The shop owner will review your license and vehicle details. You will get an SMS once approved.',
                            style: context.tfText.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          TfPrimaryButton(
                            label: 'Preview Driver Dispatch',
                            onPressed: () => TfNav.go(
                              context,
                              AppRoutes.driverDispatchRoute,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already approved? ', style: context.tfText.bodySmall),
                TextButton(
                  onPressed: () => TfNav.go(context, AppRoutes.driverSignIn),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationPhotoTile extends StatelessWidget {
  const _VerificationPhotoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.flagged,
    required this.onRetake,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool flagged;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return TfCard(
      padding: const EdgeInsets.all(10),
      borderColor: flagged ? c.secondary : null,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: (flagged ? c.secondary : c.success).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              flagged ? Icons.warning_rounded : Icons.check_circle_rounded,
              color: flagged ? c.secondary : c.success,
              size: 17,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.tfText.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: context.tfText.labelSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRetake,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Retake',
              style: TextStyle(
                fontSize: 12,
                color: flagged ? c.secondary : c.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 25. Driver Dispatch & Route (`driver_dispatch_route`)
class DriverDispatchRouteScreen extends StatefulWidget {
  const DriverDispatchRouteScreen({super.key});

  @override
  State<DriverDispatchRouteScreen> createState() =>
      _DriverDispatchRouteScreenState();
}

class _DriverDispatchRouteScreenState extends State<DriverDispatchRouteScreen> {
  bool _drawerOpen = false;
  bool _hasUnread = true;
  final _quickMsgCtrl = TextEditingController();

  @override
  void dispose() {
    _quickMsgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final activeStop = state.driverStops.first;
    final remaining = state.driverStops.where((s) => !s.completed).length;
    final stainTag = state.carePreference.taggedStains.isEmpty
        ? 'Coffee / Tea'
        : state.carePreference.taggedStains.first;
    final isCod = state.selectedPaymentMethod == 'cod';

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: '$remaining ${remaining == 1 ? 'stop' : 'stops'} left',
          subtitle: '#D-12 · Marcus',
          currentRoute: AppRoutes.driverDispatchRoute,
          extraActions: [
            TfOutlinedButton(
              label: 'End Shift',
              icon: Icons.logout_rounded,
              fullWidth: false,
              compact: true,
              onPressed: () =>
                  TfNav.push(context, AppRoutes.driverShiftSummary),
            ),
            const SizedBox(width: 6),
            TfCircleIconButton(
              size: 36,
              icon: Icons.notifications_none_rounded,
              badgeDot: _hasUnread,
              onTap: () => setState(() {
                _drawerOpen = !_drawerOpen;
                _hasUnread = false;
              }),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Customer Message Notification Banner
            TfCard(
              borderColor: c.oceanBlue.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.chat_rounded,
                            size: 18, color: c.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('New customer message',
                                    style: context.tfText.titleSmall),
                                Text(
                                  '2m ago',
                                  style: TideFoldTypography.mono(
                                    context,
                                    size: 11,
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Text('Maya Lin · #TF-4082',
                                style: context.tfText.labelSmall),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () => setState(() {
                          _drawerOpen = !_drawerOpen;
                          _hasUnread = false;
                        }),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: const Text('Message'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"Gate code is #4412 — please leave with the lobby concierge."',
                    style: context.tfText.bodySmall?.copyWith(
                      color: c.onSurface,
                    ),
                  ),
                  if (_drawerOpen) ...[
                    const Divider(height: 20),
                    TfSectionHeader(
                      title: 'Quick reply · Maya Lin',
                      trailingText: 'Full chat thread',
                      onTrailingTap: () =>
                          TfNav.push(context, AppRoutes.driverChatDriverView),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final q in [
                          'Arriving in 5m',
                          'At concierge',
                          'On my way',
                        ])
                          ActionChip(
                            label: Text(q),
                            onPressed: () => state.addDriverCustomerMessage(
                              senderRole: 'driver',
                              text: q,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quickMsgCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Message customer...',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TfCircleIconButton(
                          size: 40,
                          filled: true,
                          icon: Icons.send_rounded,
                          onTap: () {
                            state.addDriverCustomerMessage(
                              senderRole: 'driver',
                              text: _quickMsgCtrl.text,
                            );
                            _quickMsgCtrl.clear();
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Active Stop Card
            TfCard(
              highlighted: true,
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
                              'STOP #2 · ${activeStop.type}',
                              style: TideFoldTypography.mono(
                                context,
                                size: 11.5,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(activeStop.address,
                                style: context.tfText.titleLarge),
                            Text(
                              '${activeStop.customerName} · Order ${activeStop.orderId} (8 kg)',
                              style: context.tfText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TfStatusPill(
                        label: activeStop.window,
                        color: c.primary,
                        showDot: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 16, color: c.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            activeStop.notes,
                            style: context.tfText.bodySmall
                                ?.copyWith(color: c.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.dry_cleaning_rounded,
                          size: 16, color: c.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text('Delicates · Hang-dry bag',
                            style: context.tfText.bodySmall),
                      ),
                      TfStatusPill(
                        label: stainTag,
                        color: c.primary,
                        showDot: false,
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Icon(
                        isCod
                            ? Icons.payments_rounded
                            : Icons.qr_code_2_rounded,
                        color: isCod ? c.warning : c.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCod
                                  ? 'Collect COD on arrival'
                                  : 'Paid via GCash',
                              style: context.tfText.titleSmall,
                            ),
                            Text(
                              isCod
                                  ? '₱360.00 cash due from customer'
                                  : 'Ref TF-GC-908412 · No cash due',
                              style: context.tfText.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('₱360.00',
                              style: TideFoldTypography.mono(context)),
                          TfStatusPill(
                            label: isCod ? 'Collect' : 'Paid',
                            color: isCod ? c.warning : c.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TfInteractiveMap(
                    height: 152,
                    showRoute: true,
                    pinLabel: activeStop.address.split(',').first,
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: TfPhotoBanner(
                      height: 124,
                      icon: Icons.photo_camera_rounded,
                      badgeText: 'Proof of dispatch · 6:28 PM',
                      label: 'Concierge handover photo attached',
                      accentColor: c.success,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TfOutlinedButton(
                          label: 'Navigate',
                          icon: Icons.navigation_rounded,
                          compact: true,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('Opening route to ${activeStop.address}'),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TfPrimaryButton(
                          label: activeStop.completed
                              ? 'Completed ✓'
                              : isCod
                                  ? 'Collect ₱360 & Deliver'
                                  : 'Delivered',
                          icon: Icons.check_circle_rounded,
                          onPressed: () =>
                              state.completeDriverStop(activeStop.id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const TfSectionHeader(title: 'Upcoming stops'),
            const SizedBox(height: 10),
            for (final stop in state.driverStops.skip(1)) ...[
              TfCard(
                onTap: () => state.completeDriverStop(stop.id),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${stop.id.toUpperCase().replaceAll('-', ' #')} · ${stop.type}',
                            style: TideFoldTypography.mono(
                              context,
                              size: 11.5,
                              color: c.secondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(stop.address, style: context.tfText.titleSmall),
                          Text(
                            '${stop.customerName} · ${stop.orderId} · ${stop.notes}',
                            style: context.tfText.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(stop.window,
                            style: TideFoldTypography.mono(context, size: 12)),
                        const SizedBox(height: 4),
                        TfStatusPill(
                          label: stop.completed
                              ? 'Done'
                              : stop.notes.contains('COD')
                                  ? 'COD · Collect'
                                  : 'Prepaid',
                          color: stop.completed
                              ? c.success
                              : stop.notes.contains('COD')
                                  ? c.warning
                                  : c.success,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        bottomNavigationBar: TfDriverBottomNav(
          currentIndex: 0,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 26. Driver Scan Bag (`driver_scan_bag`)
class DriverScanBagScreen extends StatefulWidget {
  const DriverScanBagScreen({super.key});

  @override
  State<DriverScanBagScreen> createState() => _DriverScanBagScreenState();
}

class _DriverScanBagScreenState extends State<DriverScanBagScreen> {
  bool _flashOn = false;
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Scan Bag',
          subtitle: 'Route #D-12 · Marcus R.',
          currentRoute: AppRoutes.driverScanBag,
          extraActions: [
            TfStatusPill(label: 'On Route', color: c.success),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Camera viewfinder card
            TfCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  children: [
                    Container(
                      height: 215,
                      color: const Color(0xFF031427),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const TfQrCodeWidget(
                              data: 'TIDEFOLD:BAG:TF-4082-A:MAYA_LIN:8KG',
                              size: 118,
                              caption: 'TAG #TF-4082-A',
                            ),
                            if (_flashOn)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  'Flashlight Active',
                                  style: TextStyle(
                                    color: Color(0xFF94CCFF),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Align bag tag QR inside frame',
                              style: context.tfText.bodySmall,
                            ),
                          ),
                          TfCircleIconButton(
                            size: 36,
                            filled: _flashOn,
                            icon: Icons.flashlight_on_rounded,
                            onTap: () => setState(() => _flashOn = !_flashOn),
                          ),
                          const SizedBox(width: 8),
                          TfOutlinedButton(
                            label: 'Enter ID',
                            icon: Icons.keyboard_rounded,
                            fullWidth: false,
                            compact: true,
                            onPressed: () {
                              final ctrl = TextEditingController(
                                text: '#TF-4095-A',
                              );
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Manual Bag Tag Entry'),
                                  content: TextField(
                                    controller: ctrl,
                                    style: TideFoldTypography.mono(context),
                                    decoration: const InputDecoration(
                                      labelText: 'Bag Tag ID',
                                      hintText: '#TF-4095-A',
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () {
                                        final tag = ctrl.text.trim().isEmpty
                                            ? '#TF-4095-A'
                                            : ctrl.text.trim();
                                        state.addScannedBag(
                                          'Manual Scan · $tag · Pickup · 1 bag · 7 kg · Just now',
                                        );
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Log Bag Tag'),
                                    ),
                                  ],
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

            // Detected bag card
            TfCard(
              highlighted: true,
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
                              'TAG #TF-4082-A',
                              style: TideFoldTypography.mono(
                                context,
                                size: 12,
                                color: c.primary,
                              ),
                            ),
                            Text('Maya Lin · 2 Bags (8 kg)',
                                style: context.tfText.titleLarge),
                            Text('412 Elm St, Apt 4B · Drop-off',
                                style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                      TfStatusPill(label: 'Matched', color: c.success),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TfPrimaryButton(
                    label: _confirmed ? 'Bag Scan Confirmed ✓' : 'Confirm Bag Scan',
                    icon: Icons.check_circle_rounded,
                    onPressed: () {
                      if (!_confirmed) {
                        state.addScannedBag(
                          'Maya Lin · #TF-4082-A · Drop-off · 2 bags · 8 kg · Just now',
                        );
                        setState(() => _confirmed = true);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const TfSectionHeader(title: 'Scanned this shift'),
            const SizedBox(height: 10),
            for (final entry in state.scannedBags) ...[
              TfCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: c.success),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(entry, style: context.tfText.bodySmall?.copyWith(color: c.onSurface)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
        bottomNavigationBar: TfDriverBottomNav(
          currentIndex: 1,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 27. Driver–Customer Chat (Driver View) (`driver_customer_chat_driver_view`)
class DriverCustomerChatDriverViewScreen extends StatefulWidget {
  const DriverCustomerChatDriverViewScreen({super.key});

  @override
  State<DriverCustomerChatDriverViewScreen> createState() =>
      _DriverCustomerChatDriverViewScreenState();
}

class _DriverCustomerChatDriverViewScreenState
    extends State<DriverCustomerChatDriverViewScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send(AppState state, String text) {
    if (text.trim().isEmpty) return;
    state.addDriverCustomerMessage(senderRole: 'driver', text: text);
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Maya Lin · Customer',
          subtitle: 'Stop #2 · #TF-4082 · 412 Elm St',
          currentRoute: AppRoutes.driverChatDriverView,
          backFallbackRoute: AppRoutes.driverDispatchRoute,
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: TfStatusPill(
                      label: 'TODAY · 6:21 PM',
                      color: c.onSurfaceVariant,
                      showDot: false,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final m in state.driverCustomerMessages) ...[
                    Align(
                      alignment: m.senderRole == 'driver'
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 310),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: m.senderRole == 'driver'
                              ? c.primary
                              : c.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(18),
                          border: m.senderRole == 'driver'
                              ? null
                              : Border.all(
                                  color: c.outlineVariant.withValues(alpha: 0.5),
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.text,
                              style: context.tfText.bodyMedium?.copyWith(
                                color: m.senderRole == 'driver'
                                    ? c.onPrimary
                                    : c.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.timestamp,
                              style: TideFoldTypography.mono(
                                context,
                                size: 10.5,
                                color: m.senderRole == 'driver'
                                    ? c.onPrimary.withValues(alpha: 0.78)
                                    : c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                          for (final q in [
                            'Arriving in 5 mins',
                            'At lobby concierge',
                            'On my way',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(q),
                                onPressed: () => _send(state, q),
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
                              hintText: 'Message Maya Lin...',
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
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

/// 28. Driver Dispatch Support & Incident (`driver_dispatch_support_incident`)
class DriverDispatchSupportIncidentScreen extends StatefulWidget {
  const DriverDispatchSupportIncidentScreen({super.key});

  @override
  State<DriverDispatchSupportIncidentScreen> createState() =>
      _DriverDispatchSupportIncidentScreenState();
}

class _DriverDispatchSupportIncidentScreenState
    extends State<DriverDispatchSupportIncidentScreen> {
  int _tab = 0; // 0 = Chat, 1 = Incident, 2 = Call Hub
  final _chatCtrl = TextEditingController();
  final _orderCtrl = TextEditingController(text: '#TF-4082');
  final _descCtrl = TextEditingController();
  String _category = 'Missing Bag';
  bool _incidentSubmitted = false;
  bool _inCall = false;
  bool _callbackQueued = false;
  int _secs = 0;
  Timer? _timer;

  void _startCall() {
    setState(() {
      _inCall = true;
      _secs = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secs++);
    });
  }

  void _endCall() {
    _timer?.cancel();
    setState(() => _inCall = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chatCtrl.dispose();
    _orderCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Dispatch Support',
          subtitle: 'Courier #D-12 · Downtown Hub',
          currentRoute: AppRoutes.driverIncidentSupport,
          backFallbackRoute: AppRoutes.driverProfileAbout,
          extraActions: [
            TfCircleIconButton(
              size: 36,
              filled: _tab == 2,
              icon: Icons.call_rounded,
              onTap: () => setState(() => _tab = 2),
            ),
          ],
        ),
        body: Column(
          children: [
            // 3-tab segmented switcher
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    for (final item in [
                      (0, Icons.chat_rounded, 'Chat'),
                      (1, Icons.report_problem_rounded, 'Incident'),
                      (2, Icons.call_rounded, 'Call Hub'),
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
                                Icon(item.$2,
                                    size: 15,
                                    color: _tab == item.$1
                                        ? c.primary
                                        : c.onSurfaceVariant),
                                const SizedBox(width: 5),
                                Text(
                                  item.$3,
                                  style: context.tfText.labelSmall?.copyWith(
                                    color: _tab == item.$1
                                        ? c.primary
                                        : c.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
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
            // Persistent route context
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TfCard(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Icon(Icons.local_shipping_rounded,
                        size: 18, color: c.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Route #R-12 · Stop 2/6',
                              style: TideFoldTypography.mono(context, size: 12)),
                          Text('Order #TF-4082 · BGC High Street',
                              style: context.tfText.labelSmall),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          TfNav.go(context, AppRoutes.driverDispatchRoute),
                      child: const Text('Route'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            if (_tab == 0)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final topic in [
                                'Customer unreachable',
                                'Gate or parking delay',
                                'Bag tag mismatch',
                                'Vehicle issue',
                              ])
                                ActionChip(
                                  label: Text(topic),
                                  onPressed: () =>
                                      state.addDispatchMessage(topic),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (final m in state.dispatchMessages)
                            Align(
                              alignment: m.senderRole == 'driver'
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 310),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: m.senderRole == 'driver'
                                      ? c.primary
                                      : c.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(18),
                                  border: m.senderRole == 'driver'
                                      ? null
                                      : Border.all(
                                          color: c.outlineVariant
                                              .withValues(alpha: 0.5),
                                        ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (m.senderRole != 'driver')
                                      Text(
                                        m.senderName,
                                        style:
                                            context.tfText.labelSmall?.copyWith(
                                          color: c.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    Text(
                                      m.text,
                                      style: context.tfText.bodyMedium?.copyWith(
                                        color: m.senderRole == 'driver'
                                            ? c.onPrimary
                                            : c.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _chatCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Message Downtown Dispatch...',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TfCircleIconButton(
                            size: 42,
                            filled: true,
                            icon: Icons.send_rounded,
                            onTap: () {
                              state.addDispatchMessage(_chatCtrl.text);
                              _chatCtrl.clear();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (_tab == 1)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_incidentSubmitted) ...[
                      TfCard(
                        borderColor: c.success,
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: c.success),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Incident logged · #INC-2041',
                                      style: context.tfText.titleSmall),
                                  Text(
                                    'Downtown Dispatch has received your report and flagged ${_orderCtrl.text} for review.',
                                    style: context.tfText.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text('Incident category',
                        style: context.tfText.titleSmall),
                    const SizedBox(height: 8),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 3.1,
                      children: [
                        'Missing Bag',
                        'Damaged Garment',
                        'Customer No-Show',
                        'Road / Vehicle',
                      ].map((cat) {
                        final active = _category == cat;
                        return ChoiceChip(
                          label: Center(child: Text(cat)),
                          selected: active,
                          labelStyle: TextStyle(
                            color: active ? Colors.white : c.onSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text('Order or bag tag ID',
                        style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _orderCtrl,
                      style: TideFoldTypography.mono(context),
                    ),
                    const SizedBox(height: 12),
                    Text('What happened?', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Describe missing bag tag, access issue, or vehicle delay...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TfCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.photo_camera_rounded, color: c.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Photo evidence',
                                    style: context.tfText.titleSmall),
                                Text('bag_proof_4082.jpg attached',
                                    style: context.tfText.labelSmall),
                              ],
                            ),
                          ),
                          TfOutlinedButton(
                            label: 'Retake',
                            fullWidth: false,
                            compact: true,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TfPrimaryButton(
                      label: 'Submit Incident Report',
                      icon: Icons.report_problem_rounded,
                      onPressed: () {
                        state.submitIncident(
                          category: _category,
                          orderId: _orderCtrl.text.trim(),
                          description: _descCtrl.text.trim(),
                        );
                        setState(() => _incidentSubmitted = true);
                      },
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
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              color: c.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.headset_mic_rounded,
                                size: 38, color: c.primary),
                          ),
                          const SizedBox(height: 12),
                          Text('Downtown Dispatch Desk',
                              style: TideFoldTypography.display(context,
                                  size: 22)),
                          Text('Bea & Shift Lead · Priority courier line',
                              style: context.tfText.bodySmall),
                          if (_inCall) ...[
                            const SizedBox(height: 10),
                            Text(
                              '${(_secs ~/ 60).toString().padLeft(2, '0')}:${(_secs % 60).toString().padLeft(2, '0')}',
                              style: TideFoldTypography.mono(
                                context,
                                size: 22,
                                color: c.success,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TfPrimaryButton(
                              label: 'End Call',
                              icon: Icons.call_end_rounded,
                              destructive: true,
                              onPressed: _endCall,
                            ),
                          ] else ...[
                            const SizedBox(height: 16),
                            TfPrimaryButton(
                              label: 'Start Dispatch Call',
                              icon: Icons.call_rounded,
                              onPressed: _startCall,
                            ),
                            const SizedBox(height: 8),
                            Text('Avg answer: under 15 seconds',
                                style: context.tfText.labelSmall),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TfCard(
                      child: Row(
                        children: [
                          Icon(Icons.phone_in_talk_rounded, color: c.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hub Dispatch Line',
                                    style: context.tfText.titleSmall),
                                Text('+63 2 8842 1955 · 24/7',
                                    style: TideFoldTypography.mono(context,
                                        size: 12)),
                              ],
                            ),
                          ),
                          TfOutlinedButton(
                            label: 'Dial',
                            fullWidth: false,
                            compact: true,
                            onPressed: () {},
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
                                Text('Shift lead callback',
                                    style: context.tfText.titleSmall),
                                Text(
                                  _callbackQueued
                                      ? 'Shift lead callback queued · ~2 mins'
                                      : 'Rings your courier phone in 2 mins',
                                  style: context.tfText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () =>
                                setState(() => _callbackQueued = true),
                            child: Text(
                                _callbackQueued ? 'Requested' : 'Request'),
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

/// 29. Driver Earnings (`driver_earnings`)
class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final method = state.driverPayoutMethod;

    const trips = [
      ('#TF-4082 · Maya Lin', 'Drop-off · ₱50 tip · 6:28 PM', '+₱185.00'),
      ('#TF-4091 · Liam K.', 'Pickup · 6 kg · 6:12 PM', '+₱140.00'),
      ('#TF-4078 · Elena V.', 'Drop-off · ₱40 tip · 5:54 PM', '+₱175.00'),
    ];

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Earnings',
          subtitle: 'Route #D-12 · Marcus R.',
          currentRoute: AppRoutes.driverEarnings,
          extraActions: [TfStatusPill(label: 'On Route', color: c.success)],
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
                            Text("Today's payout",
                                style: context.tfText.bodySmall),
                            Text(
                              '₱1,480.00',
                              style: TideFoldTypography.display(
                                context,
                                size: 32,
                              ),
                            ),
                            Text('8 completed stops · 18.5 km',
                                style: context.tfText.labelSmall),
                          ],
                        ),
                      ),
                      TfStatusPill(
                        label: method,
                        icon: Icons.account_balance_wallet_rounded,
                        color: c.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Payout destination', style: context.tfText.labelMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: ['GCash', 'Maya', 'GoTyme', 'Bank'].map((m) {
                      final active = method == m;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: m == 'Bank' ? 0 : 6),
                          child: ChoiceChip(
                            label: Center(child: Text(m)),
                            selected: active,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                            ),
                            onSelected: (_) =>
                                state.updateDriverPayout(method: m),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (method == 'Bank') ...[
                    const SizedBox(height: 12),
                    TfCard(
                      tonal: true,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_rounded, color: c.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BPI · •••• ${state.driverBank.accountLast4}',
                                  style: context.tfText.titleSmall,
                                ),
                                Text('InstaPay · Ready',
                                    style: context.tfText.labelSmall),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                TfNav.push(context, AppRoutes.driverBankSetup),
                            child: const Text('Set up bank'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TfPrimaryButton(
                    label: 'Cash Out ₱1,480 via $method',
                    icon: Icons.payments_rounded,
                    onPressed: () {
                      state.configureOtp(
                        context: 'payout',
                        channel: 'phone',
                        target: '+63 918 442 7810',
                      );
                      TfNav.push(context, AppRoutes.otpVerification);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: TfMetricCard(
                    label: 'Base & distance',
                    value: '₱1,120.00',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TfMetricCard(
                    label: 'Customer tips',
                    value: '₱360.00',
                    accentColor: c.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const TfSectionHeader(title: 'Completed stops'),
            const SizedBox(height: 10),
            for (final t in trips) ...[
              TfCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.$1, style: context.tfText.titleSmall),
                          Text(t.$2, style: context.tfText.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      t.$3,
                      style: TideFoldTypography.mono(
                        context,
                        size: 14,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
        bottomNavigationBar: TfDriverBottomNav(
          currentIndex: 2,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 30. Driver Shift Summary (`driver_shift_summary`)
class DriverShiftSummaryScreen extends StatefulWidget {
  const DriverShiftSummaryScreen({super.key});

  @override
  State<DriverShiftSummaryScreen> createState() =>
      _DriverShiftSummaryScreenState();
}

class _DriverShiftSummaryScreenState extends State<DriverShiftSummaryScreen> {
  final _checks = [true, true, false, false];
  bool _clockedOut = false;

  static const _items = [
    'All bags scanned into Downtown Hub',
    'Transit Van NGR 4821 parked & locked',
    'COD cash (₱1,290.00) remitted to Hub cashier',
    'Hub key & QR scanner docked',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Shift Summary',
          subtitle: 'Route #D-12 · Marcus Reyes',
          currentRoute: AppRoutes.driverShiftSummary,
          backFallbackRoute: AppRoutes.driverDispatchRoute,
          extraActions: [
            TfStatusPill(
              label: _clockedOut ? 'Clocked Out' : 'Wrap-Up',
              color: _clockedOut ? c.primary : c.success,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (_clockedOut) ...[
              TfCard(
                borderColor: c.success,
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: c.success),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Shift closed · 8:45 PM',
                              style: context.tfText.titleSmall),
                          Text(
                            'Your ₱1,480.00 shift payout is queued for your verified payout account. Next shift starts tomorrow at 7:00 AM.',
                            style: context.tfText.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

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
                            Text("Today's shift earnings",
                                style: context.tfText.bodySmall),
                            Text(
                              '₱1,480.00',
                              style: TideFoldTypography.display(
                                context,
                                size: 32,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.payments_rounded, color: c.primary),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text('Hours', style: context.tfText.labelSmall),
                            Text('7h 45m',
                                style: TideFoldTypography.mono(context)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text('Stops', style: context.tfText.labelSmall),
                            Text('12 / 12',
                                style: TideFoldTypography.mono(context)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text('On-time', style: context.tfText.labelSmall),
                            Text(
                              '100%',
                              style: TideFoldTypography.mono(
                                context,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.9,
              children: const [
                TfMetricCard(label: 'Pickups', value: '7 bags'),
                TfMetricCard(label: 'Drop-offs', value: '5 orders'),
                TfMetricCard(label: 'Total weight', value: '64.5 kg'),
                TfMetricCard(label: 'Distance', value: '38.4 km'),
              ],
            ),
            const SizedBox(height: 14),

            TfSectionHeader(
              title: 'COD cash collected',
              trailingWidget:
                  TfStatusPill(label: '3 COD stops', color: c.warning),
            ),
            const SizedBox(height: 8),
            TfCard(
              child: Column(
                children: [
                  for (final row in const [
                    ('#TF-4094 · Priya S.', '₱640.00'),
                    ('#TF-4088 · Noah T.', '₱290.00'),
                    ('#TF-4075 · Carlo M.', '₱360.00'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(row.$1, style: context.tfText.bodySmall),
                          Text(row.$2,
                              style: TideFoldTypography.mono(context, size: 13)),
                        ],
                      ),
                    ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cash to remit at Hub',
                          style: context.tfText.titleSmall),
                      Text(
                        '₱1,290.00',
                        style: TideFoldTypography.mono(
                          context,
                          size: 15,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            const TfSectionHeader(title: 'End-of-shift handover'),
            const SizedBox(height: 8),
            TfCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: List.generate(_items.length, (i) {
                  return CheckboxListTile(
                    value: _checks[i],
                    title: Text(_items[i], style: context.tfText.bodySmall),
                    onChanged: (v) => setState(() => _checks[i] = v ?? false),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            TfPrimaryButton(
              label: _clockedOut
                  ? 'Return to Driver Sign In'
                  : 'End Shift & Clock Out',
              icon: Icons.logout_rounded,
              onPressed: () {
                if (!_clockedOut) {
                  setState(() => _clockedOut = true);
                } else {
                  TfNav.go(context, AppRoutes.driverSignIn);
                }
              },
            ),
            const SizedBox(height: 10),
            TfOutlinedButton(
              label: 'View Payout & Earnings',
              onPressed: () => TfNav.go(context, AppRoutes.driverEarnings),
            ),
          ],
        ),
      ),
    );
  }
}

/// 31. Driver Profile & About (`driver_profile_about`)
class DriverProfileAboutScreen extends StatefulWidget {
  const DriverProfileAboutScreen({super.key});

  @override
  State<DriverProfileAboutScreen> createState() =>
      _DriverProfileAboutScreenState();
}

class _DriverProfileAboutScreenState extends State<DriverProfileAboutScreen> {
  late TextEditingController _plateCtrl;
  late TextEditingController _licenseCtrl;
  late TextEditingController _payoutCtrl;
  bool _vehicleSaved = false;
  bool _payoutSaved = false;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      final state = AppStateScope.of(context);
      _plateCtrl = TextEditingController(text: state.driverProfile.licensePlate);
      _licenseCtrl = TextEditingController(text: state.driverLicenseId);
      _payoutCtrl = TextEditingController(text: state.driverPayoutNumber);
      _inited = true;
    }
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _licenseCtrl.dispose();
    _payoutCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final p = state.driverProfile;

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: TfSubAppBar(
          title: 'Driver Profile',
          subtitle: 'Courier #D-12 · Downtown Hub',
          currentRoute: AppRoutes.driverProfileAbout,
          extraActions: [TfStatusPill(label: 'Verified', color: c.success)],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            TfCard(
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: c.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.local_shipping_rounded,
                        color: c.primary, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.fullName, style: context.tfText.titleLarge),
                        Text(p.email, style: context.tfText.bodySmall),
                        const SizedBox(height: 5),
                        TfStatusPill(
                          label: '${p.driverRating} ★ · ${p.completedTrips} trips',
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
                        TfNav.push(context, AppRoutes.editDriverProfile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Vehicle & License Setup
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TfSectionHeader(
                    title: 'Vehicle & license setup',
                    trailingText: _vehicleSaved ? 'Saved' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _plateCtrl,
                          style: TideFoldTypography.mono(context),
                          decoration:
                              const InputDecoration(labelText: 'Plate number'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _licenseCtrl,
                          style: TideFoldTypography.mono(context),
                          decoration:
                              const InputDecoration(labelText: 'License ID'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TfOutlinedButton(
                    label: 'Save Vehicle & License',
                    compact: true,
                    onPressed: () {
                      state.updateDriverProfile(
                        licensePlate: _plateCtrl.text.trim(),
                        licenseId: _licenseCtrl.text.trim(),
                      );
                      setState(() => _vehicleSaved = true);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Payout Setup
            TfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TfSectionHeader(
                    title: 'Payout setup',
                    trailingText: 'Full bank setup',
                    onTrailingTap: () =>
                        TfNav.push(context, AppRoutes.driverBankSetup),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: ['GCash', 'Maya', 'GoTyme', 'Bank'].map((m) {
                      final active = state.driverPayoutMethod == m;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: m == 'Bank' ? 0 : 6),
                          child: ChoiceChip(
                            label: Center(child: Text(m)),
                            selected: active,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : c.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                            ),
                            onSelected: (_) =>
                                state.updateDriverPayout(method: m),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _payoutCtrl,
                    style: TideFoldTypography.mono(context),
                    decoration: InputDecoration(
                      labelText: '${state.driverPayoutMethod} payout number',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _payoutSaved
                              ? 'Updated: ${state.driverPayoutMethod} · ${_payoutCtrl.text}'
                              : 'Active: ${state.driverPayoutMethod} · ${state.driverPayoutNumber}',
                          style: context.tfText.labelSmall?.copyWith(
                            color: _payoutSaved
                                ? c.success
                                : c.onSurfaceVariant,
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          state.updateDriverPayout(
                            method: state.driverPayoutMethod,
                            number: _payoutCtrl.text.trim(),
                          );
                          setState(() => _payoutSaved = true);
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: const Text('Update Payout'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // About & Courier Info
            TfCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: c.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('About Tide & Fold Courier',
                                  style: context.tfText.titleSmall),
                              const SizedBox(height: 3),
                              Text(
                                'Tide & Fold couriers connect Downtown Hub with doorstep customers. Scan every garment bag at pickup and drop-off and capture proof photos at concierge or porch delivery.',
                                style: context.tfText.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.support_agent_rounded, color: c.primary),
                    title: const Text('Dispatch & driver support'),
                    subtitle: const Text('24/7 live chat & hub hotline'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        TfNav.push(context, AppRoutes.driverIncidentSupport),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.verified_user_rounded, color: c.primary),
                    title: const Text('App version & terms'),
                    subtitle: Text(
                      'v2.4.1 · Courier Partner SOP',
                      style: TideFoldTypography.mono(context, size: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TfOutlinedButton(
              label: 'Sign Out',
              icon: Icons.logout_rounded,
              onPressed: () => TfNav.go(context, AppRoutes.driverSignIn),
            ),
          ],
        ),
        bottomNavigationBar: TfDriverBottomNav(
          currentIndex: 3,
          onNavigate: (r) => TfNav.go(context, r),
        ),
      ),
    );
  }
}

/// 32. Edit Driver Profile (`edit_driver_profile`)
class EditDriverProfileScreen extends StatefulWidget {
  const EditDriverProfileScreen({super.key});

  @override
  State<EditDriverProfileScreen> createState() =>
      _EditDriverProfileScreenState();
}

class _EditDriverProfileScreenState extends State<EditDriverProfileScreen> {
  final _nameCtrl = TextEditingController(text: 'Marcus Reyes');
  final _emailCtrl = TextEditingController(text: 'marcus.driver@tidefold.app');
  final _phoneCtrl = TextEditingController(text: '+63 917 555 0198');
  final _vehicleCtrl = TextEditingController(text: 'White Transit Van · NGR 4821');
  final _licenseCtrl = TextEditingController(text: 'N04-18-029411');
  bool _saved = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _vehicleCtrl.dispose();
    _licenseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Edit Driver Profile',
          subtitle: 'Courier #D-12 · Downtown Hub',
          currentRoute: AppRoutes.editDriverProfile,
          backFallbackRoute: AppRoutes.driverProfileAbout,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            if (_saved) ...[
              TfCard(
                borderColor: c.success,
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: c.success),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Courier profile & vehicle details updated.'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            TfCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: c.surfaceContainerHigh,
                    child: Icon(Icons.local_shipping_rounded, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_nameCtrl.text, style: context.tfText.titleMedium),
                        Text('Verified Partner · 4.9 ★',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  TfStatusPill(label: 'Active', color: c.success),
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
                  Text('Partner email', style: context.tfText.labelMedium),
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
                  Text('Assigned vehicle & plate',
                      style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(controller: _vehicleCtrl),
                  const SizedBox(height: 12),
                  Text("Driver's license", style: context.tfText.labelMedium),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _licenseCtrl,
                    style: TideFoldTypography.mono(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TfCard(
              onTap: () => TfNav.push(context, AppRoutes.driverBankSetup),
              child: Row(
                children: [
                  Icon(Icons.account_balance_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Payout account', style: context.tfText.titleSmall),
                        Text('Update GCash, Maya, or Bank',
                            style: context.tfText.bodySmall),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TfPrimaryButton(
              label: _saved ? 'Driver Profile Saved' : 'Save Driver Profile',
              icon: Icons.check_circle_rounded,
              onPressed: () {
                state.updateDriverProfile(
                  fullName: _nameCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                  licenseId: _licenseCtrl.text.trim(),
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

/// 33. Driver Bank Account Setup (`driver_bank_account_setup`)
class DriverBankSetupScreen extends StatefulWidget {
  const DriverBankSetupScreen({super.key});

  @override
  State<DriverBankSetupScreen> createState() => _DriverBankSetupScreenState();
}

class _DriverBankSetupScreenState extends State<DriverBankSetupScreen> {
  static const _banks = [
    'BPI (Bank of the Philippine Islands)',
    'BDO Unibank',
    'UnionBank of the Philippines',
    'Metrobank',
    'RCBC',
    'LandBank',
  ];
  String _bank = 'BPI (Bank of the Philippine Islands)';
  String _acctType = 'Savings';
  final _holderCtrl = TextEditingController(text: 'Marcus Reyes');
  final _acctCtrl = TextEditingController(text: '1029 4481 9203');
  bool _linked = false;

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
          currentRoute: AppRoutes.driverBankSetup,
          backFallbackRoute: AppRoutes.driverEarnings,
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
                          child: Icon(Icons.account_balance_rounded,
                              color: c.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Link bank account',
                                  style: context.tfText.titleLarge),
                              Text('InstaPay & PESONet driver payouts',
                                  style: context.tfText.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final pair in [
                          ('BPI', _banks[0]),
                          ('BDO', _banks[1]),
                          ('UnionBank', _banks[2]),
                        ])
                          ChoiceChip(
                            label: Text(pair.$1),
                            selected: _bank == pair.$2,
                            labelStyle: TextStyle(
                              color: _bank == pair.$2
                                  ? Colors.white
                                  : c.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            onSelected: (_) =>
                                setState(() => _bank = pair.$2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _bank,
                      isExpanded: true,
                      items: _banks
                          .map((b) =>
                              DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _bank = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('Account holder name',
                        style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(controller: _holderCtrl),
                    const SizedBox(height: 12),
                    Text('Account number', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _acctCtrl,
                      style: TideFoldTypography.mono(context),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: ['Savings', 'Checking'].map((t) {
                        final active = _acctType == t;
                        return Expanded(
                          child: Padding(
                            padding:
                                EdgeInsets.only(right: t == 'Savings' ? 8 : 0),
                            child: ChoiceChip(
                              label: Center(child: Text(t)),
                              selected: active,
                              labelStyle: TextStyle(
                                color: active ? Colors.white : c.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => setState(() => _acctType = t),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TfPrimaryButton(
                      label: 'Verify OTP & Save Bank',
                      icon: Icons.verified_user_rounded,
                      onPressed: () {
                        final digits =
                            _acctCtrl.text.replaceAll(RegExp(r'\D'), '');
                        final last4 = digits.length >= 4
                            ? digits.substring(digits.length - 4)
                            : '9203';
                        state.updateDriverPayout(
                          method: 'Bank',
                          bank: BankAccountInfo(
                            bankName: _bank,
                            accountHolder: _holderCtrl.text.trim(),
                            routingNumber: 'InstaPay',
                            accountLast4: last4,
                            accountType: _acctType,
                            verified: true,
                          ),
                        );
                        setState(() => _linked = true);
                      },
                    ),
                    if (_linked) ...[
                      const SizedBox(height: 12),
                      TfCard(
                        borderColor: c.success,
                        child: Row(
                          children: [
                            Icon(Icons.verified_rounded, color: c.success),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${_bank.split(' ').first} account linked',
                                      style: context.tfText.titleSmall),
                                  Text(
                                    '${_holderCtrl.text} · •••• ${state.driverBank.accountLast4} · $_acctType',
                                    style: TideFoldTypography.mono(context,
                                        size: 11.5),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  TfNav.go(context, AppRoutes.driverEarnings),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: const Text('Earnings'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Bank transfers settle within 15 mins via InstaPay',
                style: context.tfText.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
