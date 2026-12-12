import 'dart:convert';
import 'dart:io' show sleep;
import 'dart:isolate';

import 'package:crypto/crypto.dart';

/// Boucle de minage SHA-256 exécutée dans un Isolate.
///
/// [args] : `[SendPort port, int difficulty, String previousHash]`.
/// Envoie des messages `stats` environ toutes les 200 ms, et un message
/// `block` à chaque hash commençant par `difficulty` zéros.
///
/// Aux faibles difficultés, un bloc peut être trouvé en quelques
/// microsecondes : on impose une pause pour garder au moins
/// [minBlockInterval] entre deux blocs. Le hashrate est calculé sur le
/// temps de calcul réel (`activeMs`), sans les pauses.
const minBlockInterval = Duration(milliseconds: 600);

void miningWorker(List<Object> args) {
  final port = args[0] as SendPort;
  final difficulty = args[1] as int;
  var previousHash = args[2] as String;
  final target = '0' * difficulty;
  final total = Stopwatch()..start();
  final block = Stopwatch()..start();
  final active = Stopwatch()..start();
  var attempts = 0, blockAttempts = 0, nonce = 0, lastSent = 0;

  while (true) {
    final hash = sha256
        .convert(utf8.encode('$previousHash|$difficulty|$nonce'))
        .toString();
    attempts++;
    blockAttempts++;
    if (hash.startsWith(target)) {
      port.send({
        'type': 'block',
        'nonce': nonce,
        'hash': hash,
        'attempts': blockAttempts,
        'ms': block.elapsedMilliseconds,
        'totalAttempts': attempts,
        'totalMs': total.elapsedMilliseconds,
        'activeMs': active.elapsedMilliseconds,
      });
      final wait = minBlockInterval - block.elapsed;
      if (wait > Duration.zero) {
        active.stop();
        sleep(wait);
        active.start();
      }
      previousHash = hash;
      nonce = 0;
      blockAttempts = 0;
      block.reset();
      continue;
    }
    nonce++;
    if (total.elapsedMilliseconds - lastSent >= 200) {
      lastSent = total.elapsedMilliseconds;
      port.send({
        'type': 'stats',
        'attempts': attempts,
        'ms': lastSent,
        'activeMs': active.elapsedMilliseconds,
        'hash': hash,
      });
    }
  }
}
