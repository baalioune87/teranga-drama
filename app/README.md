# Teranga Drama 🇸🇳 — App de streaming VOD (Flutter + Firebase)

Application Android de streaming de dramas sénégalais, 100 % français.
Maquette validée : voir `deliverables/Teranga_Drama_Maquette.pdf`.

## Écrans implémentés
1. **Accueil** — bannière héro, tendances, continuer à regarder
2. **Catalogue** — filtres par genre + grille
3. **Lecteur vidéo** — lecture, sous-titres, épisodes, verrou premium
4. **Détail série** — synopsis, distribution, essai gratuit **E2 · E3 · E4 · E5**
5. **Abonnement** — 500 / 1 000 / 2 500 FCFA — **Wave / Orange Money / Free Money**

## Installation

```bash
# 1. Prérequis : Flutter SDK 3.19+, un compte Firebase, Node (CLI Firebase)
npm i -g firebase-tools
firebase login

# 2. Lier Firebase au projet (génère lib/firebase_options.dart)
dart pub global activate flutterfire_cli
flutterfire configure --project=votre-projet-firebase

# 3. Activer dans la console Firebase :
#    - Authentication → Sign-in method → Téléphone (test +221...)
#    - Firestore Database (mode production, appliquer firestore.rules)
#    - Storage (affiches/posters)

# 4. Lancer
flutter pub get
flutter run
```

## Modèle de données Firestore

```
users/{uid}                  phone, createdAt, plan, planExpiresAt
series/{id}                  title, synopsis, genre, year, ageRating,
                             rating, posterUrl, bannerUrl, cast[],
                             freeTrialEpisodes:["E2","E3","E4","E5"],
                             isPremium, isTop
series/{id}/episodes/{epId}  seriesId, season, number, title,
                             durationMin, videoUrl, isPremium
```

## Paiements (importants)

Les URL de `PaymentMethod.checkoutUrl()` sont des **placeholders**.
Pour la production :

- **Wave** : créer un Business Wave + utiliser l'API Wave Checkout (clé serveur).
- **Orange Money** : compte merchant Orange Money Sénégal + API Web Payment.
- **Free Money** : contact Expresso Sénégal pour l'intégration marchand.

⚠️ La **confirmation de paiement doit être validée côté serveur**
(Firebase Cloud Function + webhook du fournisseur) qui appelle alors
`SubscriptionService.activate(uid, plan)`. Ne jamais activer l'abonnement
depuis le client seul.

## Cloud Functions (paiements)

`functions/index.js` contient :
- `waveWebhook` — webhook Wave (vérification signature HMAC `Wave-Signature`),
- `orangeMoneyCallback` — callback Orange Money Web Payment (signature HMAC),
- `freeMoneyWebhook` — webhook Free Money (signature HMAC),
- `expireSubscriptions` — tâche horaire qui rétrograde les abonnés expirés.

Activation **uniquement serveur** via `activateSubscription()` : transaction
idempotente (doc `payments/{transactionId}`), vérification du montant FCFA
(500 / 1 000 / 2 500), prolongation depuis l'expiration en cours.

Déploiement :

```bash
firebase functions:secrets:set WAVE_WEBHOOK_SECRET
firebase functions:secrets:set OM_MERCHANT_KEY
firebase functions:secrets:set FM_WEBHOOK_SECRET
firebase deploy --only functions
```

## Écran Recherche

`lib/screens/search_screen.dart` : recherche temps réel (titre, genre, cast),
insensible à la casse et aux accents via le champ `searchKeywords`
(normalisé côté données : ex. `thiès` -> `thies`). Pour une recherche floue
complète à grande échelle, brancher Algolia ou Typesense.

## Prochaines étapes suggérées
- better_player (HLS + sous-titres .vtt FR/Wolof)
- Téléchargement hors-ligne + DRM (Widevine) pour le contenu premium
- Notifications (nouveaux épisodes) via Firebase Cloud Messaging
- Back-office d'upload des séries (admin web ou console Firestore)
