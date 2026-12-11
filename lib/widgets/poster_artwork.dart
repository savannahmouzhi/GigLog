import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Bespoke editorial concert poster canvas rendered natively with CustomPainter.
/// Avoids fragile network image dependencies while giving every concert
/// a distinct, gallery-grade graphic print aesthetic.
class PosterArtwork extends StatelessWidget {
  const PosterArtwork({
    super.key,
    required this.concert,
    this.showTypographyOverlay = true,
    this.compact = false,
  });

  final Concert concert;
  final bool showTypographyOverlay;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = concert.posterStyle;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            style.primaryColor,
            style.secondaryColor,
            AppColors.background,
          ],
          stops: const [0.0, 0.58, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _PosterMotifPainter(style: style),
          ),
          // Subtle bottom vignette for crisp white editorial text contrast.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x14000000),
                  Color(0x33000000),
                  Color(0xDE07070A),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          if (showTypographyOverlay)
            Padding(
              padding: EdgeInsets.all(compact ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          style.editionCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelCaps.copyWith(
                            fontSize: compact ? 8.5 : 9.5,
                            color: Colors.white.withValues(alpha: 0.72),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Container(
                        width: compact ? 6 : 8,
                        height: compact ? 6 : 8,
                        decoration: BoxDecoration(
                          color: style.accentColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: style.accentColor.withValues(alpha: 0.65),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!compact)
                    Align(
                      alignment: Alignment.bottomRight,
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          concert.genre.toUpperCase(),
                          style: AppTypography.labelCaps.copyWith(
                            fontSize: 9,
                            letterSpacing: 2.0,
                            color: style.accentColor.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PosterMotifPainter extends CustomPainter {
  const _PosterMotifPainter({required this.style});

  final ConcertPosterStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final accent = style.accentColor;
    final softStroke = Paint()
      ..color = accent.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final glowFill = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.42),
          accent.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.52, size.height * 0.4),
          radius: size.width * 0.55,
        ),
      );

    canvas.drawRect(Offset.zero & size, glowFill);

    switch (style.motif) {
      case PosterMotif.eclipse:
        final center = Offset(size.width * 0.52, size.height * 0.4);
        final r = size.shortestSide * 0.26;
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = accent.withValues(alpha: 0.25)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          center.translate(r * 0.18, -r * 0.08),
          r * 0.86,
          Paint()..color = style.secondaryColor.withValues(alpha: 0.92),
        );
        canvas.drawCircle(center, r * 1.28, softStroke);
        canvas.drawCircle(center, r * 1.56, softStroke);
        break;

      case PosterMotif.soundwave:
        final barCount = 18;
        final barWidth = size.width / (barCount * 1.8);
        final midY = size.height * 0.44;
        for (var i = 0; i < barCount; i++) {
          final norm = (i - barCount / 2).abs() / (barCount / 2);
          final wave = (math.sin(i * 0.85) * 0.5 + 0.5);
          final height = size.height * (0.08 + (1 - norm * 0.65) * wave * 0.34);
          final x = (i + 1) * (size.width / (barCount + 1));
          final rect = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, midY),
              width: barWidth,
              height: height,
            ),
            const Radius.circular(4),
          );
          canvas.drawRRect(
            rect,
            Paint()
              ..color = accent.withValues(alpha: 0.18 + (1 - norm) * 0.38),
          );
        }
        break;

      case PosterMotif.prism:
        final cx = size.width * 0.5;
        final cy = size.height * 0.42;
        final radius = size.shortestSide * 0.3;
        for (var i = 0; i < 4; i++) {
          final scale = 1.0 - (i * 0.2);
          final path = Path()
            ..moveTo(cx, cy - radius * scale)
            ..lineTo(cx + radius * 0.92 * scale, cy + radius * 0.72 * scale)
            ..lineTo(cx - radius * 0.92 * scale, cy + radius * 0.72 * scale)
            ..close();
          canvas.drawPath(
            path,
            Paint()
              ..color = accent.withValues(alpha: 0.14 + i * 0.11)
              ..style = i == 3 ? PaintingStyle.fill : PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
        break;

      case PosterMotif.vinyl:
        final center = Offset(size.width * 0.5, size.height * 0.42);
        final maxR = size.shortestSide * 0.34;
        for (var i = 1; i <= 6; i++) {
          canvas.drawCircle(
            center,
            maxR * (i / 6),
            Paint()
              ..color = accent.withValues(alpha: 0.1 + i * 0.04)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.1,
          );
        }
        canvas.drawCircle(
          center,
          maxR * 0.28,
          Paint()..color = accent.withValues(alpha: 0.55),
        );
        canvas.drawCircle(
          center,
          maxR * 0.08,
          Paint()..color = style.secondaryColor,
        );
        break;

      case PosterMotif.spotlight:
        final topOrigin = Offset(size.width * 0.5, -size.height * 0.05);
        final beam = Path()
          ..moveTo(topOrigin.dx, topOrigin.dy)
          ..lineTo(size.width * 0.92, size.height * 0.76)
          ..lineTo(size.width * 0.08, size.height * 0.76)
          ..close();
        canvas.drawPath(
          beam,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: 0.48),
                accent.withValues(alpha: 0.02),
              ],
            ).createShader(Offset.zero & size),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.5, size.height * 0.74),
            width: size.width * 0.76,
            height: size.height * 0.12,
          ),
          softStroke,
        );
        break;

      case PosterMotif.horizon:
        final sunCenter = Offset(size.width * 0.5, size.height * 0.4);
        final sunR = size.shortestSide * 0.23;
        canvas.drawCircle(
          sunCenter,
          sunR,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: 0.75),
                accent.withValues(alpha: 0.1),
              ],
            ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR)),
        );
        for (var i = 0; i < 6; i++) {
          final y = size.height * (0.48 + i * 0.055);
          canvas.drawLine(
            Offset(size.width * 0.12, y),
            Offset(size.width * 0.88, y),
            Paint()
              ..color = accent.withValues(alpha: 0.34 - i * 0.04)
              ..strokeWidth = 1.2,
          );
        }
        break;
    }

    // Fine editorial dot matrix in upper corner.
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        canvas.drawCircle(
          Offset(16 + col * 9.0, size.height * 0.16 + row * 9.0),
          1.1,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PosterMotifPainter oldDelegate) =>
      oldDelegate.style.motif != style.motif ||
      oldDelegate.style.accentColor != style.accentColor;
}
