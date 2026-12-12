import 'package:flutter/foundation.dart';

import '../constants.dart';
import '../data/app_database.dart';
import '../models/lesson.dart';

/// Résultat d'un quiz, renvoyé à l'écran de résultat.
class QuizOutcome {
  const QuizOutcome({
    required this.score,
    required this.passed,
    required this.unlockedNext,
    required this.unlockedLab,
  });

  final int score;
  final bool passed;

  /// La leçon suivante vient d'être débloquée par ce quiz.
  final Lesson? unlockedNext;

  /// Le laboratoire vient d'être débloqué par ce quiz.
  final bool unlockedLab;
}

/// Leçons, recherche, déblocage, scores et réinitialisation.
class ProgressController extends ChangeNotifier {
  ProgressController(this._db);

  final AppDatabase _db;

  /// Toutes les leçons (sans filtre), triées par position.
  List<Lesson> lessons = [];

  /// Leçons filtrées par la recherche en cours.
  List<Lesson> searchResults = [];

  String query = '';

  Future<void> load() async {
    lessons = await _db.lessons();
    searchResults = query.isEmpty ? lessons : await _db.lessons(query: query);
    notifyListeners();
  }

  Future<void> search(String text) async {
    query = text;
    searchResults = text.trim().isEmpty ? lessons : await _db.lessons(query: text);
    notifyListeners();
  }

  int get completedCount => lessons.where((l) => l.isCompleted).length;

  int get total => lessons.length;

  int get remainingQuizzes => total - completedCount;

  bool get labUnlocked => lessons.isNotEmpty && completedCount == total;

  /// Moyenne des meilleurs scores des quiz déjà tentés (0 si aucun).
  int get averageScore {
    final tried = lessons.where((l) => l.bestScore > 0).toList();
    if (tried.isEmpty) return 0;
    return (tried.fold<int>(0, (s, l) => s + l.bestScore) / tried.length)
        .round();
  }

  /// Première leçon non terminée, ou `null` si tout est terminé.
  Lesson? get nextLesson {
    for (final l in lessons) {
      if (!l.isCompleted) return l;
    }
    return null;
  }

  /// Débloquée si première leçon, ou si la précédente est terminée.
  bool isUnlocked(Lesson lesson) {
    if (lesson.position == 1) return true;
    final previous = lessons.where((l) => l.position == lesson.position - 1);
    return previous.isNotEmpty && previous.first.isCompleted;
  }

  Lesson? lessonById(int id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  Lesson? lessonAfter(Lesson lesson) {
    for (final l in lessons) {
      if (l.position == lesson.position + 1) return l;
    }
    return null;
  }

  Future<List<QuizQuestion>> questions(int lessonId) => _db.questions(lessonId);

  /// Enregistre le score, recharge et indique ce qui a été débloqué.
  Future<QuizOutcome> submitQuiz(int lessonId, int score) async {
    final before = lessonById(lessonId);
    final wasCompleted = before?.isCompleted ?? false;
    final labBefore = labUnlocked;
    final passed = score >= kPassScore;
    await _db.saveQuizScore(lessonId, score, passed);
    await load();
    final lesson = lessonById(lessonId);
    final next = lesson == null ? null : lessonAfter(lesson);
    return QuizOutcome(
      score: score,
      passed: passed,
      unlockedNext: passed && !wasCompleted ? next : null,
      unlockedLab: !labBefore && labUnlocked,
    );
  }

  Future<void> resetAll() async {
    await _db.resetAll();
    await load();
  }
}
