import 'package:material_ui/material_ui.dart';
import '../services/backend_config.dart';
import '../state/app_state.dart';
import '../theme/tide_fold_theme.dart';
import 'tf_widgets.dart';

Future<void> showBackendSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _BackendSettingsSheet(),
  );
}

class _BackendSettingsSheet extends StatefulWidget {
  const _BackendSettingsSheet();

  @override
  State<_BackendSettingsSheet> createState() => _BackendSettingsSheetState();
}

class _BackendSettingsSheetState extends State<_BackendSettingsSheet> {
  late BackendMode _mode;
  late TextEditingController _restUrlCtrl;
  late TextEditingController _sbUrlCtrl;
  late TextEditingController _sbKeyCtrl;
  late TextEditingController _fbProjCtrl;
  late TextEditingController _fbKeyCtrl;
  bool _testing = false;
  String? _statusMsg;
  bool? _statusOk;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_inited) {
      final cfg = AppStateScope.of(context).backendConfig;
      _mode = cfg.mode;
      _restUrlCtrl = TextEditingController(text: cfg.restBaseUrl);
      _sbUrlCtrl = TextEditingController(text: cfg.supabaseUrl);
      _sbKeyCtrl = TextEditingController(text: cfg.supabaseAnonKey);
      _fbProjCtrl = TextEditingController(text: cfg.firebaseProjectId);
      _fbKeyCtrl = TextEditingController(text: cfg.firebaseApiKey);
      _inited = true;
    }
  }

  @override
  void dispose() {
    _restUrlCtrl.dispose();
    _sbUrlCtrl.dispose();
    _sbKeyCtrl.dispose();
    _fbProjCtrl.dispose();
    _fbKeyCtrl.dispose();
    super.dispose();
  }

  BackendConfig _buildConfig() => BackendConfig(
        mode: _mode,
        restBaseUrl: _restUrlCtrl.text.trim(),
        supabaseUrl: _sbUrlCtrl.text.trim(),
        supabaseAnonKey: _sbKeyCtrl.text.trim(),
        firebaseProjectId: _fbProjCtrl.text.trim(),
        firebaseApiKey: _fbKeyCtrl.text.trim(),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: c.outlineVariant.withValues(alpha: 0.45)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Backend & Cloud Sync',
                style: TideFoldTypography.display(context, size: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Offline-first local persistence is always enabled. Connect REST API, Supabase, or Firebase anytime.',
                style: context.tfText.bodySmall,
              ),
              const SizedBox(height: 14),
              for (final m in BackendMode.values) ...[
                TfCard(
                  highlighted: _mode == m,
                  padding: const EdgeInsets.all(12),
                  onTap: () => setState(() => _mode = m),
                  child: Row(
                    children: [
                      Icon(
                        _mode == m
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: _mode == m ? c.primary : c.outline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.label, style: context.tfText.titleSmall),
                            Text(m.description, style: context.tfText.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (_mode == BackendMode.restApi) ...[
                const SizedBox(height: 6),
                TextField(
                  controller: _restUrlCtrl,
                  style: TideFoldTypography.mono(context),
                  decoration: const InputDecoration(
                    labelText: 'REST API Base URL (backend/server.js)',
                    hintText: 'http://localhost:45190',
                  ),
                ),
              ] else if (_mode == BackendMode.supabase) ...[
                const SizedBox(height: 6),
                TextField(
                  controller: _sbUrlCtrl,
                  style: TideFoldTypography.mono(context),
                  decoration: const InputDecoration(
                    labelText: 'Supabase Project URL',
                    hintText: 'https://xxxx.supabase.co',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _sbKeyCtrl,
                  style: TideFoldTypography.mono(context),
                  decoration: const InputDecoration(
                    labelText: 'Supabase Anon Key',
                  ),
                ),
              ] else if (_mode == BackendMode.firebase) ...[
                const SizedBox(height: 6),
                TextField(
                  controller: _fbProjCtrl,
                  style: TideFoldTypography.mono(context),
                  decoration: const InputDecoration(
                    labelText: 'Firebase Project ID',
                    hintText: 'tide-fold-laundry',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fbKeyCtrl,
                  style: TideFoldTypography.mono(context),
                  decoration: const InputDecoration(
                    labelText: 'Firebase Web API Key',
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TfCard(
                tonal: true,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: state.productionRoleGuard,
                  title: Text(
                    'Production Role Guard',
                    style: context.tfText.titleSmall,
                  ),
                  subtitle: Text(
                    'Hides demo Role Hub & blocks floor staff from Owner routes',
                    style: context.tfText.bodySmall,
                  ),
                  onChanged: state.setProductionRoleGuard,
                ),
              ),
              const SizedBox(height: 12),
              if (_statusMsg != null) ...[
                TfCard(
                  tonal: true,
                  borderColor: (_statusOk ?? true) ? c.success : c.warning,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        (_statusOk ?? true)
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                        color: (_statusOk ?? true) ? c.success : c.warning,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusMsg!,
                          style: context.tfText.bodySmall?.copyWith(
                            color: c.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TfOutlinedButton(
                      label: _testing ? 'Testing...' : 'Test Connection',
                      icon: Icons.wifi_tethering_rounded,
                      compact: true,
                      onPressed: _testing
                          ? null
                          : () async {
                              state.updateBackendConfig(_buildConfig());
                              setState(() => _testing = true);
                              final res = await state.testBackendConnection();
                              if (!mounted) return;
                              setState(() {
                                _testing = false;
                                _statusOk = res.ok;
                                _statusMsg = res.message;
                              });
                            },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TfPrimaryButton(
                      label: 'Save Backend',
                      icon: Icons.check_circle_rounded,
                      onPressed: () {
                        state.updateBackendConfig(_buildConfig());
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    await state.resetLocalData();
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Local demo data reset.')),
                    );
                  },
                  icon: Icon(Icons.restore_rounded, color: c.error, size: 18),
                  label: Text(
                    'Reset Local Persisted Data',
                    style: TextStyle(color: c.error),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
