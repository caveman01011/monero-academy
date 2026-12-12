import '../models/lesson.dart';

/// Contenu pédagogique inséré dans SQLite au premier lancement.
///
/// 8 leçons, 4 questions chacune. Les ids de questions sont calculés
/// à partir de l'id de la leçon pour rester stables.
const List<Lesson> seedLessons = [
  Lesson(
    id: 1,
    position: 1,
    title: 'Introduction à Monero',
    content: '''Monero (XMR) est une cryptomonnaie lancée en avril 2014. Son objectif principal est la confidentialité : par défaut, personne ne peut savoir qui envoie de l'argent, à qui, ni quel montant.

Avec Bitcoin, toutes les transactions sont publiques. N'importe qui peut suivre le parcours des pièces d'une adresse à l'autre. Monero masque ces informations grâce à plusieurs techniques cryptographiques que nous verrons plus loin.

Une autre propriété importante est la fongibilité : chaque XMR vaut exactement un autre XMR. Comme l'historique des pièces est caché, aucune pièce ne peut être « marquée » ou refusée à cause de son passé.

Monero est un projet open source et communautaire. Il n'y a pas d'entreprise derrière : des développeurs du monde entier contribuent au code.

À retenir :
• Monero = confidentialité par défaut.
• Les pièces sont fongibles.
• Le projet est libre et décentralisé.''',
  ),
  Lesson(
    id: 2,
    position: 2,
    title: 'Blockchain et blocs',
    content: '''Une blockchain est un registre partagé par tous les participants du réseau. Elle est composée de blocs, rangés les uns à la suite des autres.

Chaque bloc contient un ensemble de transactions, une date, et surtout le hash du bloc précédent. C'est ce lien qui forme une « chaîne » : modifier un ancien bloc changerait son hash, et casserait tous les liens qui suivent.

Le registre n'est pas stocké à un seul endroit. Des milliers de nœuds en gardent une copie et vérifient chaque nouveau bloc. Pour tricher, il faudrait convaincre la majorité du réseau, ce qui est extrêmement coûteux.

Sur Monero, un nouveau bloc est ajouté environ toutes les 2 minutes.

À retenir :
• Un bloc = des transactions + le hash du bloc précédent.
• La chaîne rend l'historique très difficile à falsifier.
• Monero produit un bloc environ toutes les 2 minutes.''',
  ),
  Lesson(
    id: 3,
    position: 3,
    title: 'Fonctions de hachage',
    content: '''Une fonction de hachage transforme n'importe quelle donnée (un mot, un fichier, un bloc) en une empreinte de taille fixe, appelée hash.

Exemple avec SHA-256 : le mot « monero » donne toujours la même suite de 64 caractères hexadécimaux. Si on change une seule lettre, le résultat est complètement différent. C'est l'effet avalanche.

Une bonne fonction de hachage cryptographique est :
• déterministe : même entrée, même sortie ;
• rapide à calculer ;
• à sens unique : impossible de retrouver l'entrée à partir du hash ;
• résistante aux collisions : très difficile de trouver deux entrées avec le même hash.

Les blockchains utilisent le hachage pour relier les blocs et pour la preuve de travail. Le laboratoire de cette application utilise SHA-256, qui produit 256 bits, soit 64 caractères en hexadécimal.

À retenir :
• Un hash est une empreinte de taille fixe.
• Un petit changement d'entrée change tout le hash.
• On ne peut pas « inverser » un hash.''',
  ),
  Lesson(
    id: 4,
    position: 4,
    title: 'Preuve de travail et difficulté',
    content: '''Pour ajouter un bloc, un mineur doit résoudre une énigme : trouver un nombre, appelé nonce, tel que le hash du bloc soit inférieur à une cible. En pratique, cela revient souvent à chercher un hash qui commence par un certain nombre de zéros.

Comme un hash est imprévisible, la seule méthode est d'essayer des nonces les uns après les autres. C'est la preuve de travail (Proof of Work) : trouver la solution demande beaucoup de calculs, mais la vérifier est instantané.

La difficulté fixe le nombre de zéros demandés. Chaque zéro hexadécimal supplémentaire multiplie par 16 le nombre d'essais attendus : 16 pour 1 zéro, 256 pour 2, 65 536 pour 4.

Le réseau ajuste la difficulté automatiquement pour garder un rythme d'un bloc toutes les 2 minutes, même si de nouveaux mineurs arrivent.

Le hashrate mesure la vitesse d'un mineur, en hashs par seconde (H/s).

À retenir :
• Miner = essayer des nonces jusqu'à trouver un hash valide.
• +1 zéro de difficulté = 16 fois plus d'essais.
• Le hashrate se mesure en H/s.''',
  ),
  Lesson(
    id: 5,
    position: 5,
    title: 'Récompenses de bloc',
    content: '''Le mineur qui trouve un bloc reçoit une récompense en XMR nouvellement créés, plus les frais des transactions incluses dans le bloc.

Au début, la récompense de Monero était élevée, puis elle a diminué progressivement. Depuis 2022, Monero est entré dans sa phase d'émission de queue (tail emission) : chaque bloc rapporte au minimum 0,6 XMR, pour toujours.

Cette émission continue garantit que les mineurs seront toujours payés pour sécuriser le réseau, même quand les frais de transaction sont faibles. L'inflation reste très basse, et elle diminue en pourcentage chaque année.

C'est pour cela que le laboratoire de l'application crédite 0,6 XMR virtuel par bloc trouvé.

À retenir :
• Récompense = nouveaux XMR + frais de transaction.
• Émission de queue : 0,6 XMR par bloc, sans fin.
• Elle assure la sécurité du réseau à long terme.''',
  ),
  Lesson(
    id: 6,
    position: 6,
    title: 'Confidentialité : signatures de cercle',
    content: '''Quand vous envoyez des XMR, votre transaction est signée avec une signature de cercle (ring signature). Votre vraie sortie est mélangée avec d'autres sorties prises au hasard dans la blockchain, appelées leurres (decoys).

Un observateur voit un groupe de 16 signataires possibles, mais ne peut pas savoir lequel a réellement dépensé les fonds. L'expéditeur est donc caché dans la foule.

Pour empêcher de dépenser deux fois les mêmes pièces, chaque sortie dépensée produit une « key image » unique. Le réseau refuse toute transaction qui réutilise une key image déjà vue, sans pour autant savoir à qui elle appartient.

Les montants sont eux aussi cachés grâce à RingCT (Ring Confidential Transactions) : le réseau peut vérifier que les entrées égalent les sorties sans voir les montants.

À retenir :
• Signature de cercle = l'expéditeur caché parmi 16 membres.
• La key image empêche la double dépense.
• RingCT cache les montants.''',
  ),
  Lesson(
    id: 7,
    position: 7,
    title: 'Confidentialité : adresses furtives',
    content: '''Une adresse Monero publique peut être partagée sans risque, car elle n'apparaît jamais directement dans la blockchain.

Pour chaque paiement, l'expéditeur crée une adresse unique à usage unique, appelée adresse furtive (stealth address). Seul le destinataire, grâce à sa clé privée de lecture (view key), peut reconnaître que ce paiement lui est destiné.

Ainsi, même si vous recevez cent paiements sur la même adresse publique, personne ne peut les relier entre eux sur la blockchain. Le destinataire est caché.

Un portefeuille Monero possède deux paires de clés : la clé de lecture (pour voir les paiements reçus) et la clé de dépense (pour envoyer des fonds). On peut partager sa clé de lecture avec un comptable sans lui donner le droit de dépenser.

À retenir :
• Adresse furtive = adresse unique pour chaque paiement.
• Elle cache le destinataire.
• Clé de lecture pour voir, clé de dépense pour envoyer.''',
  ),
  Lesson(
    id: 8,
    position: 8,
    title: 'RandomX et minage réel',
    content: '''Le vrai Monero n'utilise pas SHA-256 mais RandomX, un algorithme de preuve de travail adopté en novembre 2019.

RandomX exécute de petits programmes aléatoires qui sollicitent le processeur et la mémoire. Il est conçu pour être efficace sur les processeurs ordinaires (CPU) et pour limiter l'avantage des puces spécialisées (ASIC). L'idée est que n'importe qui, avec un ordinateur normal, puisse participer au minage et que celui-ci reste décentralisé.

Pour miner réellement, il faut un logiciel comme le nœud Monero ou XMRig, un portefeuille, et souvent rejoindre une « pool » qui partage les récompenses entre plusieurs mineurs. Il faut aussi tenir compte de la consommation électrique.

Le laboratoire de cette application ne mine rien de réel : il illustre seulement le principe de la preuve de travail avec SHA-256, et les XMR obtenus sont virtuels.

À retenir :
• Monero utilise RandomX, pas SHA-256.
• RandomX favorise les CPU ordinaires.
• Le laboratoire est une simulation pédagogique.''',
  ),
];

/// Questions brutes : (leçon, énoncé, choix, index de la bonne réponse).
const List<(int, String, List<String>, int)> _rawQuestions = [
  // 1. Introduction
  (1, 'Quelle est la priorité principale de Monero ?',
      ['La vitesse', 'La confidentialité', 'Les contrats intelligents', 'Le stockage de fichiers'], 1),
  (1, 'En quelle année Monero a-t-il été lancé ?', ['2009', '2011', '2014', '2020'], 2),
  (1, 'Que signifie « fongible » ?',
      ['Chaque pièce vaut exactement une autre pièce', 'Les pièces peuvent être détruites', 'Le nombre de pièces est fixe', 'Les pièces sont numérotées'], 0),
  (1, 'Quel est le symbole de Monero ?', ['BTC', 'MNR', 'XMR', 'ETH'], 2),
  // 2. Blockchain
  (2, 'Que contient chaque bloc, en plus des transactions ?',
      ['Le hash du bloc précédent', 'Le mot de passe du mineur', 'L\'adresse IP des utilisateurs', 'Rien d\'autre'], 0),
  (2, 'Pourquoi est-il difficile de modifier un ancien bloc ?',
      ['Il est chiffré par un mot de passe', 'Son hash changerait et casserait les liens suivants', 'Il est supprimé après 2 minutes', 'Seul l\'auteur peut le lire'], 1),
  (2, 'Environ tous les combien un bloc Monero est-il produit ?', ['10 secondes', '2 minutes', '10 minutes', '1 heure'], 1),
  (2, 'Où est stockée la blockchain ?',
      ['Sur un serveur central', 'Chez une banque', 'Sur des milliers de nœuds', 'Uniquement chez les mineurs'], 2),
  // 3. Hachage
  (3, 'Combien de caractères hexadécimaux produit SHA-256 ?', ['32', '64', '128', '256'], 1),
  (3, 'Que se passe-t-il si on change une seule lettre de l\'entrée ?',
      ['Le hash ne change pas', 'Seul le dernier caractère change', 'Le hash change complètement', 'Le hash devient plus court'], 2),
  (3, 'Peut-on retrouver l\'entrée à partir d\'un hash ?',
      ['Oui, facilement', 'Non, c\'est une fonction à sens unique', 'Oui, avec la clé de lecture', 'Seulement pour les mots courts'], 1),
  (3, 'Une fonction de hachage est déterministe. Cela veut dire :',
      ['Elle donne un résultat aléatoire', 'La même entrée donne toujours le même hash', 'Elle est lente', 'Elle chiffre les données'], 1),
  // 4. Preuve de travail
  (4, 'Comment s\'appelle le nombre que le mineur fait varier ?', ['Le hash', 'Le nonce', 'La key image', 'Le bloc'], 1),
  (4, 'Ajouter un zéro hexadécimal à la difficulté multiplie les essais attendus par :', ['2', '10', '16', '64'], 2),
  (4, 'Combien d\'essais attendus pour une difficulté de 2 zéros ?', ['16', '32', '256', '4 096'], 2),
  (4, 'En quelle unité mesure-t-on le hashrate ?', ['En XMR', 'En H/s', 'En Mo', 'En blocs/jour'], 1),
  // 5. Récompenses
  (5, 'Combien rapporte au minimum un bloc Monero depuis 2022 ?', ['0,6 XMR', '6 XMR', '50 XMR', '0 XMR'], 0),
  (5, 'Comment s\'appelle cette émission continue ?',
      ['Halving', 'Émission de queue', 'Airdrop', 'Staking'], 1),
  (5, 'Que reçoit le mineur en plus des nouveaux XMR ?',
      ['Rien', 'Les frais des transactions', 'Une clé de dépense', 'Un nouveau portefeuille'], 1),
  (5, 'À quoi sert l\'émission de queue ?',
      ['À payer les mineurs pour toujours et sécuriser le réseau', 'À supprimer des XMR', 'À rendre le minage plus rapide', 'À cacher les montants'], 0),
  // 6. Signatures de cercle
  (6, 'Que cache une signature de cercle ?', ['Le montant', 'L\'expéditeur', 'Le destinataire', 'La date'], 1),
  (6, 'Comment s\'appellent les sorties mélangées avec la vraie ?', ['Les leurres', 'Les nonces', 'Les blocs', 'Les pools'], 0),
  (6, 'Quel élément empêche la double dépense ?', ['L\'adresse furtive', 'La key image', 'Le hashrate', 'La difficulté'], 1),
  (6, 'Quelle technologie cache les montants ?', ['SHA-256', 'RandomX', 'RingCT', 'XMRig'], 2),
  // 7. Adresses furtives
  (7, 'Que cache une adresse furtive ?', ['L\'expéditeur', 'Le destinataire', 'Le mineur', 'Le bloc'], 1),
  (7, 'Quelle clé permet de voir les paiements reçus ?',
      ['La clé de dépense', 'La clé de lecture', 'La key image', 'Le nonce'], 1),
  (7, 'Combien de fois une adresse furtive est-elle utilisée ?', ['Une seule fois', 'Deux fois', 'Sans limite', 'Une fois par jour'], 0),
  (7, 'Peut-on partager son adresse publique Monero sans risque ?',
      ['Non, jamais', 'Oui, elle n\'apparaît pas dans la blockchain', 'Seulement avec sa banque', 'Seulement en hexadécimal'], 1),
  // 8. RandomX
  (8, 'Quel algorithme le vrai Monero utilise-t-il ?', ['SHA-256', 'Scrypt', 'RandomX', 'Ethash'], 2),
  (8, 'Sur quel matériel RandomX est-il le plus efficace ?',
      ['Les ASIC', 'Les processeurs ordinaires (CPU)', 'Les disques durs', 'Les cartes SIM'], 1),
  (8, 'Qu\'est-ce qu\'une pool de minage ?',
      ['Un groupe de mineurs qui partagent les récompenses', 'Un type de portefeuille', 'Une signature', 'Un bloc vide'], 0),
  (8, 'Les XMR gagnés dans le laboratoire de l\'application sont :',
      ['Réels et échangeables', 'Virtuels et sans valeur', 'Envoyés sur un portefeuille', 'Convertis en euros'], 1),
];

/// Questions prêtes à être insérées.
final List<QuizQuestion> seedQuestions = [
  for (final (i, q) in _rawQuestions.indexed)
    QuizQuestion(
      id: i + 1,
      lessonId: q.$1,
      prompt: q.$2,
      choices: q.$3,
      correctIndex: q.$4,
    ),
];
