import 'package:flutter/material.dart';
import 'quiz_question.dart';

class LessonSection {
  final String title;
  final String body;
  final List<String> bulletPoints;
  final String? tip;
  final IconData? icon;

  const LessonSection({
    required this.title,
    required this.body,
    this.bulletPoints = const [],
    this.tip,
    this.icon,
  });
}

class LessonModel {
  final String id;
  final int levelNumber; // 1, 2, 3, 4
  final String levelTitle; // "Principiante", "Básico", "Intermedio", "Avanzado"
  final String title;
  final String subtitle;
  final int durationMinutes;
  final IconData icon;
  final List<LessonSection> sections;
  final String exerciseDescription;
  final List<QuizQuestion> quizQuestions;
  final int xpReward;

  const LessonModel({
    required this.id,
    required this.levelNumber,
    required this.levelTitle,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    required this.icon,
    required this.sections,
    required this.exerciseDescription,
    required this.quizQuestions,
    this.xpReward = 50,
  });
}

