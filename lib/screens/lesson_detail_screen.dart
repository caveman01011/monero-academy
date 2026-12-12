import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/progress_controller.dart';
import 'quiz_screen.dart';

/// Contenu d'une leçon et bouton « Passer le quiz ».
class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({super.key, required this.lessonId});

  final int lessonId;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final lesson = progress.lessonById(lessonId);
    final theme = Theme.of(context);

    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Leçon introuvable')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.bookmark_outline, size: 18),
                  label: Text('Leçon ${lesson.position} / ${progress.total}'),
                ),
                if (lesson.isCompleted)
                  Chip(
                    avatar: const Icon(Icons.check_circle,
                        size: 18, color: Colors.green),
                    label: Text('Réussie · ${lesson.bestScore} %'),
                  )
                else if (lesson.bestScore > 0)
                  Chip(label: Text('Meilleur score : ${lesson.bestScore} %')),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              lesson.content,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.quiz),
            label: Text(lesson.isCompleted ? 'Repasser le quiz' : 'Passer le quiz'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => QuizScreen(lessonId: lesson.id),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
