import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';
import '../theme/tide_fold_theme.dart';

/// Cross-platform real camera / gallery photo picker using `image_picker`.
class TfMediaCapture {
  static final ImagePicker _picker = ImagePicker();

  static Future<Uint8List?> pickPhoto({bool fromCamera = false}) async {
    try {
      final file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }
}

/// Real scannable ISO/IEC 18004 QR Code rendered natively via `package:qr`
/// (works across Android, iOS, and Web without external image fetches).
class TfQrCodeWidget extends StatelessWidget {
  const TfQrCodeWidget({
    super.key,
    required this.data,
    this.size = 160,
    this.foregroundColor = const Color(0xFF003352),
    this.backgroundColor = Colors.white,
    this.caption,
  });

  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode(
      payload: QrPayload.fromString(data),
      errorCorrectLevel: QrErrorCorrectLevel.medium,
    );
    final qrImage = QrImage(qrCode);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.tfColors.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _QrCodePainter(
                qrImage: qrImage,
                foreground: foregroundColor,
                background: backgroundColor,
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(
              caption!,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF005D90),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QrCodePainter extends CustomPainter {
  _QrCodePainter({
    required this.qrImage,
    required this.foreground,
    required this.background,
  });

  final QrImage qrImage;
  final Color foreground;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = background;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final count = qrImage.moduleCount;
    final cell = size.width / count;
    final fgPaint = Paint()..color = foreground;

    for (var x = 0; x < count; x++) {
      for (var y = 0; y < count; y++) {
        if (qrImage.isDark(y, x)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x * cell, y * cell, cell + 0.35, cell + 0.35),
              Radius.circular(cell * 0.16),
            ),
            fgPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrCodePainter oldDelegate) => false;
}

/// Interactive Makati / BGC / Downtown Hub street map supporting:
/// - Tappable delivery pin placement (Saved Addresses screen)
/// - Live route polyline + moving driver stop markers (Driver Route & Tracker)
class TfInteractiveMap extends StatefulWidget {
  const TfInteractiveMap({
    super.key,
    this.height = 175,
    this.showRoute = false,
    this.allowPinDrop = false,
    this.pinLabel = '412 Elm St, Apt 4B',
    this.onPinMoved,
  });

  final double height;
  final bool showRoute;
  final bool allowPinDrop;
  final String pinLabel;
  final ValueChanged<Offset>? onPinMoved;

  @override
  State<TfInteractiveMap> createState() => _TfInteractiveMapState();
}

class _TfInteractiveMapState extends State<TfInteractiveMap> {
  Offset _pinFrac = const Offset(0.66, 0.42);
  double _zoom = 1.0;

  String get _coordsLabel {
    final lat = (14.5547 + (0.5 - _pinFrac.dy) * 0.018).toStringAsFixed(4);
    final lng = (121.0244 + (_pinFrac.dx - 0.5) * 0.022).toStringAsFixed(4);
    return '$lat° N, $lng° E';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onTapUp: widget.allowPinDrop
                  ? (details) {
                      final dx = (details.localPosition.dx /
                              constraints.maxWidth)
                          .clamp(0.12, 0.88);
                      final dy = (details.localPosition.dy /
                              constraints.maxHeight)
                          .clamp(0.16, 0.84);
                      setState(() => _pinFrac = Offset(dx, dy));
                      widget.onPinMoved?.call(_pinFrac);
                    }
                  : null,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CityMapPainter(
                        isDark: context.isDark,
                        primary: c.oceanBlue,
                        coral: c.brightCoral,
                        success: c.success,
                        showRoute: widget.showRoute,
                        pinFrac: _pinFrac,
                        zoom: _zoom,
                      ),
                    ),
                  ),
                  // Top-left coords / legend badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLowest.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: c.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.showRoute
                                ? Icons.route_rounded
                                : Icons.my_location_rounded,
                            size: 13,
                            color: c.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.showRoute
                                ? 'Live Route · Makati → BGC'
                                : _coordsLabel,
                            style: TideFoldTypography.mono(
                              context,
                              size: 11,
                              color: c.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Zoom controls
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      children: [
                        _MapMiniBtn(
                          icon: Icons.add_rounded,
                          onTap: () => setState(
                            () => _zoom = (_zoom + 0.15).clamp(0.85, 1.45),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _MapMiniBtn(
                          icon: Icons.remove_rounded,
                          onTap: () => setState(
                            () => _zoom = (_zoom - 0.15).clamp(0.85, 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Pin Marker
                  Positioned(
                    left: (_pinFrac.dx * constraints.maxWidth) - 18,
                    top: (_pinFrac.dy * constraints.maxHeight) - 34,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            widget.pinLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.location_on_rounded,
                          size: 28,
                          color: c.brightCoral,
                        ),
                      ],
                    ),
                  ),
                  if (widget.allowPinDrop)
                    Positioned(
                      bottom: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              c.surfaceContainerLowest.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Tap map to adjust delivery pin',
                          style: context.tfText.labelSmall,
                        ),
                      ),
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

class _MapMiniBtn extends StatelessWidget {
  const _MapMiniBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Material(
      color: c.surfaceContainerLowest.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: c.onSurface),
        ),
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  _CityMapPainter({
    required this.isDark,
    required this.primary,
    required this.coral,
    required this.success,
    required this.showRoute,
    required this.pinFrac,
    required this.zoom,
  });

  final bool isDark;
  final Color primary;
  final Color coral;
  final Color success;
  final bool showRoute;
  final Offset pinFrac;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = isDark ? const Color(0xFF071B30) : const Color(0xFFE6F2FF);
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    // Park & water blocks
    final parkPaint = Paint()
      ..color = isDark ? const Color(0xFF0D2B38) : const Color(0xFFD2EFEA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.14, 70 * zoom, 42 * zoom),
        const Radius.circular(10),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.72, size.height * 0.65, 84 * zoom, 44 * zoom),
        const Radius.circular(10),
      ),
      parkPaint,
    );

    // Road grid
    final minorRoad = Paint()
      ..color = isDark
          ? const Color(0xFF17314D)
          : const Color(0xFFFFFFFF).withValues(alpha: 0.85)
      ..strokeWidth = 3 * zoom;
    final majorRoad = Paint()
      ..color = isDark
          ? const Color(0xFF224568)
          : const Color(0xFFFFFFFF)
      ..strokeWidth = 6 * zoom;

    for (double f = 0.18; f < 1; f += 0.22) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        minorRoad,
      );
      canvas.drawLine(
        Offset(size.width * f, 0),
        Offset(size.width * f, size.height),
        minorRoad,
      );
    }
    canvas.drawLine(
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.36),
      majorRoad,
    );

    // Downtown Hub marker
    final hub = Offset(size.width * 0.22, size.height * 0.64);
    final dest = Offset(size.width * pinFrac.dx, size.height * pinFrac.dy);

    if (showRoute) {
      final mid = Offset(size.width * 0.44, size.height * 0.52);
      final stop3 = Offset(size.width * 0.84, size.height * 0.62);
      final path = Path()
        ..moveTo(hub.dx, hub.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, dest.dx, dest.dy)
        ..lineTo(stop3.dx, stop3.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = primary
          ..strokeWidth = 3.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      // Hub dot & upcoming stop dot
      canvas.drawCircle(hub, 7, Paint()..color = success);
      canvas.drawCircle(hub, 3, Paint()..color = Colors.white);
      canvas.drawCircle(stop3, 6, Paint()..color = primary);
      canvas.drawCircle(stop3, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _CityMapPainter old) =>
      old.isDark != isDark ||
      old.pinFrac != pinFrac ||
      old.zoom != zoom ||
      old.showRoute != showRoute;
}
