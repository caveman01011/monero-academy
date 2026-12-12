import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/lesson.dart';
import '../models/mined_block.dart';
import 'seed_content.dart';

/// Unique point d'accès à la base SQLite locale.
class AppDatabase {
  Database? _db;

  Database get _database {
    final db = _db;
    if (db == null) throw StateError('AppDatabase.open() non appelé');
    return db;
  }

  /// Ouvre la base et crée les tables au premier lancement.
  Future<void> open() async {
    final path = p.join(await getDatabasesPath(), 'monero_academy.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE lessons (
            id           INTEGER PRIMARY KEY,
            position     INTEGER NOT NULL,
            title        TEXT NOT NULL,
            content      TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0,
            best_score   INTEGER NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE quiz_questions (
            id            INTEGER PRIMARY KEY,
            lesson_id     INTEGER NOT NULL,
            prompt        TEXT NOT NULL,
            choices       TEXT NOT NULL,
            correct_index INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE mined_blocks (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            mined_at    TEXT NOT NULL,
            difficulty  INTEGER NOT NULL,
            nonce       INTEGER NOT NULL,
            hash        TEXT NOT NULL,
            attempts    INTEGER NOT NULL,
            duration_ms INTEGER NOT NULL,
            reward      REAL NOT NULL
          )''');
      },
    );
  }

  /// Insère le contenu de [seed_content.dart] si la table des leçons est vide.
  Future<void> seedIfEmpty() async {
    final count = Sqflite.firstIntValue(
          await _database.rawQuery('SELECT COUNT(*) FROM lessons'),
        ) ??
        0;
    if (count > 0) return;
    final batch = _database.batch();
    for (final lesson in seedLessons) {
      batch.insert('lessons', lesson.toMap());
    }
    for (final question in seedQuestions) {
      batch.insert('quiz_questions', question.toMap());
    }
    await batch.commit(noResult: true);
  }

  /// Leçons triées par position, filtrées par [query] sur le titre ou le contenu.
  Future<List<Lesson>> lessons({String query = ''}) async {
    final q = query.trim();
    final rows = await _database.query(
      'lessons',
      where: q.isEmpty ? null : 'title LIKE ? OR content LIKE ?',
      whereArgs: q.isEmpty ? null : ['%$q%', '%$q%'],
      orderBy: 'position ASC',
    );
    return rows.map(Lesson.fromMap).toList();
  }

  Future<List<QuizQuestion>> questions(int lessonId) async {
    final rows = await _database.query(
      'quiz_questions',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
      orderBy: 'id ASC',
    );
    return rows.map(QuizQuestion.fromMap).toList();
  }

  /// Garde le meilleur score et marque la leçon terminée si [passed].
  Future<void> saveQuizScore(int lessonId, int score, bool passed) async {
    await _database.rawUpdate(
      '''UPDATE lessons
         SET best_score = MAX(best_score, ?),
             is_completed = CASE WHEN ? = 1 THEN 1 ELSE is_completed END
         WHERE id = ?''',
      [score, passed ? 1 : 0, lessonId],
    );
  }

  /// Blocs minés, du plus récent au plus ancien.
  Future<List<MinedBlock>> blocks() async {
    final rows = await _database.query('mined_blocks', orderBy: 'id DESC');
    return rows.map(MinedBlock.fromMap).toList();
  }

  Future<void> insertBlock(MinedBlock block) async {
    await _database.insert('mined_blocks', block.toMap());
  }

  Future<void> deleteBlock(int id) async {
    await _database.delete('mined_blocks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearBlocks() async {
    await _database.delete('mined_blocks');
  }

  /// Vide l'historique et remet toutes les leçons à zéro.
  Future<void> resetAll() async {
    await _database.transaction((txn) async {
      await txn.delete('mined_blocks');
      await txn.update('lessons', {'is_completed': 0, 'best_score': 0});
    });
  }
}
