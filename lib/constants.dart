/// Constantes globales de Monero Academy.
library;

/// Récompense virtuelle créditée pour chaque bloc trouvé (en XMR).
const double kBlockReward = 0.6;

/// Score minimal (en %) pour réussir un quiz.
const int kPassScore = 70;

/// Difficulté minimale du minage (nombre de zéros en tête du hash).
const int kMinDifficulty = 1;

/// Difficulté maximale. Passer à 5 si la difficulté 6 est trop lente.
const int kMaxDifficulty = 6;

/// Difficulté sélectionnée par défaut.
const int kDefaultDifficulty = 4;

/// Hash utilisé comme « bloc précédent » pour le tout premier bloc.
final String kGenesisHash = '0' * 64;

/// Texte affiché sur le bandeau pédagogique.
const String kVirtualNotice =
    'XMR virtuels, sans valeur réelle. Simulation pédagogique.';
