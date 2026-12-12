import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';

/// Ligne de la liste des leçons : numéro, titre, extrait et état.
class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.lesson,
    required this.unlocked,
    required this.onTap,
  });

  final Lesson lesson;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Widget status;
    if (lesson.isCompleted) {
      status = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          Text('${lesson.bestScore} %', style: theme.textTheme.labelSmall),
        ],
      );
    } else if (unlocked) {
      status = Icon(Icons.radio_button_unchecked, color: scheme.primary);
    } else {
      status = Icon(Icons.lock, color: scheme.outline);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor:
              unlocked ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          foregroundColor: unlocked ? scheme.onPrimaryContainer : scheme.outline,
          child: Text('${lesson.position}'),
        ),
        title: Text(
          lesson.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: unlocked ? null : scheme.outline,
          ),
        ),
        subtitle: Text(
          lesson.excerpt,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: status,
      ),
    );
  }
}
