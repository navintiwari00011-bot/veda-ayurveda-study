class McqQuestion {
  final String id;
  final String subject;
  final String chapter;
  final String questionHi;
  final String questionEn;
  final List<String> optionsHi;
  final List<String> optionsEn;
  final int correctIndex;
  final String explanationHi;
  final String explanationEn;
  final String difficulty;
  final String? sourceNote;

  const McqQuestion({
    required this.id, required this.subject, required this.chapter,
    required this.questionHi, required this.questionEn,
    required this.optionsHi, required this.optionsEn,
    required this.correctIndex, required this.explanationHi,
    required this.explanationEn, required this.difficulty,
    this.sourceNote,
  });
}
