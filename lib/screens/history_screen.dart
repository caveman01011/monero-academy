import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../controllers/mining_controller.dart';
import '../controllers/progress_controller.dart';
import '../models/mined_block.dart';
import '../widgets/empty_state.dart';
import '../widgets/hash_text.dart';
import '../widgets/virtual_banner.dart';
import '../widgets/xmr_amount.dart';
import 'mining_screen.dart' show formatDuration;

final _date = DateFormat('d MMM yyyy · HH:mm:ss', 'fr_FR');
final _int = NumberFormat.decimalPattern('fr_FR');

enum _MenuAction { clearHistory, resetAll }

/// Écran 5 : profil, blocs minés, suppression et réinitialisation.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _onMenu(BuildContext context, _MenuAction action) async {
    final mining = context.read<MiningController>();
    final progress = context.read<ProgressController>();
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case _MenuAction.clearHistory:
        final ok = await _confirm(
          context,
          title: 'Vider l\'historique ?',
          message: 'Tous les blocs minés seront supprimés et le solde '
              'virtuel reviendra à 0.',
          confirmLabel: 'Vider',
        );
        if (!ok) return;
        await mining.clearHistory();
        messenger.showSnackBar(
          const SnackBar(content: Text('Historique vidé')),
        );
      case _MenuAction.resetAll:
        final ok = await _confirm(
          context,
          title: 'Réinitialiser toute la progression ?',
          message: 'Les scores, les leçons terminées et l\'historique des '
              'blocs seront effacés. Cette action est définitive.',
          confirmLabel: 'Réinitialiser',
        );
        if (!ok) return;
        mining.stop();
        await progress.resetAll();
        await mining.afterReset();
        messenger.showSnackBar(
          const SnackBar(content: Text('Progression réinitialisée')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mining = context.watch<MiningController>();
    final progress = context.watch<ProgressController>();
    final theme = Theme.of(context);
    final blocks = mining.blocks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique et profil'),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: (a) => _onMenu(context, a),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _MenuAction.clearHistory,
                child: ListTile(
                  leading: Icon(Icons.delete_sweep_outlined),
                  title: Text('Vider l\'historique'),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.resetAll,
                child: ListTile(
                  leading: Icon(Icons.restart_alt),
                  title: Text('Réinitialiser toute la progression'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            sliver: SliverList.list(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              child: const Icon(Icons.person),
                            ),
                            const SizedBox(width: 12),
                            Text('Apprenti mineur',
                                style: theme.textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 16),
                        XmrAmount(mining.balance),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _ProfileStat(
                              value: '${blocks.length}',
                              label: 'Blocs minés',
                            ),
                            _ProfileStat(
                              value:
                                  '${progress.completedCount}/${progress.total}',
                              label: 'Leçons terminées',
                            ),
                            _ProfileStat(
                              value: '${progress.averageScore} %',
                              label: 'Score moyen',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const VirtualBanner(),
                const SizedBox(height: 16),
                Text('Blocs minés', style: theme.textTheme.titleMedium),
                if (blocks.isNotEmpty)
                  Text(
                    'Balayez un bloc pour le supprimer.',
                    style: theme.textTheme.bodySmall,
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (blocks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.view_in_ar_outlined,
                message: 'Aucun bloc miné. Lancez le laboratoire',
                actionLabel: 'Ouvrir le laboratoire',
                onAction: () => RootShell.goTo(context, AppTab.lab),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.separated(
                itemCount: blocks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _BlockRow(block: blocks[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.block});

  final MinedBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(block.id),
      background: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: theme.colorScheme.onError),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        context.read<MiningController>().deleteBlock(block.id!);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Bloc supprimé · -${formatXmr(block.reward)}')),
          );
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.view_in_ar,
                      size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _date.format(block.minedAt),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    '+${formatXmr(block.reward)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              HashText(block.hash, maxLength: 24),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _Meta('Difficulté', '${block.difficulty}'),
                  _Meta('Nonce', _int.format(block.nonce)),
                  _Meta('Essais', _int.format(block.attempts)),
                  _Meta('Durée',
                      block.durationMs < 1000
                          ? '${block.durationMs} ms'
                          : formatDuration(
                              Duration(milliseconds: block.durationMs))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodySmall,
        children: [
          TextSpan(
            text: '$label : ',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
