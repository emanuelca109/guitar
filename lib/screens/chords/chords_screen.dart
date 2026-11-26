import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/chords_data.dart';
import '../../models/chord.dart';
import '../../services/storage_service.dart';
import '../../widgets/chord_diagram_widget.dart';

class ChordsScreen extends StatefulWidget {
  const ChordsScreen({super.key});

  @override
  State<ChordsScreen> createState() => _ChordsScreenState();
}

class _ChordsScreenState extends State<ChordsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  String _selectedRoot = 'Todas';

  final List<String> _rootNotes = [
    'Todas',
    'Do (C)',
    'Do# / Reb',
    'Re (D)',
    'Mib / Re#',
    'Mi (E)',
    'Fa (F)',
    'Fa# / Solb',
    'Sol (G)',
    'Sol# / Lab',
    'La (A)',
    'Sib / La#',
    'Si (B)',
  ];

  final List<String> _categories = [
    'Todos',
    'Mayores',
    'Menores',
    'Séptimos',
    'Mayor Séptimo',
    'Menor Séptimo',
    'Add9',
    'Suspendido',
    'Disminuido',
    'Aumentado',
  ];

  List<ChordModel> get _filteredChords {
    return ChordsData.chords.where((chord) {
      // Root Note filter
      bool matchesRoot = true;
      if (_selectedRoot != 'Todas') {
        if (_selectedRoot == 'Do (C)') {
          matchesRoot = chord.root == 'C';
        } else if (_selectedRoot == 'Do# / Reb') {
          matchesRoot = chord.root == 'C#' || chord.root == 'Db';
        } else if (_selectedRoot == 'Re (D)') {
          matchesRoot = chord.root == 'D';
        } else if (_selectedRoot == 'Mib / Re#') {
          matchesRoot = chord.root == 'Eb' || chord.root == 'D#';
        } else if (_selectedRoot == 'Mi (E)') {
          matchesRoot = chord.root == 'E';
        } else if (_selectedRoot == 'Fa (F)') {
          matchesRoot = chord.root == 'F';
        } else if (_selectedRoot == 'Fa# / Solb') {
          matchesRoot = chord.root == 'F#' || chord.root == 'Gb';
        } else if (_selectedRoot == 'Sol (G)') {
          matchesRoot = chord.root == 'G';
        } else if (_selectedRoot == 'Sol# / Lab') {
          matchesRoot = chord.root == 'G#' || chord.root == 'Ab';
        } else if (_selectedRoot == 'La (A)') {
          matchesRoot = chord.root == 'A';
        } else if (_selectedRoot == 'Sib / La#') {
          matchesRoot = chord.root == 'Bb' || chord.root == 'A#';
        } else if (_selectedRoot == 'Si (B)') {
          matchesRoot = chord.root == 'B';
        }
      }

      // Category filter
      bool matchesCategory = true;
      if (_selectedCategory != 'Todos') {
        matchesCategory = chord.qualityLabel.toLowerCase() == _selectedCategory.toLowerCase();
      }

      // Search filter
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        matchesSearch = chord.name.toLowerCase().contains(q) ||
            chord.symbol.toLowerCase().contains(q) ||
            chord.root.toLowerCase().contains(q);
      }

      return matchesRoot && matchesCategory && matchesSearch;
    }).toList();
  }

  void _showChordDetailsModal(ChordModel chord) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return ValueListenableBuilder(
          valueListenable: StorageService().progressNotifier,
          builder: (context, progress, child) {
            final isLearned = progress.learnedChords.contains(chord.id);

            return DraggableScrollableSheet(
              initialChildSize: 0.88,
              minChildSize: 0.55,
              maxChildSize: 0.96,
              expand: false,
              builder: (_, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header drag handle
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Chord Title & Badges
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chord.symbol,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                              Text(
                                chord.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primaryOrange),
                            ),
                            child: Text(
                              chord.difficultyLabel,
                              style: const TextStyle(
                                color: AppColors.primaryOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Large Diagram
                      Center(
                        child: ChordDiagramWidget(
                          chord: chord,
                          width: 220,
                          height: 250,
                          showTitle: false,
                          showPlayButton: false,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Strum Chord Button
                      ElevatedButton.icon(
                        onPressed: () {
                          GuitarAudioService().strumChord(chord.frets);
                        },
                        icon: const Icon(Icons.volume_up),
                        label: const Text('Escuchar Rasgueo Completo'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Mark as Learned Toggle Button
                      OutlinedButton.icon(
                        onPressed: () {
                          StorageService().toggleLearnedChord(chord.id);
                        },
                        icon: Icon(
                          isLearned ? Icons.check_circle : Icons.bookmark_add_outlined,
                          color: isLearned ? AppColors.success : AppColors.primaryOrange,
                        ),
                        label: Text(
                          isLearned ? 'Acorde Dominado (Guardado en Perfil)' : 'Marcar como Aprendido (+15 XP)',
                          style: TextStyle(
                            color: isLearned ? AppColors.success : AppColors.primaryOrange,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isLearned ? AppColors.success : AppColors.primaryOrange,
                          ),
                        ),
                      ),

                      const Divider(height: 30),

                      // ==========================================
                      // GUÍA PASO A PASO: CUERDA POR CUERDA (MEMORIZACIÓN FÁCIL)
                      // ==========================================
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primaryOrange.withOpacity(0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.format_list_numbered, color: AppColors.primaryOrange, size: 22),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Memorización Fácil (Cuerda por Cuerda):',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...chord.stringByStringDetails.map((info) {
                              Color badgeBg;
                              Color badgeBorder;
                              Color badgeText;
                              String statusTag;

                              if (info.isMuted) {
                                badgeBg = AppColors.error.withOpacity(0.15);
                                badgeBorder = AppColors.error;
                                badgeText = AppColors.error;
                                statusTag = 'No tocar (X)';
                              } else if (info.isOpen) {
                                badgeBg = AppColors.gold.withOpacity(0.15);
                                badgeBorder = AppColors.gold;
                                badgeText = AppColors.gold;
                                statusTag = 'Al aire (0)';
                              } else {
                                badgeBg = AppColors.primaryOrange.withOpacity(0.15);
                                badgeBorder = AppColors.primaryOrange;
                                badgeText = Colors.white;
                                statusTag = 'Traste ${info.fret}';
                              }

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: badgeBg,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: badgeBorder),
                                        ),
                                        child: Text(
                                          '${info.stringNumber}ª Cuerda',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: badgeText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          info.isMuted
                                              ? 'Silenciada (No rasguear)'
                                              : (info.isOpen
                                                  ? 'Vibra libremente al aire'
                                                  : 'Pisar en Traste ${info.fret} ${_getFingerLabel(info.finger)}'),
                                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: badgeBg,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          statusTag,
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeText),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Detailed finger placement note
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Consejo de postura:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.gold),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              chord.fingerPlacement,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Formula and notes
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Fórmula armónica: ',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  chord.formula,
                                  style: const TextStyle(color: AppColors.gold, fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text(
                                  'Notas del acorde: ',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  chord.notesInChord.join(' - '),
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  String _getFingerLabel(int finger) {
    switch (finger) {
      case 1:
        return 'con Dedo 1 (Índice)';
      case 2:
        return 'con Dedo 2 (Medio)';
      case 3:
        return 'con Dedo 3 (Anular)';
      case 4:
        return 'con Dedo 4 (Meñique)';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca de Acordes'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar (ej. Do, Am, D7, Kevin Kaarl, Sol)...',
                prefixIcon: const Icon(Icons.search, color: AppColors.primaryOrange),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.textMuted),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surfaceElevated,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primaryOrange),
                ),
              ),
            ),
          ),

          // 1. Selector de Nota Raíz (Do, Re, Mi, Fa, Sol, La, Si...)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.music_note, color: AppColors.gold, size: 16),
                      const SizedBox(width: 6),
                      const Text(
                        'Familia de Nota:',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      if (_selectedRoot != 'Todas')
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedRoot = 'Todas';
                            });
                          },
                          child: const Text(
                            'Ver todas',
                            style: TextStyle(color: AppColors.primaryOrange, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _rootNotes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final root = _rootNotes[index];
                      final isSelected = _selectedRoot == root;

                      return ChoiceChip(
                        label: Text(root),
                        selected: isSelected,
                        selectedColor: AppColors.gold,
                        backgroundColor: AppColors.surfaceElevated,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.black : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (isSelected) {
                              _selectedRoot = 'Todas';
                            } else {
                              _selectedRoot = root;
                              _selectedCategory = 'Todos'; // Mostrar todos los acordes de la nota elegida
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 2. Filtro por Categorías / Cualidad (Mayores, Menores, 7mas...)
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;

                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primaryOrange,
                  backgroundColor: AppColors.surfaceElevated,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 11,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    }
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 6),

          // Count and Status Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredChords.length} acordes encontrados',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                ValueListenableBuilder(
                  valueListenable: StorageService().progressNotifier,
                  builder: (context, progress, child) {
                    return Text(
                      '${progress.learnedChords.length} dominados',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Chords Grid
          Expanded(
            child: _filteredChords.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'No hay acordes con esta combinación de nota y cualidad.',
                        style: TextStyle(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.70,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: _filteredChords.length,
                    itemBuilder: (context, index) {
                      final chord = _filteredChords[index];
                      return ValueListenableBuilder(
                        valueListenable: StorageService().progressNotifier,
                        builder: (context, progress, child) {
                          final isLearned = progress.learnedChords.contains(chord.id);

                          return InkWell(
                            onTap: () => _showChordDetailsModal(chord),
                            borderRadius: BorderRadius.circular(16),
                            child: Card(
                              color: AppColors.card,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: isLearned ? AppColors.gold : AppColors.cardBorder,
                                  width: isLearned ? 1.5 : 1,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      children: [
                                        // Symbol and Name
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              chord.symbol,
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primaryOrange,
                                              ),
                                            ),
                                            Text(
                                              chord.qualityLabel,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          chord.name,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),

                                        // Compact Mini-Diagram
                                        Expanded(
                                          child: ChordDiagramWidget(
                                            chord: chord,
                                            width: 130,
                                            height: 150,
                                            showTitle: false,
                                            showPlayButton: false,
                                          ),
                                        ),

                                        // Play audio button
                                        IconButton(
                                          icon: const Icon(
                                            Icons.volume_up,
                                            color: AppColors.primaryOrange,
                                            size: 20,
                                          ),
                                          tooltip: 'Tocar sonido',
                                          onPressed: () {
                                            GuitarAudioService().strumChord(chord.frets);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Checkmark badge if learned
                                  if (isLearned)
                                    const Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Icon(
                                        Icons.check_circle,
                                        color: AppColors.gold,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
