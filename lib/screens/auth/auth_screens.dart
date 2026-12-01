import 'package:material_ui/material_ui.dart';
import '../../navigation/app_routes.dart';
import '../../state/app_state.dart';
import '../../theme/tide_fold_theme.dart';
import '../../widgets/tf_shell.dart';
import '../../widgets/tf_widgets.dart';

/// 1. App Launch & Intro Walkthrough (`app_launch_intro_walkthrough`)
class AppLaunchIntroScreen extends StatefulWidget {
  const AppLaunchIntroScreen({super.key});

  @override
  State<AppLaunchIntroScreen> createState() => _AppLaunchIntroScreenState();
}

class _AppLaunchIntroScreenState extends State<AppLaunchIntroScreen> {
  int _slide = 0;
  bool _showSplash = false;

  static const _slides = [
    (
      icon: Icons.local_shipping_rounded,
      tag: 'Doorstep pickup',
      headline: 'Pickup at your door',
      body:
          'Book a rider in seconds. We weigh, tag, and sort your laundry by fabric and color before every wash.',
      cta: 'Next: Wash & Care',
    ),
    (
      icon: Icons.local_laundry_service_rounded,
      tag: 'Live wash tracking',
      headline: 'Wash, dry & care notes',
      body:
          'Follow every wash, dry, and fold stage in real time, with custom stain and delicate garment notes.',
      cta: 'Next: Easy Checkout',
    ),
    (
      icon: Icons.verified_rounded,
      tag: 'Cashless delivery',
      headline: 'Freshly folded back home',
      body:
          'Pay with GCash, Maya, or your linked bank account, and get crisp folded clothes back on your schedule.',
      cta: 'Get Started · Sign In',
    ),
  ];

  void _replaySplash() {
    setState(() => _showSplash = true);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final slide = _slides[_slide];

    return TfResponsiveFrame(
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_laundry_service_rounded,
                            color: c.onPrimary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tide & Fold',
                            style: TideFoldTypography.display(context, size: 19),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: _replaySplash,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Replay'),
                        ),
                        TextButton(
                          onPressed: () => TfNav.go(context, AppRoutes.signIn),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Skip'),
                        ),
                        const SizedBox(width: 4),
                        TfCircleIconButton(
                          size: 34,
                          icon: Icons.apps_rounded,
                          tooltip: 'All 42 screens',
                          onTap: () => TfNav.openHub(
                            context,
                            AppRoutes.appLaunchIntro,
                          ),
                        ),
                        const SizedBox(width: 6),
                        TfCircleIconButton(
                          size: 34,
                          icon: context.isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          onTap: state.toggleTheme,
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Walkthrough card
                    TfCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 24,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(23),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TfPhotoBanner(
                              height: 210,
                              icon: slide.icon,
                              badgeText: slide.tag,
                              label: slide.headline,
                              caption: 'Tide & Fold · Downtown Hub',
                              accentColor: _slide == 2
                                  ? c.success
                                  : _slide == 1
                                      ? c.oceanBlue
                                      : c.primary,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slide.headline,
                                    style: TideFoldTypography.display(
                                      context,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    slide.body,
                                    style: context.tfText.bodyMedium?.copyWith(
                                      color: c.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: [
                                      ...List.generate(3, (i) {
                                        final active = i == _slide;
                                        return GestureDetector(
                                          onTap: () =>
                                              setState(() => _slide = i),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            margin:
                                                const EdgeInsets.only(right: 6),
                                            width: active ? 24 : 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? c.primary
                                                  : c.outlineVariant,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                          ),
                                        );
                                      }),
                                      const Spacer(),
                                      Text(
                                        '${_slide + 1} / 3',
                                        style: TideFoldTypography.mono(
                                          context,
                                          size: 12.5,
                                          color: c.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TfPrimaryButton(
                      label: slide.cta,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        if (_slide < 2) {
                          setState(() => _slide++);
                        } else {
                          TfNav.go(context, AppRoutes.signIn);
                        }
                      },
                    ),
                    const Spacer(),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'New to Tide & Fold? ',
                          style: context.tfText.bodySmall,
                        ),
                        TextButton(
                          onPressed: () =>
                              TfNav.push(context, AppRoutes.createAccount),
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_showSplash)
              Positioned.fill(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  color: c.oceanBlue,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_laundry_service_rounded,
                            size: 42,
                            color: Color(0xFF0077B6),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tide & Fold',
                          style: TideFoldTypography.display(
                            context,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Fresh laundry, folded & delivered',
                          style: TextStyle(color: Color(0xFFEAF1FF)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 2. Sign In (`sign_in`)
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  String _role = 'Customer';
  bool _obscure = true;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passCtrl;

  static const _roleMeta = {
    'Customer': (
      email: 'maya.lin@tidefold.app',
      subtitle: 'Sign in to book pickups or track your laundry.',
      cta: 'Sign In',
      route: AppRoutes.homeQuickOrder,
    ),
    'Driver': (
      email: 'marcus.driver@tidefold.app',
      subtitle: 'Sign in to view your pickup & delivery route.',
      cta: 'Sign In as Driver',
      route: AppRoutes.driverDispatchRoute,
    ),
    'Staff': (
      email: 'staff@tidefold.app',
      subtitle: 'Sign in to manage hub intake & machine queues.',
      cta: 'Sign In as Staff',
      route: AppRoutes.shopStaffIntakeQueue,
    ),
    'Owner': (
      email: 'owner@tidefold.app',
      subtitle: 'Pre-registered owner sign-in for hub sales & fleet.',
      cta: 'Sign In as Owner',
      route: AppRoutes.shopOwnerRevenueOps,
    ),
  };

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: _roleMeta['Customer']!.email);
    _passCtrl = TextEditingController(text: '••••••••••••');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _selectRole(String role) {
    setState(() {
      _role = role;
      _emailCtrl.text = _roleMeta[role]!.email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final meta = _roleMeta[_role]!;

    return TfResponsiveFrame(
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    InkWell(
                      onTap: () => TfNav.go(context, AppRoutes.appLaunchIntro),
                      borderRadius: BorderRadius.circular(999),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.water_drop_rounded,
                              color: c.onPrimary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Tide & Fold',
                            style: TideFoldTypography.display(context, size: 20),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TfCircleIconButton(
                      size: 36,
                      icon: Icons.apps_rounded,
                      tooltip: 'Roles & all 42 screens',
                      onTap: () => TfNav.openHub(context, AppRoutes.signIn),
                    ),
                    const SizedBox(width: 6),
                    TfCircleIconButton(
                      size: 36,
                      icon: context.isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      onTap: state.toggleTheme,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                TfCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back',
                        style: TideFoldTypography.display(context, size: 26),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meta.subtitle,
                        style: context.tfText.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      // 4-col Role selector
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
                          children: _roleMeta.keys.map((r) {
                            final active = r == _role;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _selectRole(r),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? c.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    r,
                                    style: context.tfText.labelSmall?.copyWith(
                                      color: active
                                          ? c.onPrimary
                                          : c.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Email', style: context.tfText.labelMedium),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Password', style: context.tfText.labelMedium),
                          InkWell(
                            onTap: () => TfNav.push(
                              context,
                              AppRoutes.forgotPassword,
                            ),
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
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      TfPrimaryButton(
                        label: meta.cta,
                        onPressed: () {
                          if (_role == 'Staff') {
                            state.setPortalSessionRole('staff');
                          } else if (_role == 'Owner') {
                            state.setPortalSessionRole('owner');
                          }
                          TfNav.go(context, meta.route);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'or continue with',
                              style: context.tfText.labelSmall,
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TfOutlinedButton(
                              label: 'Google',
                              icon: Icons.account_circle_outlined,
                              compact: true,
                              onPressed: () =>
                                  TfNav.go(context, AppRoutes.homeQuickOrder),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TfOutlinedButton(
                              label: 'Mobile OTP',
                              icon: Icons.smartphone_rounded,
                              compact: true,
                              onPressed: () {
                                state.configureOtp(
                                  context: 'signin',
                                  channel: 'phone',
                                  target: state.customerProfile.phone,
                                );
                                TfNav.push(context, AppRoutes.otpVerification);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'New to Tide & Fold? ',
                      style: context.tfText.bodySmall,
                    ),
                    TextButton(
                      onPressed: () =>
                          TfNav.push(context, AppRoutes.createAccount),
                      child: const Text('Create account'),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Courier? ', style: context.tfText.bodySmall),
                    TextButton(
                      onPressed: () =>
                          TfNav.push(context, AppRoutes.driverRegistration),
                      child: const Text('Apply as a driver'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 3. Create Account (`create_account`)
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameCtrl = TextEditingController(text: 'Maya Lin');
  final _phoneCtrl = TextEditingController(text: '+63 917 555 4829');
  final _emailCtrl = TextEditingController(text: 'maya.lin@tidefold.app');
  final _passCtrl = TextEditingController(text: '••••••••••••');
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Tide & Fold',
          currentRoute: AppRoutes.createAccount,
          backFallbackRoute: AppRoutes.signIn,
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
                    Text(
                      'Create account',
                      style: TideFoldTypography.display(context, size: 26),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Get doorstep laundry pickup and cashless e-wallet checkout.',
                      style: context.tfText.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    Text('Full name', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(controller: _nameCtrl),
                    const SizedBox(height: 14),
                    Text(
                      'Mobile number (for GCash / Maya)',
                      style: context.tfText.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _phoneCtrl,
                      style: TideFoldTypography.mono(context),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    Text('Email', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    Text('Password', style: context.tfText.labelMedium),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TfPrimaryButton(
                      label: 'Create Account',
                      onPressed: () {
                        state.updateCustomerProfile(
                          fullName: _nameCtrl.text.trim(),
                          email: _emailCtrl.text.trim(),
                          phone: _phoneCtrl.text.trim(),
                        );
                        state.configureOtp(
                          context: 'signup',
                          channel: 'phone',
                          target: _phoneCtrl.text.trim(),
                        );
                        TfNav.push(context, AppRoutes.otpVerification);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: context.tfText.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => TfNav.go(context, AppRoutes.signIn),
                    child: const Text('Sign in'),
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

/// 4. OTP Verification (`otp_verification`)
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _digits = ['4', '8', '2', '9', '1', '5'];
  late final List<TextEditingController> _ctrls;
  final _newPassCtrl = TextEditingController(text: 'TideFold#2026');
  final _confirmPassCtrl = TextEditingController(text: 'TideFold#2026');
  bool _verified = false;
  bool _passwordSaved = false;
  bool _resent = false;
  String? _passError;

  @override
  void initState() {
    super.initState();
    _ctrls = _digits.map((d) => TextEditingController(text: d)).toList();
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  String _nextRoute(AppState state) {
    switch (state.otpContext) {
      case 'checkout-bank':
        return AppRoutes.checkoutPayment;
      case 'bank':
      case 'payout':
        return AppRoutes.driverEarnings;
      case 'reset':
        return AppRoutes.signIn;
      default:
        return AppRoutes.homeQuickOrder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final isEmail = state.otpChannel == 'email';
    final isReset = state.otpContext == 'reset';

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Verify OTP',
          currentRoute: AppRoutes.otpVerification,
          backFallbackRoute: AppRoutes.signIn,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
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
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isEmail
                                ? Icons.mark_email_read_rounded
                                : Icons.sms_rounded,
                            color: c.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        TfStatusPill(
                          label: isEmail
                              ? 'Email verification'
                              : 'SMS verification',
                          color: c.primary,
                          showDot: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!_verified) ...[
                      Text(
                        'Enter 6-digit code',
                        style: TideFoldTypography.display(context, size: 25),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'We sent a verification code via ${isEmail ? 'email' : 'SMS'} to ${state.otpTarget}.',
                        style: context.tfText.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: List.generate(6, (i) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i == 5 ? 0 : 6),
                              child: TextField(
                                controller: _ctrls[i],
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                keyboardType: TextInputType.number,
                                style: TideFoldTypography.mono(
                                  context,
                                  size: 18,
                                  weight: FontWeight.w700,
                                ),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            _resent
                                ? 'New code sent · 00:30'
                                : 'Resend in 00:30',
                            style: TideFoldTypography.mono(
                              context,
                              size: 12,
                              color: c.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _resent = true),
                            child: Text(
                              isEmail
                                  ? 'Resend email code'
                                  : 'Resend SMS code',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TfPrimaryButton(
                        label: 'Verify & Continue',
                        icon: Icons.verified_user_rounded,
                        onPressed: () => setState(() => _verified = true),
                      ),
                    ] else if (isReset) ...[
                      Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: c.success),
                          const SizedBox(width: 8),
                          Text(
                            'Code verified',
                            style: context.tfText.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create a new password for your Tide & Fold account.',
                        style: context.tfText.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Text('New password', style: context.tfText.labelMedium),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _newPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'At least 8 characters',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Confirm new password',
                        style: context.tfText.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _confirmPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Re-enter new password',
                        ),
                      ),
                      if (_passError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _passError!,
                          style: context.tfText.labelSmall?.copyWith(
                            color: c.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (!_passwordSaved)
                        TfPrimaryButton(
                          label: 'Save Password & Sign In',
                          icon: Icons.lock_reset_rounded,
                          onPressed: () {
                            if (_newPassCtrl.text.length < 8 ||
                                _newPassCtrl.text != _confirmPassCtrl.text) {
                              setState(() {
                                _passError =
                                    'Passwords must match and be at least 8 characters.';
                              });
                            } else {
                              setState(() {
                                _passError = null;
                                _passwordSaved = true;
                              });
                            }
                          },
                        )
                      else
                        TfCard(
                          tonal: true,
                          borderColor: c.success,
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  color: c.success),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text('Password updated'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    TfNav.go(context, AppRoutes.signIn),
                                child: const Text('Sign in now'),
                              ),
                            ],
                          ),
                        ),
                    ] else ...[
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: c.success,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isEmail
                                  ? 'Email address verified'
                                  : 'Phone number verified',
                              style: context.tfText.titleLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your 6-digit OTP matched. You are ready to continue.',
                        style: context.tfText.bodySmall,
                      ),
                      const SizedBox(height: 18),
                      TfPrimaryButton(
                        label: 'Open Tide & Fold',
                        onPressed: () =>
                            TfNav.go(context, _nextRoute(state)),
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
                  Text('Need another option? ', style: context.tfText.bodySmall),
                  TextButton(
                    onPressed: () => TfNav.go(context, AppRoutes.signIn),
                    child: const Text('Change sign-in method'),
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

/// 5. Forgot Password & Email Reset (`forgot_password_email_reset`)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String _channel = 'email'; // email | phone
  bool _codeSent = false;
  final _emailCtrl = TextEditingController(text: 'maya.lin@tidefold.app');
  final _phoneCtrl = TextEditingController(text: '+63 917 555 0194');
  final _codeCtrl = TextEditingController(text: '849210');
  final _passCtrl = TextEditingController(text: '••••••••••••');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final isEmail = _channel == 'email';

    return TfResponsiveFrame(
      child: Scaffold(
        appBar: const TfSubAppBar(
          title: 'Reset Access',
          currentRoute: AppRoutes.forgotPassword,
          backFallbackRoute: AppRoutes.signIn,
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
                    Text(
                      'Reset password',
                      style: TideFoldTypography.display(context, size: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Use your account email or mobile number to receive a 6-digit verification code.',
                      style: context.tfText.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    // Segmented Email / Phone switch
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
                            ('email', 'Email'),
                            ('phone', 'Phone Number'),
                          ])
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _channel = item.$1;
                                  _codeSent = false;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 9),
                                  decoration: BoxDecoration(
                                    color: _channel == item.$1
                                        ? c.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    item.$2,
                                    style: context.tfText.labelMedium?.copyWith(
                                      color: _channel == item.$1
                                          ? c.onPrimary
                                          : c.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isEmail ? 'Account email' : 'Mobile number',
                      style: context.tfText.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: isEmail ? _emailCtrl : _phoneCtrl,
                      style: isEmail ? null : TideFoldTypography.mono(context),
                      keyboardType: isEmail
                          ? TextInputType.emailAddress
                          : TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    if (!_codeSent)
                      TfPrimaryButton(
                        label: 'Send Verification Code',
                        onPressed: () => setState(() => _codeSent = true),
                      )
                    else ...[
                      TfCard(
                        tonal: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isEmail
                                  ? Icons.mark_email_read_rounded
                                  : Icons.sms_rounded,
                              color: c.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isEmail
                                    ? '6-digit code sent to your email'
                                    : '6-digit SMS code sent',
                                style: context.tfText.labelSmall,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                state.configureOtp(
                                  context: 'reset',
                                  channel: _channel,
                                  target: isEmail
                                      ? _emailCtrl.text.trim()
                                      : _phoneCtrl.text.trim(),
                                );
                                TfNav.push(context, AppRoutes.otpVerification);
                              },
                              child: const Text('Verify OTP'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Verification code',
                        style: context.tfText.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _codeCtrl,
                        style: TideFoldTypography.mono(context),
                      ),
                      const SizedBox(height: 12),
                      Text('New password', style: context.tfText.labelMedium),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      TfPrimaryButton(
                        label: 'Save & Return to Sign In',
                        onPressed: () => TfNav.go(context, AppRoutes.signIn),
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
                  Text(
                    'Remembered your password? ',
                    style: context.tfText.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => TfNav.go(context, AppRoutes.signIn),
                    child: const Text('Sign in'),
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
