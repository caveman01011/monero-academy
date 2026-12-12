import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/progress_controller.dart';
import '../models/lesson.dart';
import 'quiz_result_screen.dart';

/// Écran 3 : questions à choix multiples avec correction.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.lessonId});

  final int lessonId;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final Future<List<QuizQuestion>> _questions;
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _answered = false;
  int _correctCount = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _questions = context.read<ProgressController>().questions(widget.lessonId);
  }

  Future<void> _onMainButton(List<QuizQuestion> questions) async {
    final question = questions[_currentIndex];
    if (!_answered) {
      setState(() {
        _answered = true;
        if (_selectedIndex == question.correctIndex) _correctCount++;
      });
      return;
    }
    if (_currentIndex < questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _answered = false;
      });
      return;
    }
    // Dernière question : enregistrer et afficher le résultat.
    setState(() => _submitting = true);
    final score = (_correctCount * 100 / questions.length).round();
    final progress = context.read<ProgressController>();
    final outcome = await progress.submitQuiz(widget.lessonId, score);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          lessonId: widget.lessonId,
          correct: _correctCount,
          total: questions.length,
          outcome: outcome,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = context.read<ProgressController>().lessonById(widget.lessonId);
    return Scaffold(
      appBar: AppBar(title: Text('Quiz · ${lesson?.title ?? ''}')),
      body: FutureBuilder<List<QuizQuestion>>(
        future: _questions,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final questions = snapshot.data!;
          if (questions.isEmpty) {
            return const Center(child: Text('Aucune question pour cette leçon'));
          }
          return _buildQuestion(context, questions);
        },
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, List<QuizQuestion> questions) {
    final theme = Theme.of(context);
    final question = questions[_currentIndex];
    final isLast = _currentIndex == questions.length - 1;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + (_answered ? 1 : 0)) / questions.length,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Question ${_currentIndex + 1} / ${questions.length}',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 8),
                Text(question.prompt, style: theme.textTheme.titleLarge),
                const SizedBox(height: 20),
                for (final (i, choice) in question.choices.indexed) ...[
                  _ChoiceCard(
                    text: choice,
                    state: _stateFor(i, question),
                    onTap: _answered
                        ? null
                        : () => setState(() => _selectedIndex = i),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_answered) ...[
                  const SizedBox(height: 8),
                  Text(
                    _selectedIndex == question.correctIndex
                        ? 'Bonne réponse !'
                        : 'Mauvaise réponse. La bonne réponse est : '
                            '${question.choices[question.correctIndex]}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _selectedIndex == question.correctIndex
                          ? Colors.green
                          : theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _selectedIndex == null || _submitting
                  ? null
                  : () => _onMainButton(questions),
              child: Text(
                !_answered
                    ? 'Valider'
                    : isLast
                        ? 'Voir le résultat'
                        : 'Suivant',
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ChoiceState _stateFor(int i, QuizQuestion q) {
    if (!_answered) {
      return i == _selectedIndex ? _ChoiceState.selected : _ChoiceState.idle;
    }
    if (i == q.correctIndex) return _ChoiceState.correct;
    if (i == _selectedIndex) return _ChoiceState.wrong;
    return _ChoiceState.idle;
  }
}

enum _ChoiceState { idle, selected, correct, wrong }

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.text, required this.state, this.onTap});

  final String text;
  final _ChoiceState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color? bg, Color border, IconData icon) = switch (state) {
      _ChoiceState.idle => (null, scheme.outlineVariant, Icons.circle_outlined),
      _ChoiceState.selected =>
        (scheme.primaryContainer, scheme.primary, Icons.radio_button_checked),
      _ChoiceState.correct =>
        (Colors.green.withValues(alpha: 0.18), Colors.green, Icons.check_circle),
      _ChoiceState.wrong =>
        (scheme.errorContainer, scheme.error, Icons.cancel),
    };
    final iconColor = switch (state) {
      _ChoiceState.correct => Colors.green,
      _ChoiceState.wrong => scheme.error,
      _ChoiceState.selected => scheme.primary,
      _ChoiceState.idle => scheme.outline,
    };
    return Card(
      color: bg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border, width: 1.5),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor),
        title: Text(text),
      ),
    );
  }
}
