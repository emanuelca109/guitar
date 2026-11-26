class SongChordBeat {
  final String chord;
  final int beats; // How many beats to hold this chord
  final String lyricSnippet;

  const SongChordBeat({
    required this.chord,
    required this.beats,
    required this.lyricSnippet,
  });

  Map<String, dynamic> toJson() => {
    'chord': chord,
    'beats': beats,
    'lyricSnippet': lyricSnippet,
  };

  factory SongChordBeat.fromJson(Map<String, dynamic> json) => SongChordBeat(
    chord: json['chord'] as String? ?? 'C',
    beats: json['beats'] as int? ?? 4,
    lyricSnippet: json['lyricSnippet'] as String? ?? '',
  );
}

class SongModel {
  final String id;
  final String title;
  final String artist;
  final String difficulty;
  final int bpm;
  final String timeSignature; // "4/4", "3/4", "6/8"
  final List<String> requiredChords;
  final String strummingPattern;
  final List<String> strummingBeats; // e.g. ['↓', ' ', '↓', '↑', ' ', '↑', '↓', '↑']
  final List<SongChordBeat> progression;
  final String description;
  final String fullLyricsWithChords;
  final bool isCustom;
  final String? audioFilePath;

  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.difficulty,
    required this.bpm,
    required this.timeSignature,
    required this.requiredChords,
    required this.strummingPattern,
    required this.strummingBeats,
    required this.progression,
    required this.description,
    this.fullLyricsWithChords = '',
    this.isCustom = false,
    this.audioFilePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'difficulty': difficulty,
    'bpm': bpm,
    'timeSignature': timeSignature,
    'requiredChords': requiredChords,
    'strummingPattern': strummingPattern,
    'strummingBeats': strummingBeats,
    'progression': progression.map((b) => b.toJson()).toList(),
    'description': description,
    'fullLyricsWithChords': fullLyricsWithChords,
    'isCustom': isCustom,
    'audioFilePath': audioFilePath,
  };

  factory SongModel.fromJson(Map<String, dynamic> json) {
    return SongModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Sin Título',
      artist: json['artist'] as String? ?? 'Artista Desconocido',
      difficulty: json['difficulty'] as String? ?? 'Principiante',
      bpm: json['bpm'] as int? ?? 80,
      timeSignature: json['timeSignature'] as String? ?? '4/4',
      requiredChords: (json['requiredChords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      strummingPattern: json['strummingPattern'] as String? ?? '↓   ↓ ↑   ↑ ↓ ↑',
      strummingBeats: (json['strummingBeats'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['↓', '↑'],
      progression: (json['progression'] as List<dynamic>?)
              ?.map((e) => SongChordBeat.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      description: json['description'] as String? ?? '',
      fullLyricsWithChords: json['fullLyricsWithChords'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
      audioFilePath: json['audioFilePath'] as String?,
    );
  }
}
