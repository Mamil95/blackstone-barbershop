import 'package:flutter/material.dart';
import '../config/theme.dart';

class DemoMapFallback extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onOpenGoogleMaps;

  const DemoMapFallback({
    super.key,
    required this.title,
    required this.subtitle,
    this.onOpenGoogleMaps,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF151619),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _DemoMapPainter()),
          Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: BlackstoneTheme.primaryGold,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.35),
                    blurRadius: 18,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.content_cut,
                color: Colors.black,
                size: 22,
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surface.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: BlackstoneTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: BlackstoneTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  if (onOpenGoogleMaps != null) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onOpenGoogleMaps,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.primaryGold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.map,
                                size: 12, color: Colors.black),
                            SizedBox(width: 6),
                            Text(
                              'Buka Google Maps',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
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
          ),
          const Positioned(
            top: 16,
            right: 16,
            child: _DemoMapBadge(),
          ),
        ],
      ),
    );
  }
}

class _DemoMapBadge extends StatelessWidget {
  const _DemoMapBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BlackstoneTheme.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, color: BlackstoneTheme.primaryGold, size: 14),
            SizedBox(width: 6),
            Text(
              'PETA DEMO',
              style: TextStyle(
                color: BlackstoneTheme.primaryGold,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoMapPainter extends CustomPainter {
  const _DemoMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final neighborhood = Paint()
      ..color = const Color(0xFF1B1D20)
      ..style = PaintingStyle.fill;
    final minorRoad = Paint()
      ..color = const Color(0xFF292B2F)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final mainRoad = Paint()
      ..color = const Color(0xFF35373B)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawRect(Offset.zero & size, neighborhood);

    final roads = [
      Path()
        ..moveTo(size.width * 0.08, size.height * 0.18)
        ..lineTo(size.width * 0.92, size.height * 0.82),
      Path()
        ..moveTo(size.width * 0.18, size.height * 0.92)
        ..lineTo(size.width * 0.8, size.height * 0.08),
      Path()
        ..moveTo(size.width * 0.5, -20)
        ..lineTo(size.width * 0.5, size.height + 20),
      Path()
        ..moveTo(-20, size.height * 0.52)
        ..lineTo(size.width + 20, size.height * 0.52),
    ];

    for (var index = 0; index < roads.length; index++) {
      canvas.drawPath(roads[index], index == 0 ? mainRoad : minorRoad);
    }
  }

  @override
  bool shouldRepaint(covariant _DemoMapPainter oldDelegate) => false;
}
