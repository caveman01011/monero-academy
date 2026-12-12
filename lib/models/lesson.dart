/// Une leçon et sa progression.
class Lesson {
  const Lesson({
    required this.id,
    required this.position,
    required this.title,
    required this.content,
    this.isCompleted = false,
    this.bestScore = 0,
  });

  factory Lesson.fromMap(Map<String, Object?> map) => Lesson(
        id: map['id'] as int,
        position: map['position'] as int,
        title: map['title'] as String,
        content: map['content'] as String,
        isCompleted: (map['is_completed'] as int? ?? 0) == 1,
        bestScore: map['best_score'] as int? ?? 0,
      );

  final int id;
  final int position;
  final String title;
  final String content;
  final bool isCompleted;
  final int bestScore;

  Map<String, Object?> toMap() => {
        'id': id,
        'position': position,
        'title': title,
        'content': content,
        'is_completed': isCompleted ? 1 : 0,
        'best_score': bestScore,
      };

  /// Premier paragraphe court, pour les aperçus.
  String get excerpt {
    final firstLine = content.split('\n').firstWhere(
          (l) => l.trim().isNotEmpty,
          orElse: () => '',
        );
    return firstLine.trim();
  }
}

/// Une question à choix multiples liée à une leçon.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.lessonId,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
  });

  factory QuizQuestion.fromMap(Map<String, Object?> map) => QuizQuestion(
        id: map['id'] as int,
        lessonId: map['lesson_id'] as int,
        prompt: map['prompt'] as String,
        choices: (map['choices'] as String).split('|'),
        correctIndex: map['correct_index'] as int,
      );

  final int id;
  final int lessonId;
  final String prompt;
  final List<String> choices;
  final int correctIndex;

  Map<String, Object?> toMap() => {
        'id': id,
        'lesson_id': lessonId,
        'prompt': prompt,
        'choices': choices.join('|'),
        'correct_index': correctIndex,
      };
}
