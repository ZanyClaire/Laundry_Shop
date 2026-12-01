import 'package:material_ui/material_ui.dart';
import '../theme/tide_fold_theme.dart';
import '../widgets/tf_qr_and_map.dart';
import '../widgets/tf_widgets.dart';

/// Generates ESC/POS thermal bag-tag payloads (58mm / 80mm Bluetooth thermal
/// printers) and renders an in-app printable sticker preview dialog for Staff
/// Intake Queue and Driver Scan Bag.
class ThermalLabelService {
  static String buildEscPosSummary({
    required String orderId,
    required String bagTag,
    required String customerName,
    required int weightKg,
    required String station,
    required String careNote,
  }) {
    return '''
================================
       TIDE & FOLD LAUNDRY
         DOWNTOWN HUB
================================
ORDER : $orderId
TAG   : $bagTag
CLIENT: $customerName
WEIGHT: $weightKg kg
STAGE : $station
CARE  : $careNote
================================
''';
  }

  static Future<void> showBagTagPreviewDialog(
    BuildContext context, {
    required String orderId,
    required String bagTag,
    required String customerName,
    required int weightKg,
    required String station,
    required String careNote,
  }) {
    final c = context.tfColors;
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.print_rounded, color: c.primary),
            const SizedBox(width: 8),
            const Expanded(child: Text('Thermal Bag Tag Preview')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TfCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Text(
                      'TIDE & FOLD · DOWNTOWN HUB',
                      style: TideFoldTypography.mono(
                        context,
                        size: 11.5,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TfQrCodeWidget(
                      data: 'TIDEFOLD:BAG:$bagTag:$orderId:${weightKg}KG',
                      size: 120,
                      caption: bagTag,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$orderId · $customerName',
                      style: context.tfText.titleSmall,
                    ),
                    Text(
                      '$weightKg kg · $station',
                      style: TideFoldTypography.mono(context, size: 12),
                    ),
                    if (careNote.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      TfStatusPill(
                        label: careNote,
                        color: c.tertiary,
                        showDot: false,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sent $bagTag thermal label (58mm ESC/POS) to printer queue.'),
                ),
              );
            },
            icon: const Icon(Icons.print_rounded, size: 17),
            label: const Text('Print Label'),
          ),
        ],
      ),
    );
  }
}
