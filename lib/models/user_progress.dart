class UserProgress {
  final String studentName;
  final String level; // "Principiante", "Básico", "Intermedio", "Avanzado"
  final int xp;
  final int streakDays;
  final String lastPracticeDate; // "YYYY-MM-DD"
  final int totalPracticeMinutes;
  final Set<String> completedLessons;
  final Set<String> learnedChords;
  final Set<String> unlockedBadges;
  final Map<String, int> highScores; // drillName -> score

  const UserProgress({
    this.studentName = 'Guitarrista',
    this.level = 'Principiante',
    this.xp = 0,
    this.streakDays = 1,
    this.lastPracticeDate = '',
    this.totalPracticeMinutes = 0,
    this.completedLessons = const {},
    this.learnedChords = const {},
    this.unlockedBadges = const {},
    this.highScores = const {},
  });

  UserProgress copyWith({
    String? studentName,
    String? level,
    int? xp,
    int? streakDays,
    String? lastPracticeDate,
    int? totalPracticeMinutes,
    Set<String>? completedLessons,
    Set<String>? learnedChords,
    Set<String>? unlockedBadges,
    Map<String, int>? highScores,
  }) {
    return UserProgress(
      studentName: studentName ?? this.studentName,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastPracticeDate: lastPracticeDate ?? this.lastPracticeDate,
      totalPracticeMinutes: totalPracticeMinutes ?? this.totalPracticeMinutes,
      completedLessons: completedLessons ?? this.completedLessons,
      learnedChords: learnedChords ?? this.learnedChords,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
      highScores: highScores ?? this.highScores,
    );
  }
}

