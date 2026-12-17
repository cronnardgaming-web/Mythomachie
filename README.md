# Jeu de cartes mythologique (prototype)

Jeu de cartes jouable dans le navigateur, mélange de Hearthstone et de Hero Realms :
4 factions (Égyptiens, Hindous, Nordiques, Grecs), un marché commun et des créatures sur le plateau.

## Mettre le jeu en ligne avec GitHub Pages

1. Créez un dépôt **public** (par exemple `mythomachie`).
2. Déposez-y les fichiers `index.html`, `README.md`, `supabase.sql`, `supabase-phase4.sql` et `supabase-admin.sql` (« Add file », puis « Upload files »).
3. Dans « Settings », puis « Pages », choisissez « Deploy from a branch », la branche `main` et le dossier `/ (root)`.
4. Après une ou deux minutes, le jeu est en ligne à `https://VOTRE-PSEUDO.github.io/NOM-DU-DEPOT/`.

## Partager vos cartes et vos réglages avec les joueurs

Sans fichier `config.json`, le site utilise les 120 cartes d’origine.

1. Ouvrez le jeu (sur Claude ou sur votre site), puis « Administration », onglet « Sauvegarde ».
2. Cliquez sur « Télécharger config.json ». Le fichier contient vos cartes, vos règles, vos factions et vos images.
3. Déposez `config.json` dans le dépôt, à côté de `index.html`. S’il existe déjà, remplacez-le.
4. Les joueurs reçoivent la nouvelle version à leur prochaine visite.

Refaites ces étapes après chaque série de modifications.

## Ce qui fonctionne sur le site

- Partie contre l’ordinateur.
- Partie à deux sur le même écran.
- Administration (dans votre navigateur ; publiez avec `config.json`).

- Partie en ligne entre amis (« Jouer en ligne »), sans compte, grâce à Supabase.

## Jeu en ligne (Supabase)

Le jeu est relié au projet Supabase dont l’adresse et la clé publique sont écrites dans `index.html`.
Le fichier `supabase.sql` crée la table qui sauvegarde les parties : il suffit de l’exécuter une fois
dans Supabase (SQL Editor, puis Run). La connexion anonyme doit être activée
(Authentication, puis Sign In / Providers, puis « Allow anonymous sign-ins »).

## Collection, decks et boutique (phase 4)

Le fichier `supabase-phase4.sql` crée les tables et fonctions de la collection : profil, or, encre,
cartes possédées, decks, paquets, quête du jour. Exécutez-le une fois dans Supabase (SQL Editor, puis Run),
après `supabase.sql`.

Pour gérer l’économie depuis le jeu (prix des paquets, or gagné, chances, encre), ouvrez
« Administration », onglet « Serveur », et suivez les instructions pour vous déclarer administrateur.
Après avoir ajouté des cartes ou changé leur rareté, cliquez sur « Envoyer le catalogue ».

## Accès à l’administration

Exécutez `supabase-admin.sql` une fois dans Supabase. Ensuite, seul l’administrateur déclaré dans la table
`admins` voit le bouton « Administration ». Les autres joueurs utilisent toujours les cartes officielles
de `config.json`. Pour ajouter ou retirer un administrateur, modifiez la table `admins` dans Supabase
(Table Editor).

## Images en haute définition

Exécutez `supabase-images.sql` une fois dans Supabase, après `supabase-admin.sql`. Il crée le dossier public
« images », où seul l’administrateur peut envoyer des fichiers. Les images ajoutées depuis l’administration
du site (cartes et portraits des héros) y sont stockées en deux versions : haute définition pour la grande vue,
légère pour les parties. `config.json` ne contient alors que leurs adresses.

## Statistiques, pseudos et trophées

Exécutez `supabase-stats.sql` une fois dans Supabase, après `supabase-admin.sql`. Il ajoute le pseudo des joueurs,
la présence (qui est en ligne, sur quel écran), l’historique des parties et les statistiques. Les joueurs
retrouvent leurs chiffres et leurs trophées dans « Mon profil » ; l’administrateur dispose de l’onglet
« Statistiques » de l’administration (joueurs, héros, duels, cartes).

## Statistiques complètes (les deux camps)

`supabase-stats-duels.sql` (à exécuter après `supabase-stats.sql`) enregistre chaque partie avec ses deux camps :
joueur et ordinateur, hôte et invité en ligne, ou deux camps locaux pour une partie sur un même écran.
Il y a donc toujours autant de victoires que de défaites. Ce script remet l’historique des parties à zéro.

## Paquets par faction

`supabase-boosters.sql` (à exécuter après `supabase-phase4.sql`) ajoute la faction au catalogue du serveur et permet
d’acheter, en plus du paquet classique, un paquet par faction (même prix, mêmes chances). Après avoir ajouté des cartes
ou changé leur faction, renvoyez le catalogue depuis l’administration (onglet Serveur).

## Modifier l’or et l’encre d’un joueur

`supabase-admin-joueurs.sql` permet à l’administrateur de corriger l’or et l’encre d’un joueur depuis l’onglet
« Statistiques » de l’administration (bouton « Modifier » dans la liste des joueurs).

## 2 contre 2

`supabase-2v2.sql` (après les autres scripts) : les parties en 2 contre 2 sont enregistrées (ticket, durée minimale,
statistiques vérifiées) et rapportent de l’or comme une partie classique. Trois quêtes du jour propres au mode,
et des statistiques dédiées (page du mode et profil). Ces parties comptent aussi dans les statistiques générales
et les trophées, mais pas dans les quêtes du jour classiques, la saison ou le classement.

## 2 contre 2 en ligne (étape 1 : salons)

`supabase-2v2-ligne.sql` (après `supabase-2v2-suite.sql` et `supabase-correctif-2v2.sql`) : salons privés (code),
recherche de partie (regroupement jusqu’à 4 joueurs), choix des places, lancement par l’hôte (les places libres
deviennent des bots après 15 secondes), un ticket par joueur humain, Elo propre au 2 contre 2 (cotes figées au
lancement, aucune cote contre des bots seuls) et classement du 2 contre 2. Étape 2 (partie en temps réel, dans
index.html) : l’hôte fait tourner la partie et les bots, chaque joueur voit la partie depuis sa place et envoie ses
actions en ordres numérotés (refusés hors de son tour), un joueur silencieux 20 secondes est remplacé par l’ordinateur,
et chaque joueur humain enregistre sa partie avec son propre ticket (or, quêtes, statistiques, bonus, cote).

## Minuteur de tour et abandons

`supabase-abandons.sql` (après `supabase-2v2-ligne-suite.sql`) : présence des joueurs pendant la partie, abandons
(bouton, déconnexion de plus de 60 secondes, 2 tours expirés de suite), réclamation de la victoire quand l’adversaire
est parti, perte de cote d’au moins 15 points pour un abandon, forfait en 2 contre 2 quand toute une équipe humaine est
partie, perte divisée par deux pour un joueur dont l’allié est parti, clôture des parties abandonnées par tous.
Le minuteur (90 secondes par tour) ne s’applique qu’aux parties en ligne comptant au moins 2 joueurs humains ;
ses réglages sont dans l’administration, onglet Règles.

## Joueurs en ligne

`supabase-joueurs-en-ligne.sql` : nombre de joueurs actifs ces 2 dernières minutes, affiché sur l’accueil.

## 2 contre 2 en ligne (étape 3)

`supabase-2v2-ligne-suite.sql` (après `supabase-2v2-ligne.sql`) : invitation d’un ami dans un salon (bannière chez
l’ami invité, entre amis seulement) et reprise du rôle d’hôte quand l’hôte quitte la partie (le joueur humain suivant
reprend la partie, l’ordinateur joue la place de l’ancien hôte). Le classement du 2 contre 2 est un onglet de la page
Classement. Rappel : la cote du 2 contre 2 ne change que face à au moins un joueur humain adverse.

## Correctif du 2 contre 2

`supabase-correctif-2v2.sql` (à exécuter avec `supabase-2v2.sql`) : la table des tickets de partie n’acceptait que
les modes « ia », « duo » et « enligne » ; sans ce correctif, les parties de 2 contre 2 ne sont pas comptées.

## 2 contre 2 (suite)

`supabase-2v2-suite.sql` (après `supabase-2v2.sql`) : victoire bonus du jour (la première victoire en 2 contre 2
de la journée rapporte un bonus, 30 or par défaut, réglable avec la clé « bonus_victoire_2v2 ») et deux trophées
propres au mode : « Frères d’armes » (victoires) et « Indestructibles » (victoires sans chute).

## Règles de blocage des parties

`supabase-reglages-blocage.sql` : durée minimale d’une partie 75 secondes, 60 parties par heure au maximum.

## Recyclage des exemplaires en trop

`supabase-recyclage-surplus.sql` (après `supabase-variantes.sql`) : le bouton « Tout recycler » de la collection
transforme en encre, en une seule fois, tous les exemplaires au-delà du maximum utile d’un deck (mêmes règles que le
recyclage carte par carte). Sans ce script, le bouton fonctionne quand même, exemplaire par exemplaire.

## Correctif des cadeaux automatiques

`supabase-correctif-cadeaux-auto.sql` (après `supabase-cadeaux-auto.sql`) : les parties de 2 contre 2 comptent
désormais pour les paliers. Après l’exécution, cliquez sur « Envoyer maintenant aux joueurs ayant déjà atteint ces
paliers » pour servir ceux qui les avaient atteints grâce au 2 contre 2.

## Cadeaux automatiques

`supabase-cadeaux-auto.sql` (après `supabase-social.sql`) : onglet « Cadeaux automatiques » de l’administration.
Dès qu’un joueur atteint un nombre de parties (contre l’ordinateur ou en ligne), il reçoit automatiquement un
message avec cadeau dans sa boîte aux lettres, une seule fois par palier. {pseudo} et {parties} sont remplacés
dans le titre et le texte. Un bouton sert les joueurs qui avaient déjà atteint un palier avant sa création.

## Saison à venir

`supabase-saison-a-venir.sql` (après `supabase-saisons.sql`) : une saison active dont la date de début n’est pas
encore arrivée apparaît sur l’accueil (« Ouverture le … ») et sa page se visite en aperçu (travaux fermés, récompenses).
Les illustrations des travaux s’ajoutent dans l’onglet Saisons et restent dans config.json.

## Correctif des fonctions de statistiques

`supabase-correctif-fonctions-stats.sql` (après `supabase-simulations.sql`) : si les statistiques affichent
« Could not choose the best candidate function », ce script supprime les anciennes versions des fonctions.

## Parties simulées

`supabase-simulations.sql` (à exécuter après les autres scripts) : les fichiers de simulations s’importent depuis la
vue d’ensemble des statistiques (« Importer un fichier de simulations »). Elles sont comptées à part, incluses par
défaut dans les statistiques des héros et des cartes (case « Inclure les parties simulées »), et ne comptent jamais
pour les joueurs (quêtes, trophées, saison, classement). Un bouton permet de toutes les effacer.

## Amis, boîte aux lettres et nouveautés

`supabase-social.sql` (à exécuter après les autres scripts) : amis (recherche de pseudo, adversaires récents,
demandes, présence en ligne), défis entre amis (la partie compte pour le classement), boîte aux lettres (messages
de l’équipe avec cadeaux : or, encre, carte, paquet, illustration ; envoi à un joueur, une sélection ou tous),
notes de mise à jour (onglet « Notes de mise à jour » de l’administration, bouton « Nouveautés » de l’accueil).

## Correctif des quêtes remplacées

`supabase-correctif-quetes.sql` (à exécuter après `supabase-recompenses.sql`) : une quête du jour obtenue en
remplacement ne compte que les parties jouées après le remplacement (les 3 quêtes du jour comptent dès minuit).

## Classement Elo

`supabase-classement.sql` (à exécuter après les autres scripts) : chaque partie en ligne (avec un code ou par la
« Partie classée ») met à jour la cote Elo des deux joueurs (1 200 au départ, K = 40 sur les 20 premières parties,
puis 20). L’invité confirme le résultat ; en cas de désaccord, les points sont annulés et l’onglet Surveillance
le signale. La « Partie classée » associe automatiquement deux joueurs de niveau proche.

## Fiche joueur (administration)

`supabase-fiche-joueur.sql` (à exécuter après les autres scripts) : depuis la liste des joueurs, le bouton « Fiche »
ouvre le profil complet d’un joueur (statistiques, dernières parties, collection, illustrations) et permet de modifier
son or et son encre, de lui ajouter ou retirer des cartes, et de lui offrir ou retirer une illustration alternative.

## Saisons

`supabase-saisons.sql` (à exécuter après `supabase-alertes-detaillees.sql`) : saisons de 12 travaux (deux ouverts par
semaine), quêtes de saison calculées par le serveur depuis l’ouverture de leur travail, 4 paliers de récompenses
(or, encre, carte, paquet, illustration, titre), cartes de saison absentes des paquets et non fabricables jusqu’à la
fin de la saison. Chaque partie enregistre aussi les combos, équipements, cartes bannies, palier de Dévotion et PV
de fin de partie. Les saisons se créent dans l’administration (onglet Saisons), puis « Envoyer la saison au serveur ».

## Alertes détaillées

`supabase-alertes-detaillees.sql` (à exécuter après tous les autres scripts) : chaque alerte liée à une partie
note le numéro de ticket et la cause exacte du blocage (champ hors limites, carte absente du catalogue, durée…).
Les parties acceptées ou refusées restent les mêmes ; seules les informations des alertes sont plus précises.

## Correctif des statistiques

`supabase-correctif-stats.sql` (à exécuter après `supabase-recompenses.sql`) : une carte absente du catalogue du
serveur (ajoutée dans l’administration sans « Envoyer le catalogue ») ne fait plus refuser la partie ni déclencher
d’alerte ; elle est simplement ignorée dans les statistiques. L’administration signale les cartes manquantes.

## Quêtes du jour et trophées

`supabase-recompenses.sql` (à exécuter après `supabase-variantes.sql`) met en place :
- 3 quêtes du jour par joueur (15 or chacune, une quête remplaçable par jour), calculées par le serveur ;
- des trophées à 4 rangs (bronze, argent, or, platine), dont 4 trophées de panthéon, avec des récompenses
  en or ou en paquets offerts, réclamables une seule fois ;
- une réserve de paquets offerts, qui s’ouvrent gratuitement dans la boutique.

## Illustrations alternatives, cartes promotionnelles et boosters spéciaux

`supabase-variantes.sql` (à exécuter après `supabase-surveillance.sql`) ajoute :
- les **illustrations alternatives** : créées dans la fiche d’une carte (onglet Cartes), elles ne changent que
  l’apparence ; les joueurs les débloquent une fois pour toutes (un doublon est converti en encre) et choisissent
  celle qu’ils affichent dans leur collection ;
- les **cartes promotionnelles** (case dans la fiche d’une carte) : absentes du booster principal et des boosters de
  panthéon, elles ne se fabriquent pas et ne se recyclent pas ;
- les **boosters spéciaux** (écran Boosters) : leur contenu est choisi carte par carte et illustration par
  illustration.

Après chaque changement : onglet Serveur, « Envoyer le catalogue », puis exporter config.json.

## Surveillance des comportements suspects

`supabase-surveillance.sql` (à exécuter après `supabase-securite.sql`) enregistre chaque tentative refusée par le
serveur (récompense sans partie, statistiques impossibles, quête non terminée, deck illégal…) et calcule les
comportements inhabituels (taux de victoire anormal, parties très nombreuses ou très courtes, arrangements possibles
entre deux joueurs). Tout est consultable dans l’onglet « Surveillance » de l’administration.

## Sécurité, niveau 1 (anti-triche)

`supabase-securite.sql` (à exécuter en dernier) fait du serveur le seul juge de l’économie :
chaque partie reçoit un ticket du serveur ; la récompense et les statistiques ne sont acceptées qu’une fois
par ticket, après une durée minimale (2 minutes par défaut, réglage `duree_min_partie` de la table `economie`),
et avec des valeurs plausibles. La quête du jour est calculée par le serveur. Les decks sont vérifiés (cartes
possédées, limites d’exemplaires, 30 cartes au plus). En ligne, l’hôte vérifie le deck de l’invité auprès du
serveur, et l’invité refuse une partie dont les cartes diffèrent des cartes officielles.

## Sécurité

Le dépôt est public : n’y mettez jamais de mot de passe ni la clé « service_role » de Supabase.

## Langues (français / anglais)
Le joueur choisit sa langue dans les Réglages (« Langue / Language ») ; par défaut, le jeu suit la langue du navigateur.
L’interface est traduite dans le code. Le contenu (noms des cartes, divinités, pouvoirs, saisons, boosters, illustrations) se traduit dans **Admin › Le jeu › Traductions** : chaque texte français a un champ anglais, avec une proposition à accepter ou corriger. Les traductions partent dans config.json : exportez-le pour les publier. Un texte sans traduction reste affiché en français.
Messages de la boîte aux lettres, notes de mise à jour et cadeaux automatiques : chacun a une « Version anglaise (facultative) » dans l’admin. Exécutez une fois **supabase-langues.sql** (après supabase-social.sql et supabase-cadeaux-auto.sql) pour l’activer.
En ligne, le journal de partie circule en français et chaque joueur le lit dans sa langue : un joueur anglophone peut affronter un joueur francophone.

## Soutenir le jeu (PayPal)
Dans **Admin › Finances › Soutenir le jeu**, collez le lien de votre bouton de don PayPal (https://www.paypal.biz/…, https://paypal.me/… ou https://www.paypal.com/donate/?hosted_button_id=…), puis exportez config.json. Un bouton « Soutenir le jeu » apparaît sur l’accueil et dans les crédits ; il ouvre PayPal dans un nouvel onglet. Seuls les liens PayPal en https sont acceptés. Lien vide : le bouton est masqué.

## Bêta test
Pendant la bêta, l’accueil affiche un bandeau « Bêta test » et un tampon « Bêta » sur le logo. **Admin › Publication › Bêta test** : modifier le texte (et sa version anglaise) ou décocher la mention à la sortie de la bêta, puis exporter config.json.

## Cartes de saison (correctif)
Exécutez **supabase-correctif-cartes-saison.sql** : il rétablit l’interdiction de fabriquer ou de tirer en paquet une carte de saison avant la fin de la saison (protection effacée si supabase-variantes.sql ou supabase-boosters.sql a été relancé après supabase-saisons.sql). Puis, dans l’admin : Cartes › « Envoyer le catalogue ». À relancer si vous ré-exécutez un jour l’un de ces deux anciens scripts.

## Saison : travaux enchaînés
Exécutez **supabase-saison-travaux-enchaines.sql** (après supabase-saisons.sql) : un travail ne se débloque qu’une fois le précédent accompli (et sa date d’ouverture passée), et ses quêtes ne comptent que les parties jouées depuis ce déblocage. Les parties de 2 contre 2 comptent désormais pour les quêtes de saison.

## Cadeaux automatiques sous condition, registre des achats
- Exécutez **supabase-cadeaux-conditions.sql** : dans Admin › Économie et récompenses › Cadeaux automatiques, un palier peut dépendre d’un nombre de parties jouées entre deux dates (ex. 100 parties pendant la bêta) ou d’un nombre de travaux accomplis dans une saison (ex. les 12 travaux d’Héraclès). Le message et son cadeau (une carte promotionnelle par exemple) partent dès que la condition est remplie.
- Exécutez **supabase-achats.sql** : Admin › Finances › Achats et soutiens, registre des sommes reçues (brut, frais PayPal, net), totaux par mois, export CSV pour la comptabilité. Le lien de soutien PayPal ajoute le pseudo et le début de l’identifiant du joueur à l’objet de la transaction.

## Jouer entre joueurs
Exécuter `supabase-jouer-entre-joueurs.sql` une fois (SQL Editor, puis Run), après `supabase-abandons.sql`. Il peut être relancé sans risque.
- Accueil : le bouton « Jouer » cherche un adversaire de votre niveau. Au bout de 10 secondes sans adversaire, « Jouer contre l’ordinateur » est mis en avant.
- Pendant une partie contre l’ordinateur lancée depuis la recherche, le joueur reste disponible. Si quelqu’un le cherche, une bannière lui propose (pendant son tour, 30 secondes pour répondre) de mettre sa partie en pause pour jouer. La partie en pause se reprend depuis l’accueil pendant 6 heures.
- Débutants (moins de 5 parties) : « Jouer » lance une partie contre l’ordinateur ; la recherche reste proposée en lien.
- Or : réglable dans Admin › Économie (victoire et défaite contre l’ordinateur, contre un joueur, bonus de la première victoire du jour contre un joueur, hors plafond). Valeurs par défaut : 6 / 2 contre l’ordinateur, 15 / 5 contre un joueur, bonus de 30. Vos réglages existants sont conservés.
- Toutes les parties comptent toujours pour le classement et les quêtes.

## Cartes à venir (date de sortie)
Exécuter `supabase-cartes-a-venir.sql` une fois (SQL Editor, puis Run), après `supabase-correctif-cartes-saison.sql`. Il peut être relancé sans risque.
- Admin › Cartes › fiche d’une carte › Boosters : champ « Date de sortie ». Avant cette date, la carte n’existe pas pour les joueurs : absente de la collection, de l’éditeur de decks, des paquets, de la fabrication et des decks de l’ordinateur. Elle apparaît d’elle-même le jour venu.
- Dans la liste de l’admin, ces cartes portent la mention « à venir ». Vous pouvez quand même les choisir comme cadeau.
- Après avoir mis une date : « Envoyer le catalogue », puis exporter config.json sur GitHub.
- Différence avec une carte de saison : la carte de saison est visible dans la collection, mais absente des paquets jusqu’à la fin de la saison.

## Statistiques 1 contre 1 du profil
Exécuter `supabase-stats-1v1.sql` une fois (SQL Editor, puis Run), après `supabase-stats.sql`. Il peut être relancé sans risque.
Le profil affiche une section « 1 contre 1 » entre « Statistiques » et « 2 contre 2 » : parties, victoires, victoires contre l’ordinateur et contre un joueur, meilleure série, et résultats par héros.

## Retour dans une partie en ligne
Exécuter `supabase-retour-partie.sql` une fois (SQL Editor, puis Run), après `supabase.sql`. Il peut être relancé sans risque.
Après une déconnexion, tant que la partie en ligne est en cours et a été jouée il y a moins de 6 heures, l’accueil affiche un grand bandeau « Votre partie vous attend ! » avec un bouton pour y revenir (l’hôte reprend la partie, l’invité la rejoint).

## Nouveaux effets de cartes
Dans la fiche d’une carte, 4 nouveaux effets sont disponibles dans chaque bloc d’effet : Défausse, Recyclage, Prophétie et Résurgence. Ils sont pris en compte dans le calcul du budget. Rien à faire dans Supabase.

## Fin de partie par abandon
Exécuter `supabase-fin-partie-abandon.sql` une fois (SQL Editor, puis Run), après `supabase-abandons.sql` et `supabase-retour-partie.sql`. Il peut être relancé sans risque.
- Dès qu’un résultat est enregistré (victoire réclamée après un départ, abandon, fin normale), la partie en ligne est close : plus de bouton « Revenir dans la partie », ni pour le gagnant ni pour le perdant, et l’hôte ne peut plus la reprendre.
- Le joueur déclaré perdant pendant son absence voit à son retour un avis « Partie perdue pendant votre absence », avec la cote perdue. S’il est encore sur l’écran de jeu, la partie s’arrête avec le message de défaite.

## Délai de retour à 45 secondes et tours comptés par manche
Exécuter `supabase-delai-et-tours.sql` une fois (SQL Editor, puis Run), après `supabase-fin-partie-abandon.sql`. Il peut être relancé sans risque.
- Le serveur accorde 45 secondes pour revenir dans une partie classée. Dans l’admin (Règles › minuteur), le champ « Délai pour revenir après une déconnexion » doit indiquer la même valeur : 45.
- En 1 contre 1, un tour = les deux joueurs ont joué le leur (comme en 2 contre 2). Les nouvelles parties sont enregistrées avec ce décompte. Pensez à diviser par 2 le nombre de tours des quêtes « Gagner en moins de N tours ».

## Classement par saison
Exécuter `supabase-classement-saison.sql` une fois (SQL Editor, puis Run), après `supabase-classement.sql` et `supabase-saisons.sql`. Il peut être relancé sans risque.
- À la fin de chaque saison, les joueurs classés en 1 contre 1 qui ont terminé au moins une partie classée pendant la saison reçoivent de l’or par la boîte aux lettres : 1er 200, 2e 100, 3e 50, 4e à 10e 25, 11e à 100e 10. Puis toutes les cotes (1 contre 1 et 2 contre 2) repartent à 1200.
- La clôture se fait toute seule à la première visite d’un joueur après la fin de la saison. Les saisons déjà terminées avant l’installation sont closes sans récompense.
- Pour changer les gains : voir la ligne d’exemple en bas du script (réglage « gains_classement »).

## Invitations à jouer
Exécuter `supabase-invitations.sql` une fois (SQL Editor, puis Run), après `supabase-jouer-entre-joueurs.sql`. Il peut être relancé sans risque.
Tout joueur connecté, sur l’accueil, dans les menus ou en partie contre l’ordinateur, est disponible : quand quelqu’un cherche un adversaire et que personne d’autre ne cherche, il reçoit « X veut vous affronter ! » (« Jouer ! » ou « Non merci »). Il cesse d’être disponible dès que l’onglet du jeu n’est plus affiché.

## Avatar du podium en 2 contre 2

Exécutez `supabase-heros-classement-2v2.sql` dans Supabase (SQL Editor), après `supabase-classement-saison.sql`. Le podium du 2 contre 2 affiche alors le dieu favori de chaque joueur, comme en 1 contre 1.

Dieu retenu, dans les deux modes : le plus joué (panthéon et palier de dévotion). En cas d'égalité, c'est le meilleur taux de victoire avec ce dieu, puis le plus de dégâts infligés, puis le plus de cartes achetées. Aucun changement dans `index.html`.

## Animations : booster, pouvoir divin, récompenses

- **Ouverture de booster** : le sachet se déchire selon un tracé irrégulier, différent à chaque ouverture, parmi 4 types (bande en haut, coin arraché, biais, déchirure qui plonge). Bord de papier blanc, fibres, lueur et miettes de papier.
- **Pouvoir divin** : activation sur tout l'écran, pour les deux joueurs (flash, onde de choc, rayons, tremblement du plateau, bannière avec le portrait du dieu et le nom du pouvoir). En « animations réduites », pas de tremblement ni de rayons.
- **Gains de quêtes et cadeaux** : onde dorée et « +N or » au bouton, pièces (ou gouttes d'encre) qui volent jusqu'à la bourse.
- **Carte ou illustration gagnée** (saison, trophées, boîte aux lettres, cadeaux automatiques) : après « Réclamer », elle part du bouton, tournoie sur elle-même et se pose au milieu de l'écran, avec le halo de sa rareté.

Aucun script Supabase à exécuter pour ces animations.

## Traduction automatique en anglais

Tout ce qui est écrit en français dans l'admin est traduit automatiquement en anglais : cartes, divinités, pouvoirs, saisons, boosters, illustrations, indices, messages, notes de mise à jour, paliers de cadeaux automatiques, texte du don et de la bêta.

- **Quand** : quelques secondes après chaque enregistrement dans l'admin, juste avant l'export de config.json, et à l'envoi d'un message, d'une note ou des paliers (si le champ anglais est vide).
- **Service** : MyMemory, gratuit, sans clé. Le jeu envoie l'adresse e-mail du compte admin, ce qui porte le quota à environ 50 000 caractères par jour. Si le quota est atteint, l'admin l'indique et la suite est traduite plus tard (bouton « Traduire maintenant »).
- **Vérification** : la page Admin › Traductions marque « 🌐 Automatique » chaque traduction faite par la machine. Une traduction corrigée à la main n'est plus jamais écrasée. Les variables comme `{pseudo}` sont conservées.

Aucun script Supabase à exécuter.

## Admin › Animations (banc d'essai)

Une page de l'admin (menu « Le jeu » › Animations) pour déclencher chaque animation sans jouer :

- **Niveau des animations** sur l'appareil : complètes, réduites ou aucune (le même réglage que les joueurs).
- **Ouverture de booster** : choix du paquet (classique, panthéon, booster spécial), du tracé de déchirure et du contenu (tirage normal, avec une épique, une légendaire ou une illustration alternative).
- **Pouvoir divin** de chaque divinité, palier de dévotion compris.
- **Récompenses** : gain de quête, or et encre, paquet offert, carte gagnée, illustration gagnée, ou tout à la fois.
- **Partie de test** contre l'ordinateur : panthéons, divinité, pouvoir chargé, or, puissance, créatures déjà en jeu de chaque côté, cartes choisies dans la main. Elle n'est jamais enregistrée (ni or, ni quêtes, ni statistiques, ni classement). Un bandeau en haut de l'écran ramène à la page Animations.

Rien n'est envoyé au serveur. Aucun script Supabase à exécuter.

## Animations de combat et des menus

**En combat**
- **Écran VS** au lancement de chaque partie (contre l'ordinateur, à deux, en ligne, en 2 contre 2) : portraits des dieux, pseudos et cotes en ligne. La cote de l'invité est transmise à l'hôte au moment où il rejoint la partie.
- **Bannière de tour** avec le portrait du joueur dont c'est le tour et un reflet qui la balaie.
- **Morts aux couleurs du panthéon** : éclats de glace (Nordiques), sable qui s'effrite (Égyptiens), marbre qui se fissure et se brise (Grecs), pétales de lotus (Hindous).
- **Entrée selon la rareté** : une épique tombe avec un petit choc, une légendaire arrive dans une colonne de lumière et fait trembler le plateau.
- **Dégâts** : chiffres d'autant plus gros que le coup est fort (à partir de 3, 6 et 10), plateau qui tremble en proportion.
- **Tension** : sous 10 PV, le portrait bat comme un cœur, et les bords de l'écran rougissent pour votre propre héros.
- **Jauge de pouvoir à 70 % ou plus** : le médaillon crépite.
- **Achat au marché** : les pièces partent de la bourse vers la carte, puis la carte s'envole vers la défausse.
- **Coup fatal** : ralenti et zoom sur le coup, puis une scène de victoire (pluie de lumière, portrait triomphant) ou de défaite (écran qui se fissure, portrait qui s'éteint).

**Hors combat**
- **Cote après une partie classée** : le chiffre défile, le gain ou la perte apparaît, avec les places gagnées et « Top 10 ! » à l'entrée dans les dix premiers.
- **Travail de saison accompli** : sur l'accueil, la barre se remplit puis éclate.
- **Boîte aux lettres** : une enveloppe s'ouvre quand on lit un message avec un cadeau.
- **Accueil vivant** : braises aux couleurs de la saison (en animations complètes seulement).

Tout se teste dans Admin › Animations (rubriques « Combat » et « Menus »). Aucun script Supabase à exécuter.

## Bruitages des nouvelles animations

Admin › Bruitages contient 24 nouveaux emplacements, rangés par thème (voir « Admin réorganisée » plus bas) : écran VS, bannière de tour, morts par panthéon, entrées épique et légendaire, gros dégâts, battement de cœur, jauge qui crépite, coup fatal, pouvoir par panthéon, pièces, carte qui tournoie, enveloppe, travail de saison, cote qui monte ou baisse, top 10.

- Chaque emplacement donne une idée de son et une durée conseillée.
- Plusieurs fichiers par emplacement : le jeu en tire un au hasard à chaque fois.
- Emplacement vide : certains utilisent un son existant (indiqué sous l'emplacement, par exemple les morts par panthéon utilisent « Créature détruite »), les autres restent silencieux.
- Pour écouter chaque son avec son animation : Admin › Animations.

Après l'ajout des fichiers, exportez config.json. Aucun script Supabase à exécuter.

### Taille des bruitages

Jusqu'à 1 Mo par fichier (MP3, OGG, WAV ou M4A). Sur le site, chaque son est envoyé dans le stockage Supabase (dossier `sons/` du stockage `images`), et config.json ne garde que son adresse : le jeu reste léger à charger. Le stockage est celui des images, déjà créé par `supabase-images.sql`.

### Sons calés sur l'image

- **Écran VS, pose d'une créature épique ou légendaire** : le jeu repère le moment le plus fort du son (l'impact) et le fait tomber pile sur le « VS » qui s'abat, ou sur la carte qui touche le terrain. Sans son dédié, la pose joue le son « Jouer une carte » au moment du choc.
- **Victoire et défaite** : joués à l'apparition de l'écran de fin, plus au moment du coup fatal.
- **Vitesse par son** (Admin › Bruitages, réglage « Vit. ») : en dessous de 1, le son est plus lent, plus grave et plus long. La mort égyptienne est réglée à 0,6 par défaut.

## Musiques trop lourdes pour GitHub

Le site GitHub refuse les fichiers de plus de 25 Mo. Dans Admin › Musiques, le bouton « Envoyer un fichier » de chaque ligne envoie la musique dans le stockage Supabase (dossier `musiques/` du stockage `images`, jusqu'à 50 Mo) et remplit son adresse. Exportez ensuite config.json.

Pour un jeu en ligne, une musique de 3 à 5 Mo se charge bien plus vite : un MP3 à 128 kb/s pèse environ 1 Mo par minute.

## Enchaînement des animations (metteur en scène, étape 1)

Chaque action se joue maintenant comme une petite séquence, au lieu de tout lancer en même temps :

1. **La cause** : la carte jouée (montrée en grand si c'est l'adversaire), l'attaque, le pouvoir, l'achat.
2. **Les effets, au moment de l'impact** : or, puissance, soins, pioche, dégâts. Les chiffres de dégâts et de soins apparaissent quand le coup touche, pas avant.
3. **Les conséquences** : la créature tuée reste visible jusqu'au coup, puis meurt ; le coup fatal et l'écran de fin viennent après.

Chaque son part au moment exact de son image : il n'y a plus de file d'attente qui décale « Or » d'une demi-seconde après « Carte ».

L'ordinateur (1 contre 1 et 2 contre 2) attend la fin de la séquence en cours avant d'agir, au lieu de pauses fixes. Au changement de tour : défausse, puis bannière (la pioche se fait en bas de l'écran pendant ce temps), puis la bannière se lit avant la première action de l'ordinateur.

Un tour de l'ordinateur dure à peu près autant qu'avant (environ 11 secondes pour 5 cartes), mais les actions ne se chevauchent plus.

Aucun script Supabase, rien à exporter.

## Enchaînement des animations, étape 2

- **Réglage « Vitesse »** (Réglages › Animations, à côté du niveau) : Rapide, Normale (celle d'avant, par défaut), Cinématique. Le choix est gardé dans le navigateur du joueur. En Rapide, les grands moments gardent leur vitesse : écran VS, pouvoir divin, entrée épique et légendaire, coup fatal, écran de fin, ouverture de paquet, cartes gagnées.
- **Clic pour accélérer** : pendant une séquence (tour de l'ordinateur ou de l'adversaire, ou votre propre action), un clic sur le plateau l'accélère ×4 : les animations, les effets à venir, les sons programmés et l'attente de l'ordinateur.
- **Clics mis en file** : si vous jouez une carte, attaquez, achetez ou finissez votre tour pendant une séquence, l'action est gardée (jusqu'à 3), la séquence en cours s'accélère, puis vos actions se jouent l'une après l'autre.
- **En ligne (1 contre 1 et 2 contre 2)** : les états reçus de l'adversaire attendent la fin de la séquence en cours et se rejouent un par un. Si plusieurs actions arrivent dans le même état, elles sont rejouées l'une après l'autre (carte montrée, effets, attaque…). Au-delà de 3 états en attente, le jeu accélère pour rattraper le retard.

Tours de l'ordinateur mesurés (5 cartes) : environ 8 s en Rapide, 11 s en Normale, 14 s en Cinématique, 3 à 4 s en cliquant pour accélérer.

Aucun script Supabase, rien à exporter.

### Correctifs
- Le son de la bannière de tour part avec la bannière (il n'attend plus derrière les sons de défausse et de pioche).
- Une carte achetée ou défaussée n'apparaît sur la pile de défausse (image du dessus et nombre) qu'à l'arrivée de la carte qui vole.
- Le son d'ouverture de paquet part sans attendre le son du clic, et son point fort tombe à l'instant où le papier cède (fin de la tension, quand le haut du sachet s'arrache). Le moment fort est mesuré directement dans votre fichier son.

## Revue des animations (passe « nickel »)

**Menus**
- Gains d'or et d'encre : si la bourse n'est pas visible (page défilée, mobile), une bourse flottante apparaît en haut de l'écran, par-dessus tout, et reçoit les pièces et gouttes. Le compteur n'augmente qu'à l'arrivée des pièces et défile jusqu'au nouveau total.
- Cartes et illustrations gagnées : présentées après l'arrivée des pièces, plus en même temps.
- Boîte aux lettres : l'enveloppe ne s'ouvre que quand le joueur ouvre le message (elle ne réapparaissait plus par-dessus la carte gagnée) et s'efface quand on récupère le cadeau.
- Ouverture de paquet : le sachet tient dans l'écran sur mobile en paysage ; le bouton « Passer » est lisible sur le fond sombre.

**Combat : les nombres suivent les animations**
- PV des héros et des créatures : changent à l'impact du coup, plus au moment du clic.
- Or et puissance : montent quand les pièces arrivent ; un achat retire l'or quand les pièces partent.
- Deck : diminue carte par carte pendant la pioche.
- Défausse : une créature détruite n'y entre qu'à la fin de sa mort (comme les achats et la fin de tour).
- Jauge du pouvoir divin : se remplit au moment des morts.
- « Partie terminée » dans l'en-tête n'apparaît qu'avec l'écran de fin, plus pendant le coup fatal.

**Combat : cartes jouées**
- Vos créatures volent de la main jusqu'à leur place sur le plateau ; l'entrée épique ou légendaire se joue quand elles touchent le plateau.
- Vos sorts montent au-dessus de la main, s'illuminent et se dissipent ; l'or et la puissance partent de là.
- Créatures de l'adversaire : l'entrée épique ou légendaire (colonne de lumière) se joue quand la carte montrée en grand se pose, plus avant.


## Admin réorganisée

Le menu est rangé par métier :

| Groupe | Pages |
|---|---|
| Accueil | Tableau de bord |
| Contenu du jeu | Cartes, Héros et divinités, Panthéons, Règles |
| Économie et récompenses | **Économie** (nouvelle page : or, chances et prix des paquets, cartes offertes, encre), Boosters, Saisons, Cadeaux automatiques |
| Joueurs | Liste des joueurs, Boîte aux lettres, Surveillance |
| Statistiques | Vue d’ensemble, Par divinité, Par carte |
| Habillage | Animations, Musiques, Bruitages, Traductions |
| Communication | Notes de mise à jour, Bêta test |
| Finances | Soutenir le jeu, Achats et soutiens |
| Technique | Sauvegarde et publication (config.json), Serveur (catalogue, accès administrateur, tests) |

- **Économie** : sortie de la page Serveur, qui ne garde que le catalogue, l’accès administrateur et les tests.
- **Bruitages** : les sons sont rangés par thème (début de partie et tours, cartes et ressources, combat, morts, combos, pouvoirs divins, tension et fin de partie, paquets, menus et récompenses, classement), dans l’ordre des panthéons : égyptien, hindou, nordique, grec. Les groupes « nouvelles animations » ont disparu. Les sons déjà déposés ne bougent pas.
- **Boosters** : le titre de la page vient en premier, puis l’apparence des paquets, puis leur contenu.
- **Animations** : le réglage de vitesse est à côté du niveau.
- **Tableau de bord** : raccourcis dans l’ordre du menu, avec l’économie.
- **Titres** : sur chaque page, le titre est plus grand que les sections, et les sections plus grandes que les sous-sections.
- **Correctifs** : la page Cadeaux automatiques ne bloque plus le navigateur quand le serveur ne renvoie aucun palier ; les braises dorées de l’accueil ne restent plus affichées par-dessus l’administration.

## Sorties programmées : saison, panthéon et cartes à venir

Exécuter `supabase-sorties.sql` une fois dans Supabase (SQL Editor, puis Run), après tous les autres scripts. Il peut être relancé sans risque et reprend `supabase-cartes-a-venir.sql`. Ensuite : Technique › Serveur › « Envoyer le catalogue », puis exporter config.json.

**Saisons**
- Une saison envoyée au serveur reste invisible pour les joueurs jusqu'à sa **date d'annonce** (nouveau champ), ou jusqu'à son ouverture si ce champ est vide. L'annonce (« Prochaine saison ») ne s'affiche que s'il n'y a pas de saison en cours.
- Nombre d'étapes libre : « Ajouter une étape », « Supprimer cette étape ».
- **Vocabulaire de la saison** : « travail / travaux / accompli », « monde / mondes / exploré »…, en français et en anglais, utilisé sur la page Saison et l'accueil.
- Modèle **« L'Exploration des Neuf Mondes »** : 9 mondes (Midgard → Asgard), panthéon nordique, début le 28 décembre 2026, 27 quêtes et 4 paliers à ajuster.
- Enchaînement : sous les dates, l'admin indique si la saison commence bien le lendemain de la fin de la précédente (ou s'il y a un trou ou un chevauchement).
- Page Saison : « fin le … » affiche désormais le dernier jour de la saison (avant : le lendemain).

**Panthéon à venir**
- Admin › Panthéons : **date de sortie** par panthéon. Avant cette date, rien n'est visible pour les joueurs : choix du panthéon (2 contre 2, « au hasard »), paquet en boutique, collection, filtres, aide du jeu, statistiques. Ses cartes ne sortent ni des paquets ni de la fabrication (le catalogue envoyé au serveur leur donne la date du panthéon).
- « Ajouter un panthéon » le crée directement « à venir » (dans 5 mois). Vous configurez tout : nom, couleur, symbole, divinités (Admin › Héros et divinités), cartes, versions de dévotion, apparence du paquet, **style de mort** (sable, lotus, glace, marbre ou classique), sons (mort, combo et pouvoir du panthéon apparaissent dans Bruitages).
- **« Tester ce panthéon »** : partie de test contre l'ordinateur avec le panthéon, même à venir. Rien n'est enregistré.

**Tableau de bord**
- **Sorties programmées** : calendrier des annonces, ouvertures de saison, sorties de panthéon et de cartes.
- **Aperçu « comme un joueur »** : choisissez une date, et le jeu s'affiche tel qu'un joueur le verra ce jour-là (cartes, panthéons, boutique, collection, page Saison). Un bandeau permet d'en sortir. Les achats et les parties pendant l'aperçu restent réels.

**Côté serveur** : les cartes à venir (et celles d'un panthéon à venir) ne sortent plus des paquets ni des boosters spéciaux, et ne se fabriquent pas ; le paquet d'un panthéon à venir est refusé.

## Symboles pour tous les effets et glossaire en combat

Les cartes n'affichent plus de phrases : chaque effet a un symbole et un nom, suivi de sa valeur.

| Symbole | Nom | Effet |
|---|---|---|
| pièce | Or | +X or |
| épée | Puissance | +X puissance |
| cœur | Soin | +X PV au héros |
| cartes | Pioche | piochez X cartes |
| trait de feu | **Courroux** | X dégâts à une créature adverse au hasard |
| explosion | **Cataclysme** | X dégâts à chaque créature adverse |
| double chevron | **Renfort** | vos créatures gagnent +A/+V |
| portail | **Invocation** | X jetons (nom du jeton à côté) |
| cercle barré | Bannir | bannissez X cartes |
| carte barrée | **Malédiction** | l'adversaire défausse X cartes |
| flèches circulaires | Recyclage | piochez X puis défaussez X |
| œil | Prophétie | vos X prochains achats vont sur le deck |
| carte qui remonte | Résurgence | X cartes de la défausse sur le deck |
| enclume | **Équipement** | +X/+X à la créature équipée |

- **Glossaire** : une case « Glossaire » sous le journal (sur mobile : le bouton 📖 dans la barre du haut) ouvre la liste de tous les symboles : ressources, effets, déclencheurs (Conjuration, Écho, Combo, Sacrifice) et capacités. Échap ou « Fermer » le referme. Le même glossaire est dans l'aide du jeu.
- Au survol d'un symbole, une bulle rappelle son nom et son effet ; au survol du nom d'un jeton, ses caractéristiques.
- Le journal, l'atelier de deck et les bulles d'aide gardent le texte complet.
- Morts des créatures (surtout la mort grecque en marbre) : la copie animée garde exactement la taille de la créature sur le plateau, même quand elle est rétrécie (mobile, plateau plein). Avant, elle reprenait la taille standard et débordait.

## Équipements et indicateurs de gains
- Quand un équipement est posé, l’attaque et les PV de la créature changent **ensemble**, au moment où l’équipement la touche.
- Le gain de PV d’un équipement (ou d’un renfort +X/+X) n’est plus affiché comme un soin : un seul indicateur doré « +3/+3 ».
- Indicateurs flottants mis en file par cible : jamais deux nombres l’un sur l’autre ; ils se suivent (≈0,3 s d’écart, accéléré par le clic) et s’empilent.
- Héros : quand dégâts et soin arrivent dans le même enchaînement, chacun a son indicateur au moment de son effet, au lieu d’un seul total.

## Parrainage
Script : `supabase-parrainage.sql` (après supabase-social.sql, supabase-classement.sql et supabase-surveillance.sql ; relançable).
- Chaque joueur a un code (Profil → Parrainage) avec boutons Copier le code / Copier le lien d’invitation (`…?parrain=CODE` ouvre directement « Créer un compte » avec le code rempli).
- Le code se saisit à l’inscription ou dans le profil, dans les 72 h après la création du compte, une seule fois.
- Filleul validé quand il a terminé 5 parties contre l’ordinateur et 1 partie classée 1v1 (toute partie en ligne qui compte pour le classement, avec un code ou par recherche d’adversaire). Vérifié automatiquement par le serveur à chaque partie.
- Récompense du parrain dans sa boîte aux lettres : 1er et multiples de 5 → 1 booster classique ; autres pairs → 25 or ; autres impairs → 10 encres ; 50e → un booster de chaque sorte (classique + chaque panthéon sorti). Maximum 50 filleuls validés, ensuite le code est refusé.
- Aucune restriction entre parrain et filleul qui jouent ensemble. Alerte « Parrainage suspect » dans la Surveillance quand plus de 3 comptes créés le même jour utilisent le même parrain.
- Admin → Joueurs → Parrainage : tous les parrains, leurs filleuls, leur progression et les récompenses versées.

## Musique, signalements, contact et modération
Script : `supabase-moderation.sql` (après supabase-social.sql et supabase-securite.sql ; relançable).
- Accueil : bouton pour couper/rallumer la musique, bouton 🐞 « Signaler un bug » et 💬 « Me contacter » (aussi dans Réglages → Aide, et 🐞 dans la barre de partie).
- Un signalement de bug joint automatiquement : écran, taille de fenêtre, navigateur, partie en cours (mode, tour, héros, 15 dernières actions du journal) et les dernières erreurs du jeu. Limite : 10 messages par 24 h et par joueur.
- Admin → Joueurs → Signalements : filtres, contexte, « Répondre » (la réponse arrive dans la boîte aux lettres du joueur), marquer lu / traité.
- Fiche joueur → Sanctions : bannir 1 / 7 / 30 jours ou définitivement avec un motif, lever le bannissement, voir ses adresses IP (et les autres comptes qui les utilisent), bloquer une adresse, supprimer définitivement le compte (confirmation par le pseudo, option « bloquer aussi ses adresses IP »).
- Admin → Joueurs → Sanctions : liste des bannis en cours et des adresses bloquées, débloquer, bloquer une adresse à la main.
- Effet d’un bannissement : Supabase refuse la connexion (auth.users.banned_until), ses sessions sont fermées, aucune partie ne peut être ouverte avec lui ; à l’ouverture du jeu il voit « Compte suspendu » (date, motif) et peut contester par message.
- Adresse bloquée : impossible de créer un profil ou de lancer une partie depuis cette adresse. Les adresses IP sont gardées 12 mois au plus. Un administrateur ne peut être ni banni, ni supprimé, ni bloqué par adresse.

## Informations légales
- Pages Mentions légales, Confidentialité, Conditions d’utilisation et Conditions de vente, ouvertes en fenêtre depuis : l’accueil (lien « Mentions légales »), les Réglages, l’écran de connexion/inscription (« En créant un compte, vous acceptez… ») et la boutique / la fenêtre d’achat.
- Les champs d’identité se remplissent dans Admin → Communication → Informations légales (nom commercial, statut, responsable, SIRET, adresse, e-mail, mention TVA, région Supabase, date de mise à jour). Tant qu’un champ manque, il apparaît surligné « [… à compléter] » dans les pages, et les offres payantes ne peuvent pas être activées. Exporter config.json pour publier.

## Boutique payante (PayPal)
Fichiers : `supabase-boutique-payante.sql` et `supabase/functions/paypal/index.ts`.
- Offres en euros : packs d’or (toujours réservés aux 18 ans et plus : le joueur coche « J’ai 18 ans ou plus » à son premier achat d’or), packs d’encre, illustrations alternatives. 7 offres de départ créées **inactives** (or 100/500/1 200/2 600 à 0,99/4,49/9,99/19,99 € ; encre 400/1 000/2 000 à 2,99/6,99/12,99 €).
- Avant chaque achat : case « J’accepte les CGV… je reconnais perdre mon droit de rétractation » (article L221-28 13° du Code de la consommation). Puis boutons PayPal (compte PayPal ou carte).
- Le crédit est fait **uniquement par la fonction Supabase** après encaissement chez PayPal : montant vérifié, une seule fois par commande (double clic, page rechargée sans risque), commande d’un autre compte refusée, joueur banni refusé. Montant différent : rien n’est crédité et une alerte « Paiement incohérent » apparaît dans la Surveillance.
- Chaque vente est inscrite automatiquement dans Finances → Achats et soutiens (montant, frais PayPal, n° de transaction). Remboursement fait dans PayPal → le contenu est retiré au joueur et une ligne « remboursement » est ajoutée (si le webhook est réglé).
- Le joueur voit ses achats dans Profil → Mes achats. Admin → Finances → Boutique payante : Client ID PayPal, offres (prix, quantité, étiquette « -10 % », ordre, active), nouvelle offre (illustration, or, encre), dernières commandes.

### Mise en place, dans l’ordre
1. **Supabase, SQL Editor** : exécuter `supabase-boutique-payante.sql`.
2. **PayPal Developer** (developer.paypal.com, connecté avec votre compte PayPal professionnel) → Apps & Credentials → onglet **Sandbox** → Create App (« Mythomachie », type Merchant). Copier le **Client ID** et le **Secret**.
3. **Supabase → Edge Functions → Secrets** : ajouter `PAYPAL_CLIENT_ID` (le Client ID), `PAYPAL_SECRET` (le Secret), `PAYPAL_ENV` = `sandbox`.
4. **Supabase → Edge Functions → Deploy a new function → Via Editor** : nom `paypal`, coller tout le contenu de `supabase/functions/paypal/index.ts`, **décocher « Enforce JWT verification »** (Verify JWT), puis Deploy. (Ou en ligne de commande : `supabase functions deploy paypal --no-verify-jwt`.)
5. **Jeu → Admin → Finances → Boutique payante** : coller le Client ID Sandbox ; dans Communication → Informations légales, tout remplir ; activer les offres voulues ; exporter config.json et le publier sur GitHub.
6. **Tester** avec un compte acheteur de test (PayPal Developer → Sandbox accounts, « Personal ») : acheter un pack, vérifier l’or crédité, la ligne dans Achats et soutiens, et la commande dans Boutique payante.
7. **Remboursements automatiques (conseillé)** : PayPal Developer → votre app → Webhooks → Add Webhook, URL `https://<votre-projet>.supabase.co/functions/v1/paypal`, événements `Payment capture refunded` et `Payment capture reversed`. Copier le **Webhook ID** dans le secret `PAYPAL_WEBHOOK_ID`.
8. **Passage en réel** : onglet **Live** de PayPal Developer → créer l’app Live → remplacer `PAYPAL_CLIENT_ID`, `PAYPAL_SECRET` par les valeurs Live, `PAYPAL_ENV` = `live`, refaire le webhook en Live ; mettre le Client ID Live dans l’admin et republier config.json.

## Heure des dieux
Script : `supabase-heure-des-dieux.sql` (en dernier, relançable). Réglages dans Admin → Économie.
- Chaque jour, de 19 h à 22 h (heure de Paris, réglable), 3 parties valides commencées pendant la plage contre de vrais joueurs = 1 paquet classique offert, une fois par jour. Il apparaît dans la Boutique (Paquets offerts) et s’ouvre aussi depuis le bandeau de l’accueil.
- Partie valide : même règle que pour l’or et la cote (au moins 75 secondes, partie non annulée). Victoire, défaite et abandon (le sien ou celui de l’adversaire) comptent ; le même adversaire peut compter 3 fois. 1 contre 1 en ligne, ou 2 contre 2 avec au moins un humain dans chaque équipe (la partie compte alors pour chaque humain). Les parties contre l’ordinateur ne comptent pas. Une partie compte si elle **commence** pendant la plage (ouverture de la partie), même si elle se termine après.
- Le comptage est fait par le serveur à l’enregistrement de chaque partie (table `heure_dieux`) ; une erreur de comptage n’empêche jamais l’enregistrement d’une partie.
- Accueil : bandeau avec compte à rebours avant la plage, puis progression (1/3) et temps restant pendant la plage. Fin de partie : progression ou « booster offert ».
- Surveillance : alerte « Heure des dieux : parties très courtes » quand un booster est obtenu avec des parties toutes de moins de 2 minutes.
- Le script supprime le bonus « 1re victoire du jour contre un joueur » (réglage mis à 0, champ retiré de l’admin) et donne de l’encre à la 3e quête du jour (10 par défaut, réglage « Encre de la 3e quête du jour », 0 = de l’or comme les autres).

## Planning de l’administrateur
Script : `supabase-planning.sql` (relançable). Admin → Accueil → Planning, visible par les administrateurs seulement et enregistré dans Supabase (le même sur tous vos appareils).
- Ajouter une tâche (nom, échéance, catégorie ; Entrée pour valider), la renommer, changer sa date, sa catégorie ou ses notes directement dans la liste (enregistré en quittant le champ), la cocher quand elle est finie, la supprimer (🗑).
- Rangement automatique : En retard (rouge), Cette semaine (orange), Plus tard, Sans date, Terminées (repliées). Filtre par catégorie, barre d’avancement.
- Le menu affiche le nombre de tâches en retard, et le Tableau de bord rappelle les tâches en retard et celles de la semaine.
- 22 tâches de départ sont ajoutées à la première exécution (mise en ligne, boutique, légal, saison 2, panthéon japonais, saison 3…) : modifiez-les librement.
- **Sous-tâches** (script `supabase-planning-sous-taches.sql`, à exécuter après `supabase-planning.sql`, relançable) : « ＋ Sous-tâche » sur une tâche en fait une tâche principale. Chaque sous-tâche a sa date ; la tâche principale prend l’échéance de la prochaine sous-tâche à faire (affichée avec son nom) et se range selon elle. Une sous-tâche cochée reste dans sa tâche, barrée, et l’échéance passe à la suivante. Cocher la tâche principale propose de finir les sous-tâches restantes ; la supprimer supprime ses sous-tâches. Une tâche existante se rattache à une tâche principale (ou s’en détache) dans son panneau Notes (⋯). Le compteur « en retard » compte les sous-tâches et les tâches simples.

## Odyssées : combats contre les Fléaux (admin seulement)
Administration › Contenu du jeu › **Odyssées**, en six sections :
- **Combats** : lancer chacun des 9 Fléaux de l’histoire égyptienne (options : progression simulée, Héroïque ou Divin, allié contre Apophis). Rien n’est enregistré côté serveur.
- **Panthéons** : pour chaque panthéon, le héros des Odyssées, le deck de départ et le deck de marché personnel (15 cartes choisies, présent à chaque combat). Le marché d’un combat = ce deck personnel + 20 cartes tirées dans 3 autres panthéons (deux réglages), renouvelées à chaque combat. La sélection égyptienne fournie est une proposition.
- **Personnages** : chaque Fléau (portrait, PV, paliers avec Fureur, Maîtrises et seuil de PV, capacités Frappe/Ruse/Essor par palier, objectif, répliques) et les alliés du combat final.
- **Cartes** : toutes les cartes des Fléaux, modifiables (type, stats, mots-clés, symbole, effets, prix des dangers, image), avec ajout et suppression.
- **Décors** : lieu, heure, règle du lieu et image de fond du plateau pour chaque rencontre.
- **Simulation** : un joueur automatique affronte chaque Fléau (progression selon sa place dans l’histoire) et compare le taux de victoire au taux visé, avec la durée et la part des combats finis au dernier palier.

Paliers : le Fléau ne monte de palier que par ses Maîtrises (placées dans les premiers 75 % de son deck, réglable). En jeu, un panneau montre sa Fureur, ses Maîtrises, ses paliers et ses capacités en clair ; le récit de son tour s’affiche au-dessus du marché, et une ligne annonce ce qu’il fera au tour suivant.

Équilibrage (simulations) : combats de 30 à 40 tours, héros à 60 PV en Odyssée (réglable dans Panthéons), plateau du Fléau limité par palier (un sbire en trop est défaussé). Victoires simulées : 92 % au premier combat, puis 70 à 88 %, 62 % contre Apophis.

Tout est enregistré dans la configuration (clé `odyssees` de config.json) : exportez config.json pour publier. Un Fléau n’est copié dans la configuration qu’à sa première modification (bouton « Revenir aux valeurs proposées » pour l’annuler). Les cartes des Fléaux n’apparaissent ni dans la collection ni dans les decks. La « Malédiction » est une carte provisoire. Aucune étape Supabase.

## Correctifs du 9 décembre

- Le bandeau « Tour N » affiche le même numéro de tour que le plateau.
- Admin, Surveillance : le détail des alertes s’affiche de nouveau.
- Aucun autre changement : l’affichage est celui de la version précédente.
- Saison sur ordinateur : l’écran tient en hauteur, sans défilement.
  - Les récompenses « À gagner » sont rangées en 2 × 2.
  - Le texte d’explication est un peu plus petit.
  - Trois travaux sont visibles à la fois. Deux flèches dorées les font glisser un par un, et la position est gardée quand une quête est validée.
- Quêtes (quêtes du jour, travaux de saison, quêtes du 2 contre 2) : le texte n’est plus barré.
  - En cours : la quête est grisée.
  - Accomplie : le texte, le signe ✓ et la barre de progression passent en or.
- Titre du jeu : sur tous les écrans, « Le choc des panthéons » est centré sous « Mythomachie », avec un trait de chaque côté.
- Accueil :
  - le nombre de joueurs en ligne est dans le bloc Jouer ;
  - en haut à droite, les icônes passent sur la première ligne, avec la bourse et le pseudo juste en dessous.
- Collection :
  - reflets selon la rareté au survol ;
  - forge animée : la carte recyclée se dissout en encre, la carte fabriquée apparaît dans une colonne de lumière, et « Tout recycler » enchaîne les dissolutions à 0,5 s d’écart ;
  - les cartes glissent vers leur nouvelle place quand on trie ou filtre ;
  - les exemplaires en double s’affichent en éventail.
- Admin → Cartes :
  - en haut, le panneau « Équilibre des panthéons », mis à jour à chaque modification : nombre de cartes, créatures, sorts, équipements, budget, valeur et écart, avec un graphique par panthéon et un tableau détaillé ;
  - on peut exclure les cartes pas encore sorties, et choisir entre les cartes du marché et toutes les cartes ;
  - l’atelier : filtre par type, icône du type et écart de budget sur chaque ligne de la liste, liste qui reste visible pendant l’édition, carte précédente et suivante avec les flèches ‹ › ou Alt + ↑ / ↓.
- Plateau : chaque joueur a un bandeau qui regroupe le portrait, le nom, la jauge du pouvoir divin en segments, l’or et la puissance. Pour l’adversaire, la main, le deck et la défausse sont à droite du bandeau ; pour vous, les cartes jouées ce tour.
- Plateau : les cartes jouées pendant le tour s’affichent en mini-cartes dans le bandeau de chaque joueur, avec 5 emplacements. Au-delà, elles se chevauchent pour tenir. Au survol, une mini-carte s’agrandit. Une carte qui peut être sacrifiée a un petit bouton ⚱ dans son coin.
- Plateau, bandeaux des joueurs :
  - les cartes jouées par l’adversaire ont la priorité sur la place, avec 5 cartes visibles avant qu’elles se chevauchent ;
  - la main de l’adversaire est en éventail, pour prendre moins de place ;
  - la jauge en segments et la ligne « pouvoir : X / 10 » sont retirées, et l’anneau autour du portrait indique toujours la charge ;
  - il n’y a plus d’emplacements en pointillés ;
  - le nom de la divinité est aux couleurs de son panthéon, et le pseudo du joueur est en or.
- Plateau : les créatures ont un peu plus d’espace au-dessus d’elles. Une carte choisie, avec sa pastille d’attaque, ne sort plus du cadre.
- Dos des cartes : dans Admin → Règles, une nouvelle section « Dos des cartes » permet d’ajouter une image (format conseillé 630 × 880). Elle remplace le dos d’origine sur les decks, la main de l’adversaire, les cartes à révéler des paquets et les exemplaires en double de la collection. Pensez à exporter config.json.
- Admin → Règles : Ctrl+V (Cmd+V sur Mac) colle l’image copiée comme dos des cartes, n’importe où sur la page.
- Dos des cartes : l’image s’affiche aussi sur les cartes piochées pendant leur trajet du deck vers la main, pour vous comme pour l’adversaire, et sur les cartes à retourner à l’ouverture d’un booster.
- Notes de mise à jour (Admin → Communication) : section « Cartes modifiées (avant / après) ».
  - Le bouton « Ajouter une carte modifiée » prend l’« avant » dans la version en ligne (config.json publié) et l’« après » dans l’admin. Les deux sont figés dans la note.
  - Prix, attaque, PV, bonus et nombre d’attaques sont modifiables à la main.
  - La liste des changements affichés peut être écrite à la main : une ligne par changement, « + » en vert, « - » en rouge. Si elle reste vide, elle est calculée automatiquement.
  - Dans « Nouveautés », les joueurs voient la carte avant → après, les changements en couleur (vert = amélioration, rouge = affaiblissement), et un clic agrandit la carte.
  - À exécuter une fois dans Supabase : supabase-notes-cartes.sql.
- Équilibrage : le bonus de budget des légendaires passe de +0,75 à +1 (rare +0,25 et épique +0,5 ne changent pas). Ça ne change que l’indicateur d’équilibre de l’admin, pas les cartes.
- Dos des cartes : l’image est maintenant conservée après rechargement de la page et incluse dans l’export de config.json. Avant cette correction, elle était perdue au rechargement : il faut la coller à nouveau une fois.
- Booster cadeau (Admin → Boosters, case « Booster cadeau ») : jamais en vente. On y met 4 cartes ; il contient 1 carte, tirée au hasard parmi les 4 (chance égale), et s’ouvre comme un paquet normal. On l’offre par un message (Communication → Messages → Paquet → « Booster cadeau : … ») ; il apparaît alors dans « Paquets offerts » de la boutique. Script à exécuter une fois dans Supabase : supabase-booster-cadeau.sql.

## Saison 2 : saisons passées et combats dans les mondes

Script : `supabase-saison2.sql` (après supabase-saison-travaux-enchaines.sql et supabase-cadeaux-conditions.sql ; relançable).

- **Toutes les saisons** : sur la page Saison, le bouton « Toutes les saisons » ouvre la liste des saisons (la plus récente à gauche). Une saison terminée reste jouable : la progression est gardée et ses quêtes rapportent moitié moins (arrondi au-dessus). Ses paliers disparaissent de la page et ne donnent plus rien (ses cartes sont dans les boosters dès la fin de la saison). La date de fin est celle de la saison (début + durée).
- Les cadeaux automatiques « X travaux accomplis » ne comptent que les quêtes réclamées avant la fin de leur saison.
- **Combats dans les mondes** : nouveau type de quête de saison « Gagner dans un monde (contre l’ordinateur) », avec le choix du monde. Sur la page Saison, la quête affiche la règle du monde et un bouton « Combattre » : choix du deck et du niveau, puis partie contre l’ordinateur avec la règle du monde (rappelée dans la barre de la partie, l’écran VS et le journal). Le serveur garde le monde dans le ticket de la partie : seule une vraie partie dans ce monde valide la quête.
- Les 9 règles : Asgard (l’Ultime se charge après 6 créatures ennemies détruites), Midgard (chaque joueur commence son tour avec 1 or en moins), Alfheim (chaque sort joué soigne son lanceur de 1 PV), Vanaheim (1 carte de plus en main au début de la partie), Svartalfheim (équipements +1/+1 de plus, ou +1 puissance sans créature), Jötunheim (4 créatures au maximum, toutes à +1/+1), Niflheim (1 carte de moins piochée par tour), Muspelheim (chaque joueur perd 1 PV au début de son tour), Helheim (quand une de vos créatures meurt, vous piochez une carte).
- **Plus de titres** : les paliers de saison ne donnent plus de titre (récompense retirée de l’admin, des modèles de saison et de la page Saison ; le serveur l’ignore, via `supabase-saison2.sql`). Un palier sans aucune récompense n’est pas affiché. Les titres ne sont plus affichés dans le profil, la liste d’amis et le classement.
- **Planning : modèles « Nouvelle saison » et « Nouveau panthéon »** : sous la ligne d’ajout, un bouton crée la tâche principale (« Saison : … » ou « Panthéon : … », catégorie Saisons ou Panthéons) et toutes ses sous-tâches (14 pour une saison, 13 pour un panthéon). Avec une date (début de la saison, sortie du panthéon), chaque sous-tâche reçoit une échéance calculée à rebours. Aucun script Supabase à exécuter.
- **Annonce de la prochaine saison sur l’accueil** : entre la date d’annonce d’une saison et son ouverture, pendant qu’une autre saison est en cours, le bloc « Quêtes du jour » se resserre et une bannière « Prochaine saison » apparaît dessous (nom, jours avant l’ouverture, date, bouton « Découvrir »). L’image est celle de l’accueil de la saison (ou, à défaut, la première illustration de ses étapes). « Découvrir » ouvre la page de la saison à venir (étapes fermées, récompenses à gagner) ; un bouton ramène à la saison en cours. Le serveur ne montre la saison qu’après sa date d’annonce. Visible aussi dans l’aperçu par date de l’admin. Aucun script Supabase à exécuter.
- **Messages programmés** (script `supabase-messages-programmes.sql`) : dans Admin → Boîte aux lettres, « Envoi : Programmer l’envoi » avec une date et une heure. Le message (et son cadeau, par exemple un booster cadeau) est gardé par le serveur et distribué tout seul à l’heure prévue : dès qu’un joueur connecté rafraîchit sa boîte aux lettres (toutes les 40 secondes environ), tous les destinataires le reçoivent. « Tous les joueurs » = tous les comptes existant au moment de l’envoi. La liste « Messages programmés » montre les envois en attente (annulables) et les derniers envoyés (avec le nombre de joueurs).

## Équilibrage programmé (lots), notes programmées et statistiques par dieu

Script : `supabase-equilibrage-programme.sql` (relançable).

- **Lots d’équilibrage programmés** (Admin → Cartes, en haut de la liste) : « ＋ Nouveau lot programmé », un nom et une date et heure de bascule. Tant que le lot est sélectionné, les cartes modifiées dans l’admin vont dans le lot ; les cartes actuelles ne changent pas. Les cartes du lot portent l’étiquette « lot ». Le type, le panthéon, l’illustration et la rareté ne se modifient pas dans un lot.
- À la date choisie, le jeu applique tout seul le lot chez chaque joueur (vérifié toutes les 20 secondes, jamais au milieu d’une partie). L’aperçu par date de l’admin montre le jeu avec ou sans le lot.
- **Refonte des équipements** (case du lot) : à la bascule, un équipement donne +attaque/+PV à la créature équipée, tant qu’elle reste en vie. Sans créature à équiper, il donne son bonus d’attaque en puissance. Il ne donne plus de puissance immédiate en plus. Les équipements ont maintenant un « Bonus de PV » distinct du « Bonus d’attaque » (même valeur par défaut). Le texte des cartes et la page des règles suivent la règle en vigueur, en français comme en anglais.
- **Note de mise à jour automatique** : « Programmer la note » crée la note (titre, texte, carte avant → après pour chaque carte modifiée et chaque équipement si la refonte est cochée). Elle n’est visible des joueurs qu’à la date de bascule. Titre et texte restent modifiables dans le lot ou dans « Notes de mise à jour » ; après une nouvelle modification du lot, cliquez à nouveau sur « Programmer la note » (les textes par carte retouchés à la main sont gardés).
- Notes de mise à jour : nouveau champ « Publication programmée ». Une note programmée apparaît « programmée pour le … » dans la liste de l’admin et reste invisible des joueurs jusqu’à cette date ; elle compte alors comme nouvelle.
- Après la bascule : « Intégrer définitivement » copie les cartes et les règles du lot dans le jeu et supprime le lot. Puis exportez config.json.
- **Statistiques** : période « Saison en cours » (depuis le premier jour de la saison) dans « Par divinité » et « Par carte ». Dans cette période, les cartes et les panthéons pas encore sortis ne sont pas affichés. « Par divinité » ajoute le tableau des 12 dieux (3 par panthéon, selon la Dévotion du deck) : parties, victoires, taux, tours moyens et taux contre chaque panthéon.
- **Calcul de valeur des cartes** (indicateur de l’admin, d’après les simulations) : « Défausse » passe de 1,5 à 3 par carte défaussée, « Dégâts à chaque créature adverse » de 1,2 à 1,5 par point. Le reste ne change pas. Les cartes elles-mêmes ne changent pas.

## Administration en pleine largeur

- L’administration occupe toute la largeur de l’écran (le jeu, lui, ne change pas).
- Sur grand écran (à partir de 1650 pixels de large), les pages se réorganisent : réglages en blocs sur plusieurs colonnes (Règles, Économie, Musiques, Bruitages, Sauvegarde, Serveur, Boutique, Achats, Sanctions, Planning…), fiches en grille (Panthéons, Héros et divinités : les 3 divinités d’un panthéon sur une ligne ; Animations), tableau de bord sur 2 colonnes, Boîte aux lettres avec les envois programmés à droite, Saison avec l’accueil et les paliers d’un côté et les travaux de l’autre, et fiche d’une carte sur 2 colonnes (réglages et effets | illustrations et sortie) avec un aperçu plus grand. Sur un écran plus petit, l’ordre et la présentation restent ceux d’avant.
- Menu rangé par usage : Pilotage, Contenu du jeu, Saisons et événements, Récompenses (avec Parrainage), Communication (avec la Boîte aux lettres), Joueurs et modération, Statistiques, Habillage et langues, Finances, Technique et légal (avec les Informations légales). Odyssées a son icône.

## Date de sortie des versions de Dévotion (Trésor, Vagabon…)

- Une version de Dévotion (par exemple le Trésor japonais) n’apparaît plus dans la collection des joueurs avant sa sortie : avant, elle s’affichait dans les « Versions de Dévotion » même si son panthéon n’était pas encore sorti.
- Sa fiche dans l’admin a un bloc « Sortie » avec une date. Sans date, la version sort avec son panthéon. Avec une date plus tardive, c’est elle qui compte.
- Sur la carte de base (Trésor, Vagabon), la liste des versions indique « à venir le … » pour celles qui ne sont pas encore sorties.

## Odyssées : comprendre ce que joue le Fléau

- Chaque carte révélée par le Fléau s’affiche en grand au centre de l’écran, avec dessous ce qu’elle fait (sbire posé, action, danger, Maîtrise) et l’effet déclenché par son symbole. Elle reste environ 3 secondes ; un clic (ou Entrée, Échap, Espace) passe à la suite. Au palier 2, les deux cartes s’affichent l’une après l’autre.
- Le symbole (Frappe ⚔ rouge, Ruse ☾ violet, Essor ▲ vert, ★ pour le symbole favori) remplace le prix en or sur les cartes du Fléau, et se voit aussi sur ses créatures en jeu.
- Les trois effets de symbole sont rangés à l’horizontale, sous l’image et le nom du Fléau.
- La « Fureur » devient le compteur d’Épée : une épée (la même que pour la puissance) à la place du mot, dans le compteur, le récit du tour et « Son prochain tour ». L’admin Odyssées dit aussi « Épée ».
- Les créatures du Fléau n’ont plus de mal d’invocation : sbires, élites et créatures posées par un effet attaquent dès leur arrivée, au tour même où elles sont révélées.

## Cartes d’Odyssée

- Nouvelle catégorie de carte « Odyssée (decks d’Odyssée seulement) » dans Cartes. Une carte d’Odyssée se crée et se modifie comme les autres (image, type, stats, mots-clés, effets, combo, écho), mais elle n’apparaît jamais dans le jeu normal : ni au marché, ni dans les paquets, ni dans la collection, la fabrication, les decks, le deck de départ classique ou l’équilibre des panthéons. Le serveur la range comme une carte de départ (non achetable).
- Liste des cartes : groupe « Odyssée » et filtre « Cartes d’Odyssée ». Avec ce filtre, « Nouvelle carte » crée directement une carte d’Odyssée.
- Odyssées → Panthéons : chaque panthéon a un bloc « Cartes d’Odyssée » (liste, bouton Modifier, bouton « ＋ Créer une carte d’Odyssée »). Le menu « + Ajouter une carte… » du deck de départ propose les cartes d’Odyssée de ce panthéon (et pas celles des autres).

## Odyssées : les deux pouvoirs du héros

- En Odyssée, le héros a deux pouvoirs, affichés sous son nom à la place du pouvoir de divinité :
  - la **Compétence**, qui se paie en or (2 par défaut), une fois par tour ;
  - la **Capacité**, utilisable une seule fois par combat.
- Chacun a 3 niveaux, qui évolueront au fil de l’aventure. En attendant la progression, le niveau utilisé en test se choisit dans Odyssées → Panthéons.
- Réglages par panthéon (Odyssées → Panthéons → « Pouvoirs du héros ») : nom (vide = pas de pouvoir), coût en or de la Compétence, effets de chaque niveau (or, puissance, soin, pioche, bannir, dégâts, recyclage, résurgence, renfort, invocation).
- Proposition pour l’Égypte (Osiris), modifiable :
  - Pesée du cœur (2 or) : niveau 1 Soin 2 ; niveau 2 Soin 2, Puissance 1 ; niveau 3 Soin 3, Puissance 2 ;
  - Renaissance d’Osiris : niveau 1 Soin 5, 1 Momie ; niveau 2 Soin 7, 2 Momies ; niveau 3 Soin 10, Pioche 1, 2 Momies.
- Les simulations de l’admin utilisent aussi ces pouvoirs : la Capacité quand le héros tombe sous 40 % de ses PV, la Compétence avec l’or qui reste après les achats.
- Quand le Fléau change de palier grâce à ses Maîtrises, une grande scène plein écran remplace la simple bannière : les Maîtrises consommées sont absorbées par le Fléau, son portrait s’embrase, ondes de choc et secousse de l’écran, puis « Le Fléau évolue », le nom du nouveau palier, la frise des paliers, sa réplique et ce qui change (2 cartes révélées par tour, nouvelle valeur d’Épée…). Environ 5 secondes ; un clic (ou Entrée, Échap, Espace) passe à la suite. Avec les animations coupées, la scène s’affiche sans mouvement.
- Les Maîtrises ont des places fixes dans le deck du Fléau, à la construction comme à chaque mélange de sa défausse : l’une est toujours la dernière carte du deck ; avec 2 Maîtrises, l’autre est à la moitié (15 cartes → 8e et 15e) ; avec 3, aux tiers (30 cartes → 10e, 20e et 30e) ; avec 4 (Apophis), aux quarts. Les autres cartes restent mélangées au hasard. Le réglage « Maîtrises dans les premiers % du deck » de l’admin est retiré : il ne sert plus.

## Odyssées : éditeur d’histoires (étape 1)

Odyssées → **Histoires** (nouvel onglet).

- Une histoire = des **étapes** (les 12 heures par défaut, modifiables), des **scènes** et des **choix**. Types de scène : récit avec choix (1 à 4), combat (un Fléau), fin.
- **Vue d’ensemble** : une colonne par étape, un bloc par scène, des flèches pour chaque choix (pointillés = suite au hasard ; violet = retour vers une étape précédente ou la même). Les problèmes sont listés : scène que rien n’atteint, choix qui ne mène nulle part, combat sans Fléau…
- **Fiche d’une scène** : titre, étape, type, personnage qui parle, texte, image (coller ou glisser), et pour chaque choix : texte, scène suivante (ou suite tirée au hasard entre deux scènes), condition (« seulement si / sauf si » un drapeau), conséquences cachées. Pour un combat : le Fléau, la scène après la victoire et les récompenses.
- **Conséquences** possibles : ajouter une carte existante au marché d’Odyssée ; trésor (carte en plus dans le deck, ou évolution qui remplace une carte de base) ; rune (+1/+1, +1/-1, -1 pièce, Rapidité, +1 puissance : le joueur choisit aussitôt la carte de son marché, qui est forgée et ne change plus) ; modification d’une carte du marché choisie par vous (ex. : Scarabée sacré maudit, -1 attaque) ; point de pouvoir (le joueur choisit : +1 niveau de Compétence, +1 niveau de Capacité ou +5 PV max) ; marque d’Artéfact ; allié du combat final ; drapeau. Règles des runes : jamais 0 PV, 1 pièce minimum, pas deux fois le même mot-clé, une seule forge par carte.
- **Artéfact** : carte de base (nom avec {pseudo}, coût, effet, bonus quand son propriétaire le joue, image), liste des marques posées par les choix, aperçu selon les marques cochées.
- **Tester** : joue l’histoire comme le joueur (depuis le début ou depuis une scène), avec l’état de la partie (deck, marché, cartes forgées, pouvoirs, PV, allié, drapeaux, journal, Artéfact en cours). Les combats se lancent pour de vrai avec ce deck, ce marché, ces PV et ces niveaux de pouvoir ; en cas de défaite on recommence le combat sans rien perdre ; « Victoire immédiate » pour avancer vite. Rien n’est enregistré côté serveur.
- **Squelette de l’Odyssée égyptienne** (bouton) : 12 heures, les 9 combats et les embranchements A/B déjà reliés, les récits à écrire (choix entre crochets), un point de pouvoir après la 1re, la 5e et la 9e heure, l’allié final selon le combat de la 9e heure.
- Pouvoirs du héros (Odyssées → Panthéons) : autant de niveaux que voulu (« ＋ Ajouter un niveau »).
- À venir : la partie joueur (carte de l’Odyssée, sauvegarde sur le serveur, rejouer, Bestiaire) puis l’Artéfact en 31e carte.
- Textes de suite : chaque choix peut avoir son « Texte après ce choix », et chaque combat son « Texte après la victoire ». Le joueur le lit (bouton Continuer) avant les runes ou points de pouvoir gagnés, puis passe à la scène suivante. Dans la vue d’ensemble, ✎ signale un texte de suite.
