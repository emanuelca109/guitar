import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';
import '../models/user_progress.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _prefKeyName = 'guitarlab_user_name';
  static const String _prefKeyLevel = 'guitarlab_user_level';
  static const String _prefKeyXp = 'guitarlab_user_xp';
  static const String _prefKeyStreak = 'guitarlab_user_streak';
  static const String _prefKeyLastDate = 'guitarlab_user_last_date';
  static const String _prefKeyPracticeMins = 'guitarlab_user_practice_mins';
  static const String _prefKeyCompletedLessons = 'guitarlab_completed_lessons';
  static const String _prefKeyLearnedChords = 'guitarlab_learned_chords';
  static const String _prefKeyUnlockedBadges = 'guitarlab_unlocked_badges';
  static const String _prefKeyHighScores = 'guitarlab_high_scores';
  static const String _prefKeyCustomSongs = 'guitarlab_custom_songs';

  late SharedPreferences _prefs;
  final ValueNotifier<UserProgress> progressNotifier = ValueNotifier<UserProgress>(const UserProgress());
  final ValueNotifier<List<SongModel>> customSongsNotifier = ValueNotifier<List<SongModel>>([]);

  UserProgress get progress => progressNotifier.value;
  List<SongModel> get customSongs => customSongsNotifier.value;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadProgress();
    _loadCustomSongs();
    _checkDailyStreak();
  }

  void _loadProgress() {
    final name = _prefs.getString(_prefKeyName) ?? 'Guitarrista';
    final level = _prefs.getString(_prefKeyLevel) ?? 'Principiante';
    final xp = _prefs.getInt(_prefKeyXp) ?? 0;
    final streak = _prefs.getInt(_prefKeyStreak) ?? 1;
    final lastDate = _prefs.getString(_prefKeyLastDate) ?? '';
    final practiceMins = _prefs.getInt(_prefKeyPracticeMins) ?? 0;

    final completedList = _prefs.getStringList(_prefKeyCompletedLessons) ?? [];
    final learnedList = _prefs.getStringList(_prefKeyLearnedChords) ?? [];
    final badgesList = _prefs.getStringList(_prefKeyUnlockedBadges) ?? ['bienvenida'];

    final scoresRaw = _prefs.getString(_prefKeyHighScores);
    Map<String, int> scores = {};
    if (scoresRaw != null) {
      try {
        final decoded = jsonDecode(scoresRaw) as Map<String, dynamic>;
        scores = decoded.map((k, v) => MapEntry(k, v as int));
      } catch (_) {}
    }

    progressNotifier.value = UserProgress(
      studentName: name,
      level: level,
      xp: xp,
      streakDays: streak,
      lastPracticeDate: lastDate,
      totalPracticeMinutes: practiceMins,
      completedLessons: completedList.toSet(),
      learnedChords: learnedList.toSet(),
      unlockedBadges: badgesList.toSet(),
      highScores: scores,
    );
  }

  void _loadCustomSongs() {
    final rawList = _prefs.getStringList(_prefKeyCustomSongs) ?? [];
    final List<SongModel> loaded = [];
    for (final str in rawList) {
      try {
        final map = jsonDecode(str) as Map<String, dynamic>;
        loaded.add(SongModel.fromJson(map));
      } catch (_) {}
    }
    customSongsNotifier.value = loaded;
  }

  Future<void> saveCustomSong(SongModel song) async {
    final current = List<SongModel>.from(customSongs);
    final existingIndex = current.indexWhere((s) => s.id == song.id);
    if (existingIndex >= 0) {
      current[existingIndex] = song;
    } else {
      current.insert(0, song);
    }

    customSongsNotifier.value = current;
    final stringList = current.map((s) => jsonEncode(s.toJson())).toList();
    await _prefs.setStringList(_prefKeyCustomSongs, stringList);
    await addXp(40);
    await unlockBadge('compositor_canciones');
  }

  Future<void> deleteCustomSong(String id) async {
    final current = List<SongModel>.from(customSongs)..removeWhere((s) => s.id == id);
    customSongsNotifier.value = current;
    final stringList = current.map((s) => jsonEncode(s.toJson())).toList();
    await _prefs.setStringList(_prefKeyCustomSongs, stringList);
  }

  void _checkDailyStreak() {
    final today = _getTodayDateString();
    final last = progress.lastPracticeDate;

    if (last.isEmpty) {
      _prefs.setString(_prefKeyLastDate, today);
      _prefs.setInt(_prefKeyStreak, 1);
      progressNotifier.value = progress.copyWith(
        lastPracticeDate: today,
        streakDays: 1,
      );
    } else if (last != today) {
      final lastDateTime = DateTime.tryParse(last);
      final now = DateTime.now();
      if (lastDateTime != null) {
        final diffDays = now.difference(lastDateTime).inDays;
        if (diffDays == 1) {
          final newStreak = progress.streakDays + 1;
          _prefs.setInt(_prefKeyStreak, newStreak);
          _prefs.setString(_prefKeyLastDate, today);
          progressNotifier.value = progress.copyWith(
            streakDays: newStreak,
            lastPracticeDate: today,
          );
          if (newStreak >= 3) unlockBadge('racha_3');
          if (newStreak >= 7) unlockBadge('racha_7');
        } else if (diffDays > 1) {
          _prefs.setInt(_prefKeyStreak, 1);
          _prefs.setString(_prefKeyLastDate, today);
          progressNotifier.value = progress.copyWith(
            streakDays: 1,
            lastPracticeDate: today,
          );
        }
      }
    }
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    return "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<void> updateStudentName(String name) async {
    await _prefs.setString(_prefKeyName, name);
    progressNotifier.value = progress.copyWith(studentName: name);
  }

  Future<void> addXp(int amount) async {
    final newXp = progress.xp + amount;
    await _prefs.setInt(_prefKeyXp, newXp);

    String newLevel = progress.level;
    if (newXp >= 1000) {
      newLevel = 'Avanzado';
    } else if (newXp >= 500) {
      newLevel = 'Intermedio';
    } else if (newXp >= 200) {
      newLevel = 'Básico';
    }

    if (newLevel != progress.level) {
      await _prefs.setString(_prefKeyLevel, newLevel);
    }

    progressNotifier.value = progress.copyWith(xp: newXp, level: newLevel);
  }

  Future<void> completeLesson(String lessonId, int xpReward) async {
    final updated = Set<String>.from(progress.completedLessons)..add(lessonId);
    await _prefs.setStringList(_prefKeyCompletedLessons, updated.toList());
    await addXp(xpReward);

    if (updated.length == 1) {
      await unlockBadge('primera_leccion');
    }
    if (updated.length >= 6) {
      await unlockBadge('principiante_completado');
    }

    progressNotifier.value = progress.copyWith(completedLessons: updated);
  }

  Future<void> toggleLearnedChord(String chordId) async {
    final updated = Set<String>.from(progress.learnedChords);
    if (updated.contains(chordId)) {
      updated.remove(chordId);
    } else {
      updated.add(chordId);
      await addXp(15);
      if (updated.length == 1) await unlockBadge('primer_acorde');
      if (updated.length >= 10) await unlockBadge('diez_acordes');
    }
    await _prefs.setStringList(_prefKeyLearnedChords, updated.toList());
    progressNotifier.value = progress.copyWith(learnedChords: updated);
  }

  Future<void> addPracticeMinutes(int minutes) async {
    final newMins = progress.totalPracticeMinutes + minutes;
    await _prefs.setInt(_prefKeyPracticeMins, newMins);
    await addXp(minutes * 2);
    progressNotifier.value = progress.copyWith(totalPracticeMinutes: newMins);
  }

  Future<void> unlockBadge(String badgeKey) async {
    if (progress.unlockedBadges.contains(badgeKey)) return;
    final updated = Set<String>.from(progress.unlockedBadges)..add(badgeKey);
    await _prefs.setStringList(_prefKeyUnlockedBadges, updated.toList());
    await addXp(30);
    progressNotifier.value = progress.copyWith(unlockedBadges: updated);
  }

  Future<void> saveHighScore(String drillKey, int score) async {
    final currentBest = progress.highScores[drillKey] ?? 0;
    if (score > currentBest) {
      final updated = Map<String, int>.from(progress.highScores)..[drillKey] = score;
      await _prefs.setString(_prefKeyHighScores, jsonEncode(updated));
      await addXp(20);
      progressNotifier.value = progress.copyWith(highScores: updated);
    }
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    progressNotifier.value = const UserProgress(unlockedBadges: {'bienvenida'});
    customSongsNotifier.value = [];
  }
}
