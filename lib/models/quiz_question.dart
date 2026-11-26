class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final double? audioFrequency; // If question includes an audio clip to play
  final int? audioStringNumber; // 1 to 6
  final int? audioFret;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.audioFrequency,
    this.audioStringNumber,
    this.audioFret,
  });
}

