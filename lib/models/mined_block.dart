/// Un bloc trouvé par la simulation de minage.
class MinedBlock {
  const MinedBlock({
    this.id,
    required this.minedAt,
    required this.difficulty,
    required this.nonce,
    required this.hash,
    required this.attempts,
    required this.durationMs,
    required this.reward,
  });

  factory MinedBlock.fromMap(Map<String, Object?> map) => MinedBlock(
        id: map['id'] as int?,
        minedAt: DateTime.parse(map['mined_at'] as String),
        difficulty: map['difficulty'] as int,
        nonce: map['nonce'] as int,
        hash: map['hash'] as String,
        attempts: map['attempts'] as int,
        durationMs: map['duration_ms'] as int,
        reward: (map['reward'] as num).toDouble(),
      );

  final int? id;
  final DateTime minedAt;
  final int difficulty;
  final int nonce;
  final String hash;
  final int attempts;
  final int durationMs;
  final double reward;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'mined_at': minedAt.toIso8601String(),
        'difficulty': difficulty,
        'nonce': nonce,
        'hash': hash,
        'attempts': attempts,
        'duration_ms': durationMs,
        'reward': reward,
      };
}
