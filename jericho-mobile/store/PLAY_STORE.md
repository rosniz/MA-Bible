# Publier Jéricho sur le Play Store

Ce document suit l'ordre des écrans de la Play Console. Les textes sont prêts à copier-coller.

## 0. Ce que toi seul peux faire

1. Crée le compte développeur sur https://play.google.com/console : 25 $, à payer une seule fois, puis vérification d'identité (pièce d'identité, et parfois une adresse).
2. **Compte personnel créé récemment** : Google demande un **test fermé avec au moins 12 testeurs pendant 14 jours** avant d'autoriser la mise en production.
   - Prépare dès maintenant une liste d'adresses Gmail : famille, église, amis.
   - Avec un compte « organisation » (entreprise), cette obligation ne s'applique pas, mais il faut un numéro D-U-N-S.
3. Dans « Profil de paiement », regarde si Google te propose un compte marchand. Ce n'est utile que pour un jour accepter les dons par Google Play.

## 1. Fichiers prêts

| Élément | Fichier |
|---|---|
| Application (AAB signé) | `build/app/outputs/bundle/release/app-release.aab`. Pour le refaire : `flutter build appbundle --release` |
| Icône 512 × 512 | `store/icon_512.png` |
| Bannière 1024 × 500 | `store/feature_graphic_1024x500.png` |
| Captures d'écran téléphone (7, format 1072 × 2142) | `store/screenshots/01_aujourdhui.png` à `07_rendez_vous.png`. La première montre ton prénom : refais-la avec un compte de démonstration si tu préfères |

**La clé de signature** se trouve dans `~/.jericho-keys/` : le fichier `upload-keystore.jks` et le mot de passe dans `key.properties`.
- **Fais-en une copie de sauvegarde** sur une clé USB ou un drive privé.
- Ne l'envoie jamais à personne et ne la mets pas dans Git.
- Avec la « signature d'application par Google Play », activée par défaut, une clé perdue peut être remplacée en passant par le support de Google. Mieux vaut quand même ne pas la perdre.

Version actuelle : **1.0.0 (code 1)**, dans `pubspec.yaml`. Il faut augmenter le numéro après le `+` à chaque nouvel envoi.

## 2. Créer l'application

- Nom : **Jéricho – Bible et prière**
- Langue par défaut : Français (France), puis ajoute la traduction Anglais (États-Unis)
- Application ou jeu : **Application**
- Gratuite ou payante : **Gratuite** (on ne peut plus revenir en arrière ensuite, et c'est bien ce que tu veux)

## 3. Fiche du Play Store

**Description courte (FR, 77/80)**
> Bible, méditations guidées, prière et combats spirituels. Gratuite, sans pub.

**Description courte (EN)**
> Bible, guided meditation, prayer and spiritual battles. Free, no ads.

**Description complète (FR)**

> Jéricho t'accompagne chaque jour dans la Parole de Dieu, la méditation et la prière.
>
> ✦ LA BIBLE, PARTOUT AVEC TOI
> La Bible Louis Segond 1910 complète, même sans connexion. Surligne, prends des notes, garde tes versets favoris et fais-toi lire les chapitres à voix haute, avec une musique douce en fond.
>
> ✦ TES COMBATS SPIRITUELS
> Choisis un combat (renforcer ta foi, briser une habitude, prier pour ta famille…) et avance sur 7, 21 ou 40 jours. Chaque jour : un verset, une méditation, une prière en plusieurs temps et une déclaration de foi. Chaque jour accompli fait tomber une pierre de la muraille.
>
> ✦ PRIER LES YEUX FERMÉS
> Écoute ta prière du jour lue par une voix douce, l'écran éteint, avec une ambiance musicale apaisante.
>
> ✦ MÉDITER AVEC UN GUIDE
> Pose tes questions sur un passage, ton combat ou ta journée. Le guide t'aide à méditer la Parole et te propose des versets clés. Tu peux écouter chaque méditation à voix haute.
>
> ✦ RENDEZ-VOUS DU MATIN ET DU SOIR
> Louange, adoration, reconnaissance, examen de la journée, verset, prière et bénédiction, en quelques minutes. Tu peux aussi louer avec les chants de ton téléphone.
>
> ✦ ET AUSSI
> Plans de lecture, verset du jour en widget et en fond d'écran, rappels de prière, mode enfant avec histoires bibliques et code parent, partage de versets en images, mode hors ligne, français et anglais.
>
> Jéricho est entièrement gratuite, sans publicité ni abonnement. Si l'application te fait du bien, tu peux la soutenir par un don.
>
> Les méditations et prières sont préparées avec l'aide d'une intelligence artificielle. Elles accompagnent ta lecture de la Bible et ne la remplacent pas.

**Full description (EN)**

> Jéricho walks with you every day in God's Word, meditation and prayer.
>
> ✦ THE BIBLE, WHEREVER YOU ARE
> The complete World English Bible, even offline. Highlight, take notes, save favorite verses and listen to chapters read aloud with soft background music.
>
> ✦ YOUR SPIRITUAL BATTLES
> Pick a battle (grow your faith, break a habit, pray for your family…) and walk through it over 7, 21 or 40 days. Each day: a verse, a meditation, a guided prayer and a declaration of faith. Every completed day brings down a stone of the wall.
>
> ✦ PRAY WITH YOUR EYES CLOSED
> Listen to your daily prayer read by a gentle voice, screen off, with calming ambient music.
>
> ✦ MEDITATE WITH A GUIDE
> Ask questions about a passage, your battle or your day. The guide helps you meditate on Scripture and suggests key verses. Listen to any meditation read aloud.
>
> ✦ MORNING AND EVENING DEVOTIONS
> Praise, worship, gratitude, examen, verse, prayer and blessing in a few minutes, even with songs from your phone.
>
> ✦ AND MORE
> Reading plans, verse of the day widget and wallpaper, prayer reminders, kids mode with Bible stories and parent code, verse images to share, offline mode, English and French.
>
> Jéricho is completely free, with no ads and no subscription. If it blesses you, you can support it with a gift.
>
> Meditations and prayers are prepared with the help of artificial intelligence. They support your Bible reading and do not replace it.

- Catégorie : **Livres et références**
- Tags : Bible, Religion, Méditation
- E-mail de contact : contact@visiontechsarl.com
- Site web : facultatif

## 4. Contenu de l'application (section « Règles »)

| Question | Réponse |
|---|---|
| Politique de confidentialité | https://bible-api.visiontech.vision/confidentialite/ (en ligne après le déploiement de l'API) |
| Accès à l'application | Tout est accessible sans compte. Pour l'examen, tu peux quand même fournir un compte de test (e-mail et mot de passe) |
| Annonces | **Non**, l'application ne contient pas d'annonces |
| Classification du contenu | Catégorie « Référence, actualités ou éducation ». Pas de violence, de sexe, de grossièretés, de drogue ni de jeux d'argent. Le guide IA échange avec l'utilisateur : réponds **oui** à « interactions entre utilisateurs / contenu généré » seulement si la question parle d'échanges *entre utilisateurs* (ce n'est pas le cas) |
| Public cible | **13 ans et plus** (13-15, 16-17, 18+). Ne coche pas les tranches enfants, sinon le programme « Familles » s'applique, et il est très strict (IA, connexion Google…). Le mode enfant reste un mode utilisé sous le contrôle d'un parent |
| Application d'actualités | Non |
| Application gouvernementale | Non |
| Fonctionnalités financières | Aucune. Les dons se font en dehors de l'application |
| Santé | Non |
| Suppression du compte | https://bible-api.visiontech.vision/compte/supprimer/ (marche aussi pour les comptes Google : un lien est envoyé par e-mail) |
| Services de premier plan (foreground service) | Type **mediaPlayback** : « Lecture de la prière audio, des rendez-vous et de la Bible à voix haute, qui continue écran éteint et se contrôle depuis la notification. » Google peut demander une courte vidéo qui montre la lecture continuer écran éteint |

### Sécurité des données (formulaire « Data safety »)

- Des données sont-elles collectées ou partagées ? **Oui**, elles sont collectées.
- Toutes les données sont-elles chiffrées pendant le transfert ? **Oui** (HTTPS).
- Les utilisateurs peuvent-ils demander la suppression ? **Oui**.
- Données **partagées** avec des tiers : **Aucune**. Google Gemini agit comme prestataire qui traite les données pour le compte de Jéricho, ce qui ne compte pas comme un partage au sens de Google.

| Type de données | Collecté | Obligatoire ? | Finalités |
|---|---|---|---|
| Informations personnelles → Adresse e-mail | Oui | Facultatif (seulement avec un compte) | Fonctionnement de l'appli, gestion du compte |
| Informations personnelles → Nom (prénom) | Oui | Facultatif | Fonctionnement de l'appli, personnalisation |
| Informations personnelles → ID utilisateur (ID Google) | Oui | Facultatif | Gestion du compte |
| Activité dans l'appli → Autre contenu généré par l'utilisateur (combats, méditations, notes) | Oui | Facultatif | Fonctionnement de l'appli, personnalisation |
| ID de l'appareil ou autres ID (identifiant aléatoire invité) | Oui, de façon éphémère | Facultatif | Prévention de la fraude et sécurité |

Non collectés : position, contacts, photos et fichiers (les chants restent sur le téléphone), audio (la dictée est traitée par Android), données financières, données de santé.

## 5. Connexion Google (à faire avant le test fermé)

Dans Google Cloud, projet **Jericho** (jericho-518803) → Identifiants :

1. Crée un client OAuth **Android** pour le package `com.visiontech.jericho`, avec le SHA-1 de la **clé d'envoi** :
   `E7:2F:0F:73:EF:42:D0:A5:B5:67:82:4D:00:93:17:71:F6:87:10:E0`
2. Après le premier envoi de l'AAB, va dans la Play Console → Configuration → **Intégrité de l'application** → copie le **SHA-1 de la clé de signature d'application**. Crée un autre client Android avec ce SHA-1. C'est celui qui sert aux utilisateurs qui installent depuis le Play Store.
3. Écran de consentement OAuth → **Publier l'application** (sortir du mode « Test »). Sans ça, seuls les testeurs inscrits peuvent se connecter avec Google.

## 6. Ordre conseillé

1. Test interne : toi seul, pour vérifier que l'AAB s'installe depuis le Play Store et que la connexion Google marche.
2. Test fermé : 12 testeurs ou plus, pendant 14 jours. Envoie-leur le lien d'inscription.
3. Demande d'accès à la production, puis examen par Google : de quelques jours à une semaine.
