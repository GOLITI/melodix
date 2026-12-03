# Publication sur Google Play

Contenu de la fiche Play Store de Melodix et réponses aux formulaires de la
Play Console. Les règles de Google évoluent : vérifier chaque écran de la
console au moment de publier.

## Fichiers

| Élément de la console | Fichier | Limite |
|---|---|---|
| Nom de l'application | `listing/<langue>/title.txt` | 30 caractères |
| Description courte | `listing/<langue>/short_description.txt` | 80 caractères |
| Description complète | `listing/<langue>/full_description.txt` | 4 000 caractères |
| Icône | `images/icon-512.png` | 512 × 512 PNG |
| Image de présentation | `images/feature-graphic-<fr\|en>.png` | 1 024 × 500 PNG |
| Politique de confidentialité | `privacy-policy.md` | URL publique |

Langues : `fr-FR` (langue par défaut) et `en-US`.

URL de la politique de confidentialité :
https://github.com/GOLITI/melodix/blob/main/store/privacy-policy.md

## Captures d'écran

Au moins 2, idéalement 4 à 8, prises sur le téléphone (Marche + Volume bas),
en mode portrait. Écrans conseillés : bibliothèque (Morceaux), écran de
lecture, playlists, égaliseur, statistiques, thème clair.

## Formulaires de la console (« Contenu de l'application »)

- **Catégorie** : Musique et audio.
- **Sécurité des données** : l'application ne collecte ni ne partage aucune
  donnée utilisateur (aucun accès Internet).
- **Publicités** : l'application ne contient pas de publicité.
- **Classification du contenu** : questionnaire IARC, aucun contenu sensible
  (pas de violence, pas d'achats, pas d'échanges entre utilisateurs).
- **Public cible** : 13 ans et plus.
- **Service de premier plan** (`FOREGROUND_SERVICE_MEDIA_PLAYBACK`) :
  lecture de musique en arrière-plan, commandes dans la notification et sur
  l'écran verrouillé. La console peut demander une courte vidéo montrant la
  lecture qui continue écran éteint.
- **Accès aux fichiers audio** (`READ_MEDIA_AUDIO`) : construction de la
  bibliothèque musicale à partir des fichiers de l'appareil.

## Construire le bundle

Signature : `android/key.properties` et la clé d'envoi (hors dépôt).

```
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Bundle : `build/app/outputs/bundle/release/app-release.aab`.
Conserver le dossier `build/symbols` de chaque version publiée : il sert à
lire les rapports de plantage.

Avant chaque nouvelle version, augmenter `version` dans `pubspec.yaml`
(exemple : `1.0.1+2`) : le numéro après `+` doit toujours croître.
