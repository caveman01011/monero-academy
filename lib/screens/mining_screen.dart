import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../constants.dart';
import '../controllers/mining_controller.dart';
import '../controllers/progress_controller.dart';
import '../models/mined_block.dart';
import '../widgets/hash_text.dart';
import '../widgets/stat_tile.dart';
import '../widgets/virtual_banner.dart';
import '../widgets/xmr_amount.dart';

final _int = NumberFormat.decimalPattern('fr_FR');

String formatDuration(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Écran 4 : laboratoire de minage simulé.
class MiningScreen extends StatelessWidget {
  const MiningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Laboratoire de minage')),
      body: progress.labUnlocked
          ? const _LabView()
          : _LockedLab(remaining: progress.remainingQuizzes),
    );
  }
}

class _LockedLab extends StatelessWidget {
  const _LockedLab({required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              child: Icon(Icons.lock, size: 48, color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 24),
            Text(
              'Laboratoire verrouillé',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Terminez les quiz pour débloquer le laboratoire',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              remaining == 1 ? '1 quiz restant' : '$remaining quiz restants',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.menu_book),
              label: const Text('Aller aux leçons'),
              onPressed: () => RootShell.goTo(context, AppTab.lessons),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabView extends StatefulWidget {
  const _LabView();

  @override
  State<_LabView> createState() => _LabViewState();
}

class _LabViewState extends State<_LabView> with WidgetsBindingObserver {
  late final MiningController _mining;

  @override
  void initState() {
    super.initState();
    _mining = context.read<MiningController>();
    _mining.lastFound.addListener(_onBlockFound);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mining.lastFound.removeListener(_onBlockFound);
    _mining.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pas de calcul quand l'app passe en arrière-plan.
    if (state == AppLifecycleState.paused) _mining.stop();
  }

  void _onBlockFound() {
    final MinedBlock? block = _mining.lastFound.value;
    if (block == null || !mounted || RootShell.currentTab.value != AppTab.lab) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1500),
          content: Row(
            children: [
              const Icon(Icons.celebration, color: Color(0xFFFF6600)),
              const SizedBox(width: 12),
              Text('Bloc trouvé ! +${formatXmr(block.reward)}'),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final mining = context.watch<MiningController>();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const VirtualBanner(),
        const SizedBox(height: 12),
        // Difficulté
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Difficulté', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      '${mining.difficulty} zéro(s)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: mining.difficulty.toDouble(),
                  min: kMinDifficulty.toDouble(),
                  max: kMaxDifficulty.toDouble(),
                  divisions: kMaxDifficulty - kMinDifficulty,
                  label: '${mining.difficulty}',
                  onChanged: mining.isMining
                      ? null
                      : (v) => mining.setDifficulty(v.round()),
                ),
                Text(
                  'Essais attendus : 16^${mining.difficulty} = '
                  '${_int.format(mining.expectedAttempts)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Démarrer'),
                onPressed: mining.isMining ? null : mining.start,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.stop),
                label: const Text('Arrêter'),
                onPressed: mining.isMining ? mining.stop : null,
              ),
            ),
          ],
        ),
        if (mining.isMining) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          children: [
            StatTile(
              icon: Icons.tag,
              value: _int.format(mining.attempts),
              label: 'Essais',
            ),
            StatTile(
              icon: Icons.speed,
              value: _int.format(mining.hashrate.round()),
              label: 'H/s',
            ),
            StatTile(
              icon: Icons.timer_outlined,
              value: formatDuration(mining.elapsed),
              label: 'Durée',
            ),
            StatTile(
              icon: Icons.view_in_ar,
              value: '${mining.sessionBlocks}',
              label: 'Blocs (session)',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dernier hash', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                mining.lastHash.isEmpty
                    ? Text(
                        'Lancez le minage pour voir les hashs défiler.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : HashText(mining.lastHash),
                const SizedBox(height: 12),
                Text(
                  'Objectif : un hash qui commence par '
                  '${'0' * mining.difficulty}',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Text('Solde', style: theme.textTheme.labelLarge),
                    const Spacer(),
                    XmrAmount(
                      mining.balance,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        color: theme.colorScheme.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Text(
                      'Et dans le vrai Monero ?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Monero utilise l\'algorithme RandomX, pas SHA-256. RandomX '
                  'est conçu pour les processeurs ordinaires et la difficulté '
                  'du réseau s\'ajuste pour produire un bloc toutes les 2 '
                  'minutes environ. Ce laboratoire ne mine aucune vraie '
                  'cryptomonnaie.',
                  style: TextStyle(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
