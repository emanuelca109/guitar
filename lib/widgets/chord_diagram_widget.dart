import 'package:flutter/material.dart';
import '../core/audio/guitar_audio_service.dart';
import '../core/theme/app_theme.dart';
import '../models/chord.dart';

class ChordDiagramWidget extends StatelessWidget {
  final ChordModel chord;
  final double width;
  final double height;
  final bool showPlayButton;
  final bool showTitle;

  const ChordDiagramWidget({
    super.key,
    required this.chord,
    this.width = 190,
    this.height = 240,
    this.showPlayButton = true,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTitle) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                chord.symbol,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryOrange,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                chord.name,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: CustomPaint(
            painter: _ChordDiagramPainter(chord: chord),
          ),
        ),
        if (showPlayButton) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              GuitarAudioService().strumChord(chord.frets);
            },
            icon: const Icon(Icons.volume_up, size: 18, color: AppColors.primaryOrange),
            label: const Text('Escuchar acorde', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ],
    );
  }
}

class _ChordDiagramPainter extends CustomPainter {
  final ChordModel chord;

  _ChordDiagramPainter({required this.chord});

  @override
  void paint(Canvas canvas, Size size) {
    const int numFrets = 5;
    const int numStrings = 6;

    final topHeaderSpace = 24.0;
    final leftLabelSpace = 24.0;
    final gridWidth = size.width - leftLabelSpace - 12;
    final gridHeight = size.height - topHeaderSpace - 12;

    final stringSpacing = gridWidth / (numStrings - 1);
    final fretSpacing = gridHeight / numFrets;

    final gridLeft = leftLabelSpace;
    final gridTop = topHeaderSpace;
    final gridRight = gridLeft + gridWidth;
    final gridBottom = gridTop + gridHeight;

    // 1. Draw Nut or Base Fret indicator
    final isAtNut = chord.baseFret <= 1;
    if (isAtNut) {
      final nutPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(gridLeft - 1, gridTop),
        Offset(gridRight + 1, gridTop),
        nutPaint,
      );
    } else {
      // Draw fret number text at the left
      final textSpan = TextSpan(
        text: '${chord.baseFret}fr',
        style: const TextStyle(
          color: AppColors.gold,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(2, gridTop + fretSpacing * 0.2),
      );
    }

    // 2. Draw Fret lines (horizontal)
    final fretPaint = Paint()
      ..color = AppColors.fretWire
      ..strokeWidth = 1.5;

    for (int i = 0; i <= numFrets; i++) {
      final y = gridTop + i * fretSpacing;
      if (i > 0 || !isAtNut) {
        canvas.drawLine(Offset(gridLeft, y), Offset(gridRight, y), fretPaint);
      }
    }

    // 3. Draw Strings (vertical, thicker for 6th string, thinner for 1st)
    for (int s = 0; s < numStrings; s++) {
      final x = gridLeft + s * stringSpacing;
      // String gauge thickness: string 6 (s=0) is thickest, string 1 (s=5) is thinnest
      final thickness = 3.0 - (s * 0.35);
      final stringPaint = Paint()
        ..color = s < 3 ? AppColors.stringBronze : AppColors.stringSilver
        ..strokeWidth = thickness;

      canvas.drawLine(Offset(x, gridTop), Offset(x, gridBottom), stringPaint);

      // Top markers: O or X
      final fretVal = chord.frets[s]; // 0 is String 6, 5 is String 1
      if (fretVal == -1) {
        // Draw X
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '✕',
            style: TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(x - 5, 4));
      } else if (fretVal == 0) {
        // Draw O
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '○',
            style: TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(x - 5, 3));
      }
    }

    // 4. Draw Barre if present
    if (chord.hasBarre && chord.barreFret != null) {
      final relativeBarreFret = chord.barreFret! - chord.baseFret + 1;
      if (relativeBarreFret >= 1 && relativeBarreFret <= numFrets) {
        final barreY = gridTop + (relativeBarreFret - 0.5) * fretSpacing;
        final startS = 6 - (chord.barreFromString ?? 6);
        final endS = 6 - (chord.barreToString ?? 1);
        final startX = gridLeft + startS * stringSpacing;
        final endX = gridLeft + endS * stringSpacing;

        final barrePaint = Paint()
          ..color = AppColors.primaryOrange
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(Offset(startX, barreY), Offset(endX, barreY), barrePaint);

        // Barre finger 1 text
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '1',
            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset((startX + endX) / 2 - 3, barreY - 6));
      }
    }

    // 5. Draw Finger Dots
    for (int s = 0; s < numStrings; s++) {
      final fretVal = chord.frets[s];
      if (fretVal > 0) {
        // If this string and fret is covered by the barre with finger 1, suppress duplicate dot
        final fingerNum = chord.fingers[s];
        if (chord.hasBarre && chord.barreFret == fretVal && fingerNum == 1) {
          continue;
        }

        final relativeFret = fretVal - chord.baseFret + 1;
        if (relativeFret >= 1 && relativeFret <= numFrets) {
          final x = gridLeft + s * stringSpacing;
          final y = gridTop + (relativeFret - 0.5) * fretSpacing;

          // Dot circle
          final dotPaint = Paint()
            ..color = AppColors.primaryOrange
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(x, y), 9.0, dotPaint);

          // Finger number text (1: índice, 2: medio, 3: anular, 4: meñique)
          if (fingerNum > 0) {
            final textPainter = TextPainter(
              text: TextSpan(
                text: '$fingerNum',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChordDiagramPainter oldDelegate) {
    return oldDelegate.chord != chord;
  }
}

