import 'package:flutter/material.dart';
import '../core/audio/guitar_audio_service.dart';
import '../core/constants/musical_constants.dart';
import '../core/theme/app_theme.dart';

class FretboardInteractiveWidget extends StatefulWidget {
  final int totalFrets;
  final String? highlightNote; // e.g. "C", "E", or null for all
  final void Function(int stringNum, int fret, NoteInfo note)? onNoteTapped;
  final bool showAllNoteNames;

  const FretboardInteractiveWidget({
    super.key,
    this.totalFrets = 13, // 0 to 12
    this.highlightNote,
    this.onNoteTapped,
    this.showAllNoteNames = false,
  });

  @override
  State<FretboardInteractiveWidget> createState() => _FretboardInteractiveWidgetState();
}

class _FretboardInteractiveWidgetState extends State<FretboardInteractiveWidget> {
  int? _selectedString;
  int? _selectedFret;
  NoteInfo? _lastPlayedNote;

  void _handleFretTap(int stringNum, int fret) {
    final note = MusicalConstants.getNoteAtFret(stringNum, fret);
    setState(() {
      _selectedString = stringNum;
      _selectedFret = fret;
      _lastPlayedNote = note;
    });

    GuitarAudioService().playFret(stringNum, fret);
    widget.onNoteTapped?.call(stringNum, fret, note);
  }

  @override
  Widget build(BuildContext context) {
    const double fretWidth = 62.0;
    const double stringHeight = 36.0;
    final totalWidth = widget.totalFrets * fretWidth + 40.0;
    const totalHeight = 6 * stringHeight + 35.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Current active note banner
        if (_lastPlayedNote != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryOrange.withOpacity(0.2),
                  AppColors.gold.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryOrange.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.music_note, color: AppColors.primaryOrange, size: 20),
                const SizedBox(width: 8),
                Text(
                  '$_selectedStringª Cuerda, Traste $_selectedFret: ',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                Text(
                  '${_lastPlayedNote!.name} (${_lastPlayedNote!.fullEnglishName})',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_lastPlayedNote!.frequency.toStringAsFixed(1)} Hz',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),

        // Scrollable Fretboard Container
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Container(
            width: totalWidth,
            height: totalHeight,
            decoration: BoxDecoration(
              color: AppColors.woodFretboard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.woodDark, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Inlay markers (dots on fret 3, 5, 7, 9, and double dot on 12)
                ..._buildInlayMarkers(fretWidth, stringHeight),

                // Fret wire dividers
                ..._buildFretWires(fretWidth, totalHeight),

                // Fret numbers header row
                ..._buildFretNumbers(fretWidth),

                // 6 Strings and interactive touch areas
                ..._buildInteractiveStrings(fretWidth, stringHeight),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildInlayMarkers(double fretWidth, double stringHeight) {
    final List<Widget> markers = [];
    final singleDotFrets = [3, 5, 7, 9];

    for (int fret in singleDotFrets) {
      if (fret < widget.totalFrets) {
        final x = 40.0 + (fret - 0.5) * fretWidth;
        final y = 20.0 + 3 * stringHeight;
        markers.add(
          Positioned(
            left: x - 5,
            top: y - 5,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.fretMarker,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 2)],
              ),
            ),
          ),
        );
      }
    }

    // Fret 12 double dot
    if (widget.totalFrets > 12) {
      final x = 40.0 + (12 - 0.5) * fretWidth;
      markers.add(
        Positioned(
          left: x - 5,
          top: 20.0 + 1.8 * stringHeight,
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppColors.fretMarker,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
      markers.add(
        Positioned(
          left: x - 5,
          top: 20.0 + 4.2 * stringHeight,
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppColors.fretMarker,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  List<Widget> _buildFretWires(double fretWidth, double totalHeight) {
    final List<Widget> wires = [];
    // Nut (traste 0)
    wires.add(
      Positioned(
        left: 40.0,
        top: 0,
        bottom: 0,
        child: Container(
          width: 6,
          color: Colors.white,
        ),
      ),
    );

    for (int f = 1; f < widget.totalFrets; f++) {
      wires.add(
        Positioned(
          left: 40.0 + f * fretWidth,
          top: 18,
          bottom: 0,
          child: Container(
            width: 2.2,
            color: AppColors.fretWire,
          ),
        ),
      );
    }
    return wires;
  }

  List<Widget> _buildFretNumbers(double fretWidth) {
    final List<Widget> numbers = [];
    numbers.add(
      const Positioned(
        left: 12,
        top: 3,
        child: Text(
          'Aire',
          style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );

    for (int f = 1; f < widget.totalFrets; f++) {
      numbers.add(
        Positioned(
          left: 40.0 + (f - 0.5) * fretWidth - 6,
          top: 3,
          child: Text(
            '$f',
            style: TextStyle(
              color: [3, 5, 7, 9, 12].contains(f) ? AppColors.gold : AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
    return numbers;
  }

  List<Widget> _buildInteractiveStrings(double fretWidth, double stringHeight) {
    final List<Widget> stringWidgets = [];

    // Strings 1 to 6
    // Top string visually is string 1 (Mi agudo) or string 6?
    // In standard guitar tab and view, top is string 1 (high E) or string 6 (low E).
    // Let's place String 1 at top row, String 6 at bottom row (natural player looking down at fretboard)
    for (int sIndex = 0; sIndex < 6; sIndex++) {
      final stringNum = sIndex + 1; // 1 to 6
      final y = 20.0 + (sIndex + 0.5) * stringHeight;
      final thickness = 1.2 + (sIndex * 0.45); // string 6 is thickest

      // Physical string wire line
      stringWidgets.add(
        Positioned(
          left: 0,
          right: 0,
          top: y - (thickness / 2),
          child: Container(
            height: thickness,
            color: sIndex >= 3 ? AppColors.stringBronze : AppColors.stringSilver,
          ),
        ),
      );

      // Open string button (fret 0)
      final openNote = MusicalConstants.getNoteAtFret(stringNum, 0);
      final isSelectedOpen = _selectedString == stringNum && _selectedFret == 0;
      final isHighlightedOpen = widget.highlightNote != null &&
          (openNote.englishName == widget.highlightNote || openNote.name == widget.highlightNote);

      stringWidgets.add(
        Positioned(
          left: 4,
          top: y - 14,
          child: GestureDetector(
            onTap: () => _handleFretTap(stringNum, 0),
            child: Container(
              width: 32,
              height: 28,
              decoration: BoxDecoration(
                color: isSelectedOpen
                    ? AppColors.primaryOrange
                    : (isHighlightedOpen ? AppColors.gold : AppColors.surfaceElevated),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelectedOpen ? Colors.white : AppColors.cardBorder,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                openNote.englishName,
                style: TextStyle(
                  color: (isSelectedOpen || isHighlightedOpen) ? Colors.black : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );

      // Fret touch targets for frets 1 to totalFrets
      for (int f = 1; f < widget.totalFrets; f++) {
        final note = MusicalConstants.getNoteAtFret(stringNum, f);
        final isSelected = _selectedString == stringNum && _selectedFret == f;
        final isHighlighted = widget.highlightNote != null &&
            (note.englishName == widget.highlightNote || note.name == widget.highlightNote);
        final showNote = widget.showAllNoteNames || isHighlighted || isSelected;

        final x = 40.0 + (f - 0.5) * fretWidth;

        stringWidgets.add(
          Positioned(
            left: x - 15,
            top: y - 14,
            child: GestureDetector(
              onTap: () => _handleFretTap(stringNum, f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 30,
                height: 28,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryOrange
                      : (isHighlighted
                          ? AppColors.gold
                          : (showNote ? AppColors.surface.withOpacity(0.85) : Colors.transparent)),
                  shape: BoxShape.circle,
                  border: showNote
                      ? Border.all(
                          color: isSelected
                              ? Colors.white
                              : (isHighlighted ? AppColors.gold : AppColors.fretWire.withOpacity(0.6)),
                          width: 1.5,
                        )
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryOrange.withOpacity(0.6),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: showNote
                    ? Text(
                        note.englishName,
                        style: TextStyle(
                          color: (isSelected || isHighlighted) ? Colors.black : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        );
      }
    }

    return stringWidgets;
  }
}

