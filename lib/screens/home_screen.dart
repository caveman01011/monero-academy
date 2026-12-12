import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../controllers/mining_controller.dart';
import '../controllers/progress_controller.dart';
import '../widgets/progress_ring.dart';
import '../widgets/xmr_amount.dart';
import 'lesson_detail_screen.dart';

/// Écran 1 : progression globale, solde virtuel et accès aux modules.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final mining = context.watch<MiningController>();
    final theme = Theme.of(context);
    final next = progress.nextLesson;

    return Scaffold(
      appBar: AppBar(title: const Text('Monero Academy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Apprenez Monero pas à pas',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Leçons, quiz et simulation de minage, entièrement hors ligne.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          // Carte de progression
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ma progression', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ProgressRing(
                        done: progress.completedCount,
                        total: progress.total,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Leçons terminées',
                                style: theme.textTheme.labelLarge),
                            const SizedBox(height: 4),
                            Text(
                              'Score moyen : ${progress.averageScore} %',
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              next == null
                                  ? 'Toutes les leçons sont terminées !'
                                  : 'Prochaine étape : ${next.title}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: Icon(next == null ? Icons.memory : Icons.play_arrow),
                      label: Text(next == null
                          ? 'Aller au laboratoire'
                          : 'Continuer'),
                      onPressed: () {
                        if (next == null) {
                          RootShell.goTo(context, AppTab.lab);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LessonDetailScreen(lessonId: next.id),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Carte solde
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Solde virtuel', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  XmrAmount(mining.balance),
                  const SizedBox(height: 4),
                  Text(
                    '${mining.blocks.length} bloc(s) miné(s) · sans valeur réelle',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Modules', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _ModuleTile(
                icon: Icons.menu_book,
                label: 'Leçons',
                onTap: () => RootShell.goTo(context, AppTab.lessons),
              ),
              _ModuleTile(
                icon: progress.labUnlocked ? Icons.memory : Icons.lock,
                label: 'Laboratoire',
                locked: !progress.labUnlocked,
                onTap: () => RootShell.goTo(context, AppTab.lab),
              ),
              _ModuleTile(
                icon: Icons.history,
                label: 'Historique',
                onTap: () => RootShell.goTo(context, AppTab.history),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: locked ? scheme.surfaceContainerHighest : scheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: locked ? scheme.outline : scheme.onPrimaryContainer,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: locked ? scheme.outline : scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
