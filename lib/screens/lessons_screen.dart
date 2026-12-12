import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/progress_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/lesson_tile.dart';
import 'lesson_detail_screen.dart';

/// Écran 2 : liste des leçons avec recherche et état de déblocage.
class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(BuildContext context, ProgressController progress, int index) {
    final lesson = progress.searchResults[index];
    if (!progress.isUnlocked(lesson)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Réussissez le quiz précédent pour débloquer cette leçon',
            ),
          ),
        );
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => LessonDetailScreen(lessonId: lesson.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final results = progress.searchResults;

    return Scaffold(
      appBar: AppBar(title: const Text('Leçons')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _search,
              hintText: 'Rechercher une leçon',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Effacer',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                      progress.search('');
                    },
                  ),
              ],
              onChanged: (text) {
                setState(() {});
                progress.search(text);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  '${progress.completedCount} / ${progress.total} terminées',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress.total == 0
                        ? 0
                        : progress.completedCount / progress.total,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    message:
                        'Aucune leçon ne correspond à « ${progress.query.trim()} »',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => LessonTile(
                      lesson: results[i],
                      unlocked: progress.isUnlocked(results[i]),
                      onTap: () => _open(context, progress, i),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
