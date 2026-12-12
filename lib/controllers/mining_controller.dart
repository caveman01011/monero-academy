import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../constants.dart';
import '../data/app_database.dart';
import '../mining/mining_worker.dart';
import '../models/mined_block.dart';

/// Minage en cours, statistiques, historique des blocs et solde.
class MiningController extends ChangeNotifier {
  MiningController(this._db);

  final AppDatabase _db;

  Isolate? _isolate;
  ReceivePort? _port;
  StreamSubscription<dynamic>? _sub;

  bool isMining = false;
  int difficulty = kDefaultDifficulty;
  int attempts = 0;
  int elapsedMs = 0;
  int _activeMs = 0;
  String lastHash = '';
  int sessionBlocks = 0;

  /// Historique, du plus récent au plus ancien.
  List<MinedBlock> blocks = [];

  /// Incrémenté à chaque bloc trouvé, pour que l'écran affiche une notification.
  final ValueNotifier<MinedBlock?> lastFound = ValueNotifier(null);

  double get balance => blocks.fold(0.0, (s, b) => s + b.reward);

  double get hashrate => _activeMs == 0 ? 0 : attempts / (_activeMs / 1000);

  Duration get elapsed => Duration(milliseconds: elapsedMs);

  /// Nombre d'essais attendus en moyenne pour la difficulté choisie.
  int get expectedAttempts => 1 << (4 * difficulty);

  /// Hash du dernier bloc enregistré, ou hash « genèse ».
  String get _previousHash => blocks.isEmpty ? kGenesisHash : blocks.first.hash;

  Future<void> load() async {
    blocks = await _db.blocks();
    notifyListeners();
  }

  void setDifficulty(int value) {
    if (isMining) return;
    difficulty = value.clamp(kMinDifficulty, kMaxDifficulty);
    notifyListeners();
  }

  Future<void> start() async {
    if (isMining) return;
    isMining = true;
    attempts = 0;
    elapsedMs = 0;
    _activeMs = 0;
    sessionBlocks = 0;
    lastHash = '';
    notifyListeners();

    final port = ReceivePort();
    _port = port;
    _sub = port.listen(_onMessage);
    _isolate = await Isolate.spawn(
      miningWorker,
      [port.sendPort, difficulty, _previousHash],
    );
    // L'utilisateur a pu appuyer sur Arrêter pendant le démarrage.
    if (!isMining) _killIsolate();
  }

  void stop() {
    if (!isMining) return;
    _killIsolate();
    isMining = false;
    notifyListeners();
  }

  void _killIsolate() {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _sub?.cancel();
    _sub = null;
    _port?.close();
    _port = null;
  }

  Future<void> _onMessage(dynamic message) async {
    if (!isMining || message is! Map) return;
    switch (message['type']) {
      case 'stats':
        attempts = message['attempts'] as int;
        elapsedMs = message['ms'] as int;
        _activeMs = message['activeMs'] as int;
        lastHash = message['hash'] as String;
        notifyListeners();
      case 'block':
        final block = MinedBlock(
          minedAt: DateTime.now(),
          difficulty: difficulty,
          nonce: message['nonce'] as int,
          hash: message['hash'] as String,
          attempts: message['attempts'] as int,
          durationMs: message['ms'] as int,
          reward: kBlockReward,
        );
        attempts = message['totalAttempts'] as int;
        elapsedMs = message['totalMs'] as int;
        _activeMs = message['activeMs'] as int;
        lastHash = block.hash;
        sessionBlocks++;
        await _db.insertBlock(block);
        blocks = await _db.blocks();
        lastFound.value = blocks.first;
        notifyListeners();
    }
  }

  Future<void> deleteBlock(int id) async {
    await _db.deleteBlock(id);
    await load();
  }

  Future<void> clearHistory() async {
    stop();
    await _db.clearBlocks();
    await load();
  }

  /// Appelé après une réinitialisation globale (la base est déjà vidée).
  Future<void> afterReset() async {
    stop();
    sessionBlocks = 0;
    attempts = 0;
    elapsedMs = 0;
    lastHash = '';
    await load();
  }

  @override
  void dispose() {
    _killIsolate();
    lastFound.dispose();
    super.dispose();
  }
}
