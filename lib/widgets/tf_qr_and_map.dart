import 'dart:typed_data';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' hide Path;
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

/// Interactive Makati / BGC / Downtown Hub map powered by real OpenStreetMap
/// (`flutter_map` + `latlong2`) with live Haversine distance calculation and
/// automatic offline/test vector fallback so tests never require network I/O.
class TfInteractiveMap extends StatefulWidget {
  const TfInteractiveMap({
    super.key,
    this.height = 180,
    this.showRoute = false,
    this.allowPinDrop = false,
    this.pinLabel = '412 Elm St, Apt 4B',
    this.onPinMoved,
  });

  /// Set to `false` in unit/widget tests to skip network OSM tile fetches.
  static bool enableLiveOsmTiles = true;

  final double height;
  final bool showRoute;
  final bool allowPinDrop;
  final String pinLabel;
  final ValueChanged<LatLng>? onPinMoved;

  @override
  State<TfInteractiveMap> createState() => _TfInteractiveMapState();
}

class _TfInteractiveMapState extends State<TfInteractiveMap> {
  static const _hubLatLng = LatLng(14.5547, 121.0244); // Makati Downtown Hub
  static const _bgcStop = LatLng(14.5515, 121.0498); // One Serendra BGC
  final MapController _mapCtrl = MapController();
  final Distance _distance = const Distance();

  LatLng _pinLatLng = const LatLng(14.5579, 121.0298);
  double _zoom = 14.2;
  bool _useOsm = TfInteractiveMap.enableLiveOsmTiles;

  double get _kmFromHub =>
      _distance.as(LengthUnit.Kilometer, _hubLatLng, _pinLatLng);

  String get _coordsLabel =>
      '${_pinLatLng.latitude.toStringAsFixed(4)}° N, ${_pinLatLng.longitude.toStringAsFixed(4)}° E · ${_kmFromHub.toStringAsFixed(1)} km';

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
        child: Stack(
          children: [
            // Base offline-safe vector canvas underneath
            Positioned.fill(
              child: CustomPaint(
                painter: _FallbackVectorMapPainter(
                  isDark: context.isDark,
                  primary: c.oceanBlue,
                  success: c.success,
                  showRoute: widget.showRoute,
                ),
              ),
            ),
            if (_useOsm)
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: _pinLatLng,
                    initialZoom: _zoom,
                    onTap: widget.allowPinDrop
                        ? (_, point) {
                            setState(() => _pinLatLng = point);
                            widget.onPinMoved?.call(point);
                          }
                        : null,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.tidefold.tide_fold',
                    ),
                    if (widget.showRoute)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [_hubLatLng, _pinLatLng, _bgcStop],
                            strokeWidth: 4,
                            color: c.oceanBlue,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        if (widget.showRoute)
                          Marker(
                            point: _hubLatLng,
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: BoxDecoration(
                                color: c.success,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2.5),
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        Marker(
                          point: _pinLatLng,
                          width: 140,
                          height: 54,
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
                                  overflow: TextOverflow.ellipsis,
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
                      ],
                    ),
                  ],
                ),
              )
            else
              Center(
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

            // Top-left live GPS & distance pill
            Positioned(
              top: 10,
              left: 10,
              right: 52,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: c.surfaceContainerLowest.withValues(alpha: 0.94),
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
                      Flexible(
                        child: Text(
                          widget.showRoute
                              ? 'Live OSM · Makati → BGC (${_kmFromHub.toStringAsFixed(1)} km)'
                              : _coordsLabel,
                          overflow: TextOverflow.ellipsis,
                          style: TideFoldTypography.mono(
                            context,
                            size: 10.5,
                            color: c.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Top-right Zoom + Map Layer toggle
            Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  _MapMiniBtn(
                    icon: Icons.add_rounded,
                    onTap: () {
                      setState(() => _zoom = (_zoom + 0.8).clamp(11.0, 17.5));
                      if (_useOsm) _mapCtrl.move(_pinLatLng, _zoom);
                    },
                  ),
                  const SizedBox(height: 4),
                  _MapMiniBtn(
                    icon: Icons.remove_rounded,
                    onTap: () {
                      setState(() => _zoom = (_zoom - 0.8).clamp(11.0, 17.5));
                      if (_useOsm) _mapCtrl.move(_pinLatLng, _zoom);
                    },
                  ),
                  const SizedBox(height: 4),
                  _MapMiniBtn(
                    icon: _useOsm ? Icons.layers_rounded : Icons.map_rounded,
                    onTap: () => setState(() => _useOsm = !_useOsm),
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
                    color: c.surfaceContainerLowest.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Tap map to move pin · Free delivery within 3 km',
                    style: context.tfText.labelSmall,
                  ),
                ),
              ),
          ],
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
      color: c.surfaceContainerLowest.withValues(alpha: 0.94),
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

class _FallbackVectorMapPainter extends CustomPainter {
  _FallbackVectorMapPainter({
    required this.isDark,
    required this.primary,
    required this.success,
    required this.showRoute,
  });

  final bool isDark;
  final Color primary;
  final Color success;
  final bool showRoute;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = isDark ? const Color(0xFF071B30) : const Color(0xFFE6F2FF);
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final road = Paint()
      ..color = isDark
          ? const Color(0xFF17314D)
          : const Color(0xFFFFFFFF).withValues(alpha: 0.85)
      ..strokeWidth = 3;

    for (double f = 0.2; f < 1; f += 0.22) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        road,
      );
      canvas.drawLine(
        Offset(size.width * f, 0),
        Offset(size.width * f, size.height),
        road,
      );
    }

    if (showRoute) {
      final path = Path()
        ..moveTo(size.width * 0.2, size.height * 0.68)
        ..quadraticBezierTo(
          size.width * 0.48,
          size.height * 0.48,
          size.width * 0.82,
          size.height * 0.36,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = primary
          ..strokeWidth = 3.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(size.width * 0.2, size.height * 0.68),
        6,
        Paint()..color = success,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackVectorMapPainter old) =>
      old.isDark != isDark || old.showRoute != showRoute;
}
