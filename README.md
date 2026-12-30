# Amour Divin Tabernacle

Application mobile Android (Flutter) hors-ligne pour l'église **Amour Divin Tabernacle** — *Église du Message du Temps de la Fin (William Marrion Branham)*.

## 📥 Télécharger l'APK Android (`v1.0.0`)

- **Android récent (recommandé — 64 bits, 19,4 Mo)** : [amour-divin-tabernacle-v1.0.0-arm64-v8a.apk](https://github.com/obedaiglonmalanda/Eglise/raw/apk-releases/amour-divin-tabernacle-v1.0.0-arm64-v8a.apk)
- **Android plus ancien (32 bits, 17,0 Mo)** : [amour-divin-tabernacle-v1.0.0-armeabi-v7a.apk](https://github.com/obedaiglonmalanda/Eglise/raw/apk-releases/amour-divin-tabernacle-v1.0.0-armeabi-v7a.apk)

## Fonctionnalités intégrées

- **Accueil** : méditation du jour (W. M. Branham), verset du jour avec **lecture audio TTS**, raccourcis rapides, prédication mise en avant, aperçu du programme des cultes et annonces récentes.
- **Bible complète Louis Segond 1910 (LSG — Domaine public)** :
  - **66 livres, 1 189 chapitres, 31 102 versets** intégrés 100% hors-ligne (`assets/data/bible_lsg1910.json`)
  - Sélecteur rapide Ancien / Nouveau Testament, recherche sur toute la Bible, favoris, copie par appui long
  - **Lecteur audio TTS français intégré** (`flutter_tts`) : lecture d'un verset isolé, lecture continue de tout un chapitre avec surlignage en direct, boutons Précédent / Suivant / Stop et réglage de la vitesse de voix
- **Sermons & Prédications** : bibliothèque hors-ligne, recherche, filtres par catégorie, favoris, zoom texte, emplacement audio prêt pour des MP3 et notes personnelles enregistrées localement.
- **Cantiques** : recueil de chants du domaine public, recherche (numéro, titre, paroles), favoris, refrain mis en valeur, zoom texte et copie.
- **Église & Vie communautaire** :
  - Programme hebdomadaire officiel :
    - Dimanche : `8h30’ à 11h45’`
    - Lundi : `6h30’ à 8h00’`
    - Mercredi : `16h30’ à 18h00’`
    - Vendredi : `16h30’ à 18h00’`
  - **Contact & Localisation** : Berger Moise Kaka (`0844 281 642`), e-mail (`contact.adt-nsanda@gmail.com`) et lien Google Maps interactif
  - **Dîmes & Offrandes** : numéro officiel de paiement mobile (`0844 281 642`) avec bouton copier et appel direct
  - **Demandes de prière** locales (ajout, catégories, marquage « exaucée », suppression)
  - **Paramètres** : thème clair / sombre / système, taille de texte et vitesse de lecture audio TTS

## Architecture

```text
lib/
  main.dart                 # Point d'entrée et initialisation du stockage local
  app.dart                  # MaterialApp, thèmes et chargement des JSON
  theme/app_theme.dart      # Thèmes clair & sombre (bleu nuit, or antique, parchemin)
  models/                   # Modèles typés (Sermon, Hymn, Bible, DailyQuote, ChurchInfo, PrayerRequest)
  services/tts_service.dart # Synthèse vocale TTS hors-ligne (verset & chapitre continu)
  data/
    local_repository.dart   # Chargement hors-ligne des JSON (décodage Bible sur isolate)
    app_state.dart          # État global & persistance (shared_preferences)
  widgets/                  # Composants réutilisables (SectionHeader, EmptyState)
  screens/                  # Écrans (Accueil, Sermons, Cantiques, Bible, Église, etc.)
assets/
  data/
    bible_lsg1910.json      # Bible complète Louis Segond 1910 (Domaine public)
    daily_quotes.json       # Méditations et versets du jour
    sermons.json            # Fiches de prédications
    hymns.json              # Cantiques (paroles)
    church_info.json        # Programme, annonces, contact et paiement mobile officiels
```

## Dépôts de cantiques francophones repérés

Pour enrichir le recueil `assets/data/hymns.json` (vérifiez les droits d'auteur/licences de chaque dépôt avant redistribution publique) :

- `david14ka/ChantLouange` (*Tabernacle Chrétien de Lubumbashi*) : base orientée Message (`GeneratedCC.json` — 736 chants *Collection de Cantiques*, `cantiquest_db_clean.json` — 1 375 chants avec liens MIDI, correspondances *Crois Seulement* / *Only Believe*). Sans licence explicite ; quelques accents à nettoyer dans `GeneratedCC.json`.
- `KellyGlennIT/chant_de_victoire` : application Flutter contenant `chants_de_victoire_hymns.json` (455 chants *Chants de Victoire*). Sans licence explicite.
- `arnoldkouya/Chants-de-victoire-JSON` : petit dépôt d'exemple + parseur/scraper. Sans licence explicite.
- `jsdelivrbot/hymnes-et-louanges-hl` : projet Node/MongoDB pour *Hymnes et Louanges*. Sans licence explicite.
- `Apostolique/AposSong` (licence MIT) : `chansons.json` (51 chants francophones, mais contient quelques chants catholiques/anglophones à trier).

## Commandes utiles

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
