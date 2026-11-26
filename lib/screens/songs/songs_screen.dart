import 'package:flutter/material.dart';
import '../../core/audio/guitar_audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/chords_data.dart';
import '../../data/songs_data.dart';
import '../../models/song.dart';
import '../../services/song_analyzer_service.dart';
import '../../services/storage_service.dart';
import 'song_player_screen.dart';

class SongsScreen extends StatefulWidget {
  const SongsScreen({super.key});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  String _selectedFilter = 'Todas';

  final List<String> _filters = [
    'Todas',
    'Kevin Kaarl',
    'Mis Canciones',
    'Principiante',
    'Intermedio',
  ];

  List<SongModel> _getAllSongs(List<SongModel> customSongs) {
    return [...customSongs, ...SongsData.songs];
  }

  List<SongModel> _filterSongs(List<SongModel> allSongs) {
    if (_selectedFilter == 'Todas') {
      return allSongs;
    } else if (_selectedFilter == 'Kevin Kaarl') {
      return allSongs.where((s) => s.artist.toLowerCase().contains('kevin kaarl')).toList();
    } else if (_selectedFilter == 'Mis Canciones') {
      return allSongs.where((s) => s.isCustom).toList();
    } else {
      return allSongs
          .where((s) => s.difficulty.toLowerCase().contains(_selectedFilter.toLowerCase()))
          .toList();
    }
  }

  void _showAddSongDialog(BuildContext context) {
    final titleController = TextEditingController();
    final artistController = TextEditingController(text: 'Mi Artista / Kevin Kaarl');
    final chordsController = TextEditingController(text: 'C, G, Am, F');
    final strummingController = TextEditingController(text: '↓   ↓ ↑   ↑ ↓ ↑');
    final lyricsController = TextEditingController(
      text: '[C] Hoy desperté pensando en ti\n[G] En todas las cosas que vivimos\n[Am] Sé que el camino no es fácil\n[F] Pero juntos podemos seguir',
    );

    int bpm = 80;
    String timeSig = '4/4';
    String diff = 'Principiante';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.add_circle, color: AppColors.primaryOrange, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Subir / Agregar Canción para Practicar',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Título
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título de la canción',
                        hintText: 'ej. Toda Esta Ciudad / San Lucas',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Artista
                    TextField(
                      controller: artistController,
                      decoration: const InputDecoration(
                        labelText: 'Artista',
                        hintText: 'ej. Kevin Kaarl',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // BPM y Compás
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tiempo / Velocidad: $bpm BPM',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                              Slider(
                                value: bpm.toDouble(),
                                min: 50,
                                max: 180,
                                divisions: 130,
                                activeColor: AppColors.primaryOrange,
                                onChanged: (val) {
                                  setModalState(() {
                                    bpm = val.round();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: timeSig,
                          dropdownColor: AppColors.surfaceElevated,
                          style: const TextStyle(color: Colors.white),
                          items: ['4/4', '3/4', '6/8'].map((t) {
                            return DropdownMenuItem(value: t, child: Text(t));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => timeSig = val);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Rasgueo
                    TextField(
                      controller: strummingController,
                      decoration: const InputDecoration(
                        labelText: 'Ritmo / Patrón de Rasgueo',
                        hintText: 'ej. ↓   ↓ ↑   ↑ ↓ ↑',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Acordes necesarios
                    TextField(
                      controller: chordsController,
                      decoration: const InputDecoration(
                        labelText: 'Acordes necesarios (separados por coma)',
                        hintText: 'ej. C, G, Am, F',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Letra con acordes
                    TextField(
                      controller: lyricsController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Letra con acordes entre corchetes [C]',
                        hintText: '[C] Primera línea de letra\n[G] Segunda línea...',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: () {
                        final title = titleController.text.trim();
                        final artist = artistController.text.trim();
                        if (title.isEmpty) return;

                        final chordsList = chordsController.text
                            .split(RegExp(r'[,;\s]+'))
                            .map((c) => c.trim().replaceAll('[', '').replaceAll(']', ''))
                            .where((c) => c.isNotEmpty)
                            .toList();

                        final lyricsText = lyricsController.text.trim();
                        // Auto-detectar acordes de la letra si no los escribió en la casilla
                        if (chordsList.isEmpty && lyricsText.isNotEmpty) {
                          final regex = RegExp(r'\[(.*?)\]');
                          for (final m in regex.allMatches(lyricsText)) {
                            final raw = m.group(1)?.trim() ?? '';
                            if (raw.isNotEmpty && !chordsList.contains(raw)) {
                              chordsList.add(raw);
                            }
                          }
                        }

                        // Construcción inteligente de la progresión con letra real
                        final List<SongChordBeat> progression = [];
                        final beatsPerChord = timeSig == '3/4' ? 3 : (timeSig == '6/8' ? 6 : 4);

                        if (lyricsText.isNotEmpty) {
                          final lines = lyricsText.split('\n');
                          final chordInLineRegex = RegExp(r'\[(.*?)\]');
                          for (final l in lines) {
                            final matches = chordInLineRegex.allMatches(l);
                            if (matches.isNotEmpty) {
                              final cleanLine = l.replaceAll(RegExp(r'\[.*?\]'), '').trim();
                              for (final m in matches) {
                                final ch = m.group(1)?.trim() ?? '';
                                if (ch.isNotEmpty) {
                                  progression.add(SongChordBeat(
                                    chord: ch,
                                    beats: beatsPerChord,
                                    lyricSnippet: cleanLine.isNotEmpty ? cleanLine : 'Toca $ch',
                                  ));
                                }
                              }
                            }
                          }
                        }

                        // Si no había acordes entre corchetes en la letra, usar los de la lista
                        if (progression.isEmpty) {
                          final fallbackChords = chordsList.isEmpty ? ['C', 'G', 'Am', 'F'] : chordsList;
                          for (final ch in fallbackChords) {
                            progression.add(SongChordBeat(
                              chord: ch,
                              beats: beatsPerChord,
                              lyricSnippet: 'Toca $ch con ritmo $timeSig',
                            ));
                          }
                        }

                        final newSong = SongModel(
                          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                          title: title,
                          artist: artist.isEmpty ? 'Canción Personalizada' : artist,
                          difficulty: diff,
                          bpm: bpm,
                          timeSignature: timeSig,
                          requiredChords: chordsList.isEmpty ? ['C', 'G'] : chordsList,
                          strummingPattern: strummingController.text.trim().isEmpty
                              ? '↓   ↓ ↑   ↑ ↓ ↑'
                              : strummingController.text.trim(),
                          strummingBeats: ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑'],
                          progression: progression,
                          description: 'Canción agregada por el estudiante para practicar.',
                          fullLyricsWithChords: lyricsText,
                          isCustom: true,
                        );

                        StorageService().saveCustomSong(newSong);
                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡Canción "$title" guardada con éxito!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Guardar Canción y Practicar'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _importFromFiles(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: const Row(
          children: [
            CircularProgressIndicator(color: AppColors.primaryOrange),
            SizedBox(width: 20),
            Expanded(
              child: Text(
                'Analizando archivo...\nDetectando ritmo, BPM, rasgueo y acordes...',
                style: TextStyle(fontSize: 13, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );

    final result = await SongAnalyzerService().pickAndAnalyzeSong();
    if (context.mounted) {
      Navigator.pop(context); // Cerrar indicador de carga
    }

    if (result == null) return;

    if (context.mounted) {
      _showAnalysisResultDialog(context, result);
    }
  }

  void _showUploadOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Agregar Canción para Practicar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Opción 1: Importar desde archivos
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  _importFromFiles(context);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.folder_open, color: AppColors.gold, size: 26),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Importar desde mis archivos',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Detecta automáticamente el ritmo (BPM), rasgueo y acordes de tu audio (MP3/WAV) o letra (TXT)',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Opción 2: Escribir manualmente
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  _showAddSongDialog(context);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_note, color: AppColors.primaryOrange, size: 26),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Escribir manualmente',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Escribe o pega la letra con acordes entre corchetes [C]',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _showAnalysisResultDialog(BuildContext context, SongAnalysisResult analysis) {
    final titleController = TextEditingController(text: analysis.title);
    final artistController = TextEditingController(text: analysis.artist);
    int bpm = analysis.bpm;
    String strumming = analysis.strummingPattern;
    List<String> chords = List<String>.from(analysis.detectedChords);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.gold, size: 24),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            '¡Canción Analizada con Éxito!',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primaryOrange),
                          ),
                          child: Text(
                            analysis.fileType,
                            style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      analysis.analysisSummary,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const Divider(height: 24),

                    // Título
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título detectado',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                        prefixIcon: Icon(Icons.music_note, color: AppColors.gold, size: 20),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Artista
                    TextField(
                      controller: artistController,
                      decoration: const InputDecoration(
                        labelText: 'Artista',
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                        prefixIcon: Icon(Icons.person, color: AppColors.primaryOrange, size: 20),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Ritmo y BPM detectado
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.speed, color: AppColors.gold, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Ritmo Detectado: $bpm BPM (${analysis.timeSignature})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18, color: AppColors.primaryOrange),
                                    onPressed: () => setModalState(() => bpm = (bpm - 2).clamp(40, 220)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18, color: AppColors.primaryOrange),
                                    onPressed: () => setModalState(() => bpm = (bpm + 2).clamp(40, 220)),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.volume_up, size: 18, color: AppColors.gold),
                                    tooltip: 'Escuchar metrónomo',
                                    onPressed: () => GuitarAudioService().playMetronomeClick(accent: true),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.swap_calls, color: AppColors.primaryOrange, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Rasgueo asignado: $strumming',
                                  style: const TextStyle(fontSize: 12, color: AppColors.gold, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Acordes Detectados
                    const Text(
                      'Acordes detectados (Toca para escuchar postura):',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: chords.map((ch) {
                        return InkWell(
                          onTap: () {
                            final chord = ChordsData.findChord(ch);
                            GuitarAudioService().strumChord(chord.frets);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.primaryOrange),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ch,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.volume_up, size: 14, color: AppColors.gold),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Botón Guardar y Practicar
                    ElevatedButton.icon(
                      onPressed: () {
                        final song = SongModel(
                          id: 'imported_${DateTime.now().millisecondsSinceEpoch}',
                          title: titleController.text.trim().isEmpty ? analysis.title : titleController.text.trim(),
                          artist: artistController.text.trim().isEmpty ? analysis.artist : artistController.text.trim(),
                          difficulty: 'Básico',
                          bpm: bpm,
                          timeSignature: analysis.timeSignature,
                          requiredChords: chords,
                          strummingPattern: strumming,
                          strummingBeats: analysis.strummingBeats,
                          progression: analysis.progression,
                          description: 'Canción importada y analizada automáticamente desde archivo (${analysis.fileType}).',
                          fullLyricsWithChords: analysis.fullLyricsWithChords,
                          isCustom: true,
                          audioFilePath: analysis.audioFilePath,
                        );

                        StorageService().saveCustomSong(song);
                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡"${song.title}" guardada con éxito en Mis Canciones!'),
                            backgroundColor: AppColors.success,
                          ),
                        );

                        // Abrir directamente en el reproductor interactivo
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SongPlayerScreen(song: song),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow, color: Colors.black),
                      label: const Text(
                        'Guardar y Empezar a Practicar',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca de Canciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open, color: AppColors.gold),
            tooltip: 'Importar desde archivos (Audio/Letra)',
            onPressed: () => _importFromFiles(context),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppColors.primaryOrange),
            tooltip: 'Subir Canción',
            onPressed: () => _showUploadOptionsModal(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadOptionsModal(context),
        icon: const Icon(Icons.auto_awesome, color: Colors.black),
        label: const Text('Subir / Importar Canción', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.gold,
      ),
      body: ValueListenableBuilder<List<SongModel>>(
        valueListenable: StorageService().customSongsNotifier,
        builder: (context, customSongs, _) {
          final allSongs = _getAllSongs(customSongs);
          final filtered = _filterSongs(allSongs);

          return Column(
            children: [
              // Filter Chips
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final f = _filters[index];
                    final isSelected = _selectedFilter == f;

                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (f == 'Kevin Kaarl') ...[
                            const Icon(Icons.star, size: 14, color: AppColors.gold),
                            const SizedBox(width: 4),
                          ],
                          if (f == 'Mis Canciones') ...[
                            const Icon(Icons.person, size: 14, color: AppColors.primaryOrange),
                            const SizedBox(width: 4),
                          ],
                          Text(f),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: f == 'Kevin Kaarl' ? AppColors.gold : AppColors.primaryOrange,
                      backgroundColor: AppColors.surfaceElevated,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? (f == 'Kevin Kaarl' ? Colors.black : Colors.white)
                            : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedFilter = f;
                          });
                        }
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 4),

              // Songs List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.music_off, size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              _selectedFilter == 'Mis Canciones'
                                  ? 'Aún no has subido canciones.\n¡Toca "+ Subir Canción" para agregar la tuya!'
                                  : 'No se encontraron canciones con este filtro.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final song = filtered[index];
                          final isKevinKaarl = song.artist.toLowerCase().contains('kevin kaarl');

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: isKevinKaarl
                                    ? AppColors.gold.withOpacity(0.6)
                                    : (song.isCustom ? AppColors.primaryOrange.withOpacity(0.6) : AppColors.cardBorder),
                                width: (isKevinKaarl || song.isCustom) ? 1.5 : 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title, Artist and Badges
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              song.title,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                Text(
                                                  song.artist,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isKevinKaarl ? AppColors.gold : AppColors.textSecondary,
                                                    fontWeight: isKevinKaarl ? FontWeight.bold : FontWeight.normal,
                                                  ),
                                                ),
                                                if (song.isCustom) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primaryOrange.withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: const Text(
                                                      'Personalizada',
                                                      style: TextStyle(fontSize: 10, color: AppColors.primaryOrange),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (song.isCustom)
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                          tooltip: 'Eliminar Canción',
                                          onPressed: () {
                                            StorageService().deleteCustomSong(song.id);
                                          },
                                        )
                                      else
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryOrange.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppColors.primaryOrange),
                                          ),
                                          child: Text(
                                            song.difficulty,
                                            style: const TextStyle(
                                              color: AppColors.primaryOrange,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    song.description,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
                                  ),
                                  const SizedBox(height: 12),

                                  // Required Chords Chips
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      const Text(
                                        'Acordes: ',
                                        style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                                      ),
                                      ...song.requiredChords.map((ch) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceElevated,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                                          ),
                                          child: Text(
                                            ch,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.gold,
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Strumming and BPM row
                                  Row(
                                    children: [
                                      const Icon(Icons.speed, size: 16, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${song.bpm} BPM (${song.timeSignature})',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                      ),
                                      const SizedBox(width: 14),
                                      const Icon(Icons.swap_calls, size: 16, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          song.strummingPattern,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  // Play practice button
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => SongPlayerScreen(song: song),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.play_arrow),
                                      label: const Text('Practicar con Metrónomo y Acordes'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
