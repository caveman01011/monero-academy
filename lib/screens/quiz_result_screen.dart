import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../constants.dart';
import '../controllers/progress_controller.dart';
import 'quiz_screen.dart';

/// Score du quiz et ce qu'il a débloqué.
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.lessonId,
    required this.correct,
    required this.total,
    required this.outcome,
  });

  final int lessonId;
  final int correct;
  final int total;
  final QuizOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passed = outcome.passed;
    final color = passed ? Colors.green : theme.colorScheme.error;

    final String message;
    if (outcome.unlockedLab) {
      message = 'Laboratoire débloqué !';
    } else if (outcome.unlockedNext != null) {
      message = 'Leçon suivante débloquée !\n« ${outcome.unlockedNext!.title} »';
    } else if (passed) {
      message = 'Quiz réussi, bravo !';
    } else {
      message = 'Il faut au moins $kPassScore % pour réussir. Relisez la leçon '
          'et réessayez.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                passed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: 96,
                color: color,
              ),
              const SizedBox(height: 16),
              Text(
                '${outcome.score} %',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                '$correct bonne(s) réponse(s) sur $total',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const Spacer(),
              if (outcome.unlockedLab) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.memory),
                  label: const Text('Ouvrir le laboratoire'),
                  onPressed: () => _backToShell(context, AppTab.lab),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.replay),
                label: const Text('Recommencer'),
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => QuizScreen(lessonId: lessonId),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.menu_book),
                label: const Text('Retour aux leçons'),
                onPressed: () => _backToShell(context, AppTab.lessons),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _backToShell(BuildContext context, int tab) =>
      RootShell.goTo(context, tab);
}
