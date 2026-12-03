import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application.
  ///
  /// In fr, this message translates to:
  /// **'Melodix'**
  String get appTitle;

  /// Destination de navigation vers les paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navSettings;

  /// Libellé du choix du thème.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsThemeLabel;

  /// Option : suivre le thème du système.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// Option : thème clair.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// Option : thème sombre.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// Message d'erreur générique.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get errorGeneric;

  /// Bouton pour relancer une opération en échec.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// Destination de navigation vers la bibliothèque.
  ///
  /// In fr, this message translates to:
  /// **'Bibliothèque'**
  String get navLibrary;

  /// Onglet des morceaux.
  ///
  /// In fr, this message translates to:
  /// **'Morceaux'**
  String get libraryTabTracks;

  /// Onglet des albums.
  ///
  /// In fr, this message translates to:
  /// **'Albums'**
  String get libraryTabAlbums;

  /// Onglet des artistes.
  ///
  /// In fr, this message translates to:
  /// **'Artistes'**
  String get libraryTabArtists;

  /// Repli quand la balise artiste manque.
  ///
  /// In fr, this message translates to:
  /// **'Artiste inconnu'**
  String get unknownArtist;

  /// Repli quand la balise album manque.
  ///
  /// In fr, this message translates to:
  /// **'Album inconnu'**
  String get unknownAlbum;

  /// Nombre de morceaux.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun morceau} =1{1 morceau} other{{count} morceaux}}'**
  String trackCount(int count);

  /// Nombre d'albums.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun album} =1{1 album} other{{count} albums}}'**
  String albumCount(int count);

  /// Nombre d'artistes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun artiste} =1{1 artiste} other{{count} artistes}}'**
  String artistCount(int count);

  /// Durée totale longue.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// Durée totale courte.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// Titre de l'écran d'autorisation.
  ///
  /// In fr, this message translates to:
  /// **'Accédez à votre musique'**
  String get permissionTitle;

  /// Explication avant la demande d'autorisation.
  ///
  /// In fr, this message translates to:
  /// **'Melodix lit les fichiers audio de votre appareil pour construire votre bibliothèque. Tout reste sur votre appareil : rien n\'est envoyé.'**
  String get permissionBody;

  /// Bouton de demande d'autorisation.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser l\'accès'**
  String get permissionGrant;

  /// Message après un refus.
  ///
  /// In fr, this message translates to:
  /// **'Sans cet accès, Melodix ne peut pas afficher votre musique.'**
  String get permissionDeniedBody;

  /// Message après un refus définitif.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès a été refusé. Autorisez l\'accès aux fichiers audio dans les réglages de l\'application, puis revenez ici.'**
  String get permissionPermanentlyDeniedBody;

  /// Bouton vers les réglages système.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get permissionOpenSettings;

  /// Étape de scan : parcours des dossiers.
  ///
  /// In fr, this message translates to:
  /// **'Recherche des fichiers audio…'**
  String get scanListing;

  /// Étape de scan : lecture des métadonnées.
  ///
  /// In fr, this message translates to:
  /// **'Analyse des fichiers : {processed} / {total}'**
  String scanReading(int processed, int total);

  /// Étape de scan : finalisation.
  ///
  /// In fr, this message translates to:
  /// **'Finalisation…'**
  String get scanFinishing;

  /// Erreur de scan.
  ///
  /// In fr, this message translates to:
  /// **'L\'analyse de la bibliothèque a échoué.'**
  String get scanFailed;

  /// Date du dernier scan.
  ///
  /// In fr, this message translates to:
  /// **'Dernière analyse : {date}'**
  String scanLastAt(String date);

  /// Aucun scan réalisé.
  ///
  /// In fr, this message translates to:
  /// **'Bibliothèque pas encore analysée'**
  String get scanNever;

  /// Action de scan complet.
  ///
  /// In fr, this message translates to:
  /// **'Analyse complète'**
  String get scanFull;

  /// Fichiers disparus.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 fichier indisponible} other{{count} fichiers indisponibles}}'**
  String unavailableCount(int count);

  /// Titre de l'état vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune musique trouvée'**
  String get emptyLibraryTitle;

  /// Explication de l'état vide.
  ///
  /// In fr, this message translates to:
  /// **'Copiez des fichiers audio sur votre appareil (dossier Musique ou Téléchargements, par exemple), puis tirez vers le bas pour actualiser. Les fichiers de moins de {seconds} secondes sont ignorés.'**
  String emptyLibraryBody(int seconds);

  /// Infobulle du bouton de tri.
  ///
  /// In fr, this message translates to:
  /// **'Trier'**
  String get sortTooltip;

  /// Titre de la feuille de tri.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get sortTitle;

  /// Sens de tri croissant.
  ///
  /// In fr, this message translates to:
  /// **'Croissant'**
  String get sortAscending;

  /// Sens de tri décroissant.
  ///
  /// In fr, this message translates to:
  /// **'Décroissant'**
  String get sortDescending;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get sortFieldTitle;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Artiste'**
  String get sortFieldArtist;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Album'**
  String get sortFieldAlbum;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'ajout'**
  String get sortFieldDateAdded;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get sortFieldDuration;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get sortFieldYear;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get sortFieldName;

  /// Critère de tri.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de morceaux'**
  String get sortFieldTrackCount;

  /// Infobulle du menu d'actions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'actions'**
  String get moreActions;

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Aller à l\'album'**
  String get trackActionGoToAlbum;

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Aller à l\'artiste'**
  String get trackActionGoToArtist;

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get trackActionDetails;

  /// Morceau dont le fichier a disparu.
  ///
  /// In fr, this message translates to:
  /// **'Fichier indisponible'**
  String get trackUnavailable;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Format'**
  String get detailsFormat;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Débit'**
  String get detailsBitrate;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get detailsDuration;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get detailsSize;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Piste'**
  String get detailsTrackNumber;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Disque'**
  String get detailsDiscNumber;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get detailsYear;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Genre'**
  String get detailsGenre;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté le'**
  String get detailsDateAdded;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Modifié le'**
  String get detailsDateModified;

  /// Libellé de détail.
  ///
  /// In fr, this message translates to:
  /// **'Emplacement'**
  String get detailsLocation;

  /// Débit d'un fichier.
  ///
  /// In fr, this message translates to:
  /// **'{kbps} kbit/s'**
  String bitrateValue(int kbps);

  /// Taille d'un fichier.
  ///
  /// In fr, this message translates to:
  /// **'{size} Mo'**
  String sizeMegabytes(double size);

  /// En-tête de disque d'un album.
  ///
  /// In fr, this message translates to:
  /// **'Disque {number}'**
  String discNumber(int number);

  /// Album introuvable.
  ///
  /// In fr, this message translates to:
  /// **'Cet album n\'est plus dans la bibliothèque.'**
  String get albumNotFound;

  /// Artiste introuvable.
  ///
  /// In fr, this message translates to:
  /// **'Cet artiste n\'est plus dans la bibliothèque.'**
  String get artistNotFound;

  /// Bouton de retour.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// Lecteur sans morceau.
  ///
  /// In fr, this message translates to:
  /// **'Rien en cours de lecture'**
  String get nothingPlaying;

  /// Explication du lecteur vide.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un morceau dans la bibliothèque.'**
  String get nothingPlayingBody;

  /// Bouton lecture.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get playerPlay;

  /// Bouton pause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// Bouton suivant.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get playerNext;

  /// Bouton précédent.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get playerPrevious;

  /// Bouton aléatoire.
  ///
  /// In fr, this message translates to:
  /// **'Aléatoire'**
  String get playerShuffle;

  /// Mode de répétition.
  ///
  /// In fr, this message translates to:
  /// **'Répétition désactivée'**
  String get playerRepeatOff;

  /// Mode de répétition.
  ///
  /// In fr, this message translates to:
  /// **'Répéter la file'**
  String get playerRepeatAll;

  /// Mode de répétition.
  ///
  /// In fr, this message translates to:
  /// **'Répéter le morceau'**
  String get playerRepeatOne;

  /// Fermer Now Playing.
  ///
  /// In fr, this message translates to:
  /// **'Fermer le lecteur'**
  String get playerClose;

  /// Ouvrir Now Playing depuis le mini lecteur.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le lecteur'**
  String get playerOpen;

  /// Fichier sauté pendant la lecture.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » est introuvable : morceau suivant.'**
  String trackSkipped(String title);

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Lire ensuite'**
  String get trackActionPlayNext;

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à la fin'**
  String get trackActionAddToQueue;

  /// Confirmation de lire ensuite.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » sera lu ensuite.'**
  String addedPlayNext(String title);

  /// Confirmation d'ajout à la file.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » ajouté à la file.'**
  String addedToQueue(String title);

  /// Bouton d'ouverture du tiroir de navigation.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le menu'**
  String get openMenu;

  /// Destination de navigation vers les favoris.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get navFavorites;

  /// Bouton et action favori.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriteAdd;

  /// Bouton et action favori.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriteRemove;

  /// Confirmation d'ajout aux favoris.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » ajouté aux favoris.'**
  String favoriteAdded(String title);

  /// Confirmation de retrait des favoris.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » retiré des favoris.'**
  String favoriteRemoved(String title);

  /// Échec d'écriture d'un favori.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de modifier les favoris.'**
  String get favoriteError;

  /// Surtitre de la carte des favoris (affiché en majuscules).
  ///
  /// In fr, this message translates to:
  /// **'Coup de cœur'**
  String get favoritesHeroLabel;

  /// Titre de la carte des favoris.
  ///
  /// In fr, this message translates to:
  /// **'Morceaux favoris'**
  String get favoritesHeroTitle;

  /// État vide de l'écran Favoris.
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori'**
  String get favoritesEmpty;

  /// Explication de l'état vide des favoris.
  ///
  /// In fr, this message translates to:
  /// **'Touchez ♡ sur un morceau pour le retrouver ici.'**
  String get favoritesEmptyBody;

  /// Lit toute la liste dans l'ordre.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get playAll;

  /// Destination de navigation vers les playlists.
  ///
  /// In fr, this message translates to:
  /// **'Playlists'**
  String get navPlaylists;

  /// État vide de l'écran Playlists.
  ///
  /// In fr, this message translates to:
  /// **'Aucune playlist'**
  String get playlistsEmpty;

  /// Explication de l'état vide des playlists.
  ///
  /// In fr, this message translates to:
  /// **'Créez-en une avec « Nouvelle », puis ajoutez-y des morceaux depuis leur menu ⋮.'**
  String get playlistsEmptyBody;

  /// Bouton de création de playlist.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle'**
  String get playlistNew;

  /// Titre de la boîte de création.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle playlist'**
  String get playlistNewTitle;

  /// Champ du nom de playlist.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get playlistNameLabel;

  /// Valide la création.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get playlistCreate;

  /// Action et titre du renommage.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get playlistRename;

  /// Action et bouton de suppression.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get playlistDelete;

  /// Titre de la confirmation de suppression.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String playlistDeleteTitle(String name);

  /// Explication de la suppression.
  ///
  /// In fr, this message translates to:
  /// **'Les morceaux restent dans votre bibliothèque.'**
  String get playlistDeleteBody;

  /// Surtitre de la carte d'une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Playlist'**
  String get playlistLabel;

  /// Surtitre d'une playlist calculée.
  ///
  /// In fr, this message translates to:
  /// **'Playlist automatique'**
  String get playlistSystemLabel;

  /// Menu d'une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Options de la playlist'**
  String get playlistOptions;

  /// Bouton de lecture d'une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Lire « {name} »'**
  String playlistPlay(String name);

  /// Playlist système des derniers ajouts.
  ///
  /// In fr, this message translates to:
  /// **'Récemment ajoutés'**
  String get recentlyAdded;

  /// État vide des derniers ajouts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun morceau pour l\'instant'**
  String get recentlyAddedEmpty;

  /// État vide d'une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Playlist vide'**
  String get playlistEmpty;

  /// Explication d'une playlist vide.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des morceaux depuis leur menu ⋮, ou sélectionnez-en plusieurs d\'un appui long.'**
  String get playlistEmptyBody;

  /// Playlist supprimée ou inexistante.
  ///
  /// In fr, this message translates to:
  /// **'Playlist introuvable'**
  String get playlistNotFound;

  /// Échec d'écriture d'une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de modifier la playlist.'**
  String get playlistError;

  /// Action de morceau.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à une playlist'**
  String get trackActionAddToPlaylist;

  /// Action de morceau dans une playlist.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la playlist'**
  String get trackActionRemoveFromPlaylist;

  /// Confirmation de retrait.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » retiré de la playlist.'**
  String playlistTrackRemoved(String title);

  /// Confirmation d'ajout à une playlist.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun morceau ajouté à « {name} ».} =1{1 morceau ajouté à « {name} ».} other{{count} morceaux ajoutés à « {name} ».}}'**
  String addedToPlaylist(int count, String name);

  /// Titre de l'avertissement de doublon.
  ///
  /// In fr, this message translates to:
  /// **'Déjà dans la playlist'**
  String get duplicateTitle;

  /// Doublon d'un seul morceau.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » est déjà dans « {name} ». L\'ajouter quand même ?'**
  String duplicateSingleBody(String title, String name);

  /// Doublons d'une sélection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau sur {total} est déjà dans « {name} ».} other{{count} morceaux sur {total} sont déjà dans « {name} ».}}'**
  String duplicateManyBody(int count, int total, String name);

  /// Ajoute les doublons.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter quand même'**
  String get duplicateAddAnyway;

  /// Ajoute seulement les morceaux absents.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer les doublons'**
  String get duplicateSkip;

  /// Barre de sélection multiple.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 sélectionné} other{{count} sélectionnés}}'**
  String selectionCount(int count);

  /// Quitte la sélection multiple.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la sélection'**
  String get selectionClear;

  /// Poignée de réorganisation.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer'**
  String get reorderHandle;

  /// Titre de l'écran de file et bouton d'accès.
  ///
  /// In fr, this message translates to:
  /// **'File d\'attente'**
  String get queueTitle;

  /// Section du morceau courant.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get queueNowPlaying;

  /// Section des morceaux suivants.
  ///
  /// In fr, this message translates to:
  /// **'À suivre'**
  String get queueUpNext;

  /// Morceaux à suivre et durée restante.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun titre restant} =1{1 titre restant} other{{count} titres restants}} • {duration}'**
  String queueRemaining(int count, String duration);

  /// Libellé du morceau en cours.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get queuePlayingLabel;

  /// Sous-titre du morceau en cours.
  ///
  /// In fr, this message translates to:
  /// **'En cours • {artist}'**
  String queueCurrentSubtitle(String artist);

  /// File sans morceau.
  ///
  /// In fr, this message translates to:
  /// **'File d\'attente vide'**
  String get queueEmpty;

  /// Explication de la file vide.
  ///
  /// In fr, this message translates to:
  /// **'Lancez un morceau, un album ou une playlist pour la remplir.'**
  String get queueEmptyBody;

  /// Aucun morceau après le courant.
  ///
  /// In fr, this message translates to:
  /// **'Rien à suivre'**
  String get queueUpNextEmpty;

  /// Explication de la suite vide.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des morceaux avec « Lire ensuite » ou « Ajouter à la fin ».'**
  String get queueUpNextEmptyBody;

  /// Bouton de retrait.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la file'**
  String get queueRemove;

  /// Confirmation de retrait.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » retiré de la file.'**
  String queueRemoved(String title);

  /// Annule la dernière action.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// Retire les morceaux à suivre.
  ///
  /// In fr, this message translates to:
  /// **'Vider la suite'**
  String get queueClear;

  /// Titre de la confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Vider la suite ?'**
  String get queueClearTitle;

  /// Explication du vidage.
  ///
  /// In fr, this message translates to:
  /// **'Les morceaux à suivre seront retirés. Le morceau en cours continue.'**
  String get queueClearBody;

  /// Confirme le vidage.
  ///
  /// In fr, this message translates to:
  /// **'Vider'**
  String get queueClearConfirm;

  /// Enregistre la file.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer comme playlist'**
  String get queueSaveAsPlaylist;

  /// Confirmation d'enregistrement.
  ///
  /// In fr, this message translates to:
  /// **'File enregistrée dans « {name} ».'**
  String queueSaved(String name);

  /// Menu de la file.
  ///
  /// In fr, this message translates to:
  /// **'Options de la file'**
  String get queueOptions;

  /// Confirmation de « Lire ensuite » pour une collection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau sera lu ensuite.} other{{count} morceaux seront lus ensuite.}}'**
  String collectionPlayNext(int count);

  /// Confirmation d'ajout à la file pour une collection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau ajouté à la file.} other{{count} morceaux ajoutés à la file.}}'**
  String collectionAddedToQueue(int count);

  /// Menu « Lire ensuite / Ajouter à la fin » d'un album ou d'un artiste.
  ///
  /// In fr, this message translates to:
  /// **'Options de file'**
  String get collectionQueueOptions;

  /// Bouton et titre de la recherche.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get searchTitle;

  /// Indication du champ de recherche.
  ///
  /// In fr, this message translates to:
  /// **'Titres, artistes, albums…'**
  String get searchHint;

  /// Efface la saisie.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get searchClear;

  /// Puce de catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Tous ({count})'**
  String searchCategoryAll(int count);

  /// Puce de catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Morceaux ({count})'**
  String searchCategoryTracks(int count);

  /// Puce de catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Albums ({count})'**
  String searchCategoryAlbums(int count);

  /// Puce de catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Artistes ({count})'**
  String searchCategoryArtists(int count);

  /// Titre de l'historique.
  ///
  /// In fr, this message translates to:
  /// **'Recherches récentes'**
  String get searchRecent;

  /// Vide l'historique.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get searchClearHistory;

  /// Retire une recherche récente.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer de l\'historique'**
  String get searchRemoveRecent;

  /// Écran de recherche vide.
  ///
  /// In fr, this message translates to:
  /// **'Recherchez dans votre musique'**
  String get searchStartTitle;

  /// Explication de la recherche.
  ///
  /// In fr, this message translates to:
  /// **'Titres, artistes et albums, sans vous soucier des accents.'**
  String get searchStartBody;

  /// Recherche sans résultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat pour « {query} »'**
  String searchNoResults(String query);

  /// Indication quand des filtres sont actifs.
  ///
  /// In fr, this message translates to:
  /// **'Des filtres sont actifs : essayez de les retirer.'**
  String get searchNoResultsFiltered;

  /// Bouton et titre de la feuille de filtres.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filtersTitle;

  /// Section des filtres.
  ///
  /// In fr, this message translates to:
  /// **'Genre'**
  String get filterGenre;

  /// Section des filtres.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get filterDuration;

  /// Toutes les durées.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get durationAny;

  /// Tranche de durée.
  ///
  /// In fr, this message translates to:
  /// **'Moins de 3 min'**
  String get durationShort;

  /// Tranche de durée.
  ///
  /// In fr, this message translates to:
  /// **'3 à 6 min'**
  String get durationMedium;

  /// Tranche de durée.
  ///
  /// In fr, this message translates to:
  /// **'Plus de 6 min'**
  String get durationLong;

  /// Section des filtres.
  ///
  /// In fr, this message translates to:
  /// **'Dossier'**
  String get filterFolder;

  /// Filtre des favoris.
  ///
  /// In fr, this message translates to:
  /// **'Favoris uniquement'**
  String get filterFavoritesOnly;

  /// Retire tous les filtres.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get filtersReset;

  /// Applique les filtres.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get filtersApply;

  /// Onglet Morceaux vide à cause des filtres.
  ///
  /// In fr, this message translates to:
  /// **'Aucun morceau ne correspond aux filtres.'**
  String get filtersNoMatch;

  /// Entrée du tiroir et titre de l'écran Historique.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// Historique vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune écoute pour l\'instant'**
  String get historyEmpty;

  /// Historique vide : explication.
  ///
  /// In fr, this message translates to:
  /// **'Les morceaux écoutés au moins 30 secondes apparaîtront ici.'**
  String get historyEmptyBody;

  /// Section du jour.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get historyToday;

  /// Section de la veille.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get historyYesterday;

  /// Action de menu et bouton de confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Effacer l\'historique'**
  String get historyClear;

  /// Titre de la confirmation du vidage.
  ///
  /// In fr, this message translates to:
  /// **'Effacer l\'historique ?'**
  String get historyClearTitle;

  /// Texte de la confirmation du vidage.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les écoutes seront supprimées. Vos morceaux restent dans la bibliothèque.'**
  String get historyClearBody;

  /// Confirmation après vidage.
  ///
  /// In fr, this message translates to:
  /// **'Historique effacé'**
  String get historyCleared;

  /// Après suppression d'une écoute.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » retiré de l\'historique'**
  String historyRemoved(String title);

  /// Infobulle du menu de l'écran Historique.
  ///
  /// In fr, this message translates to:
  /// **'Options de l\'historique'**
  String get historyMenu;

  /// Playlist système.
  ///
  /// In fr, this message translates to:
  /// **'Récemment écoutés'**
  String get recentlyPlayed;

  /// Playlist « Récemment écoutés » vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun morceau écouté pour l\'instant'**
  String get recentlyPlayedEmpty;

  /// Playlist système.
  ///
  /// In fr, this message translates to:
  /// **'Plus écoutés'**
  String get mostPlayed;

  /// Nombre d'écoutes d'un morceau.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 écoute} other{{count} écoutes}}'**
  String playCount(int count);

  /// Entrée du tiroir et titre de l'écran Statistiques.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get navStats;

  /// Puce de période.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get statsPeriodDay;

  /// Puce de période.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get statsPeriodWeek;

  /// Puce de période.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get statsPeriodMonth;

  /// Puce de période.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get statsPeriodYear;

  /// Puce de période.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get statsPeriodAll;

  /// Titre de période.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get statsThisWeek;

  /// Titre de période.
  ///
  /// In fr, this message translates to:
  /// **'La semaine dernière'**
  String get statsLastWeek;

  /// Titre d'une semaine passée.
  ///
  /// In fr, this message translates to:
  /// **'Semaine du {date}'**
  String statsWeekOf(String date);

  /// Titre de période.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois-ci'**
  String get statsThisMonth;

  /// Titre de période.
  ///
  /// In fr, this message translates to:
  /// **'Cette année'**
  String get statsThisYear;

  /// Titre de période.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le début'**
  String get statsAllTime;

  /// Infobulle ◀.
  ///
  /// In fr, this message translates to:
  /// **'Période précédente'**
  String get statsPrevious;

  /// Infobulle ▶.
  ///
  /// In fr, this message translates to:
  /// **'Période suivante'**
  String get statsNext;

  /// Carte de résumé et titre du graphique.
  ///
  /// In fr, this message translates to:
  /// **'Temps d\'écoute'**
  String get statsListened;

  /// Carte de résumé et critère du classement.
  ///
  /// In fr, this message translates to:
  /// **'Écoutes'**
  String get statsPlays;

  /// Critère du classement.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get statsByDuration;

  /// Titre de la section des classements.
  ///
  /// In fr, this message translates to:
  /// **'Classement'**
  String get statsTop;

  /// État vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune écoute sur cette période'**
  String get statsEmpty;

  /// État vide : explication.
  ///
  /// In fr, this message translates to:
  /// **'Écoutez au moins 30 secondes d\'un morceau : vos statistiques apparaîtront ici.'**
  String get statsEmptyBody;

  /// Infobulle d'une barre du graphique.
  ///
  /// In fr, this message translates to:
  /// **'{label} : {minutes} min'**
  String statsChartValue(String label, int minutes);

  /// Action : partager le fichier audio.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get trackActionShare;

  /// Action : masquer le morceau.
  ///
  /// In fr, this message translates to:
  /// **'Masquer de la bibliothèque'**
  String get trackActionHide;

  /// Après masquage d'un morceau.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » masqué.'**
  String hiddenTrack(String title);

  /// Après masquage d'une sélection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau masqué.} other{{count} morceaux masqués.}}'**
  String hiddenTracks(int count);

  /// Partage en échec (fichier absent).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de partager ce fichier.'**
  String get shareError;

  /// Sélection lue ensuite.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau sera lu ensuite.} other{{count} morceaux seront lus ensuite.}}'**
  String addedPlayNextCount(int count);

  /// Sélection ajoutée à la file.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau ajouté à la file.} other{{count} morceaux ajoutés à la file.}}'**
  String addedToQueueCount(int count);

  /// Sélection ajoutée aux favoris.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau ajouté aux favoris.} other{{count} morceaux ajoutés aux favoris.}}'**
  String favoritesAddedCount(int count);

  /// Sélection retirée des favoris.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau retiré des favoris.} other{{count} morceaux retirés des favoris.}}'**
  String favoritesRemovedCount(int count);

  /// Infobulle : bascule favoris de la sélection.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get selectionFavorites;

  /// Titre de l'écran et entrée des paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Morceaux masqués'**
  String get hiddenTracksTitle;

  /// État vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun morceau masqué'**
  String get hiddenTracksEmpty;

  /// État vide : explication.
  ///
  /// In fr, this message translates to:
  /// **'Les morceaux masqués depuis le menu ⋮ d\'un morceau apparaissent ici.'**
  String get hiddenTracksEmptyBody;

  /// Bouton : réafficher un morceau masqué.
  ///
  /// In fr, this message translates to:
  /// **'Réafficher'**
  String get unhide;

  /// Après réaffichage.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » réaffiché.'**
  String unhiddenTrack(String title);

  /// Section des paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Bibliothèque'**
  String get settingsLibraryLabel;

  /// Action : supprimer définitivement le fichier.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get trackActionDelete;

  /// Confirmation de suppression d'un morceau.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement « {title} » ?'**
  String deleteTrackTitle(String title);

  /// Confirmation de suppression d'une sélection.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement {count} morceaux ?'**
  String deleteTracksTitle(int count);

  /// Texte de la confirmation de suppression.
  ///
  /// In fr, this message translates to:
  /// **'Les fichiers seront effacés du téléphone, avec leurs écoutes. Cette action est irréversible.'**
  String get deleteTracksBody;

  /// Bouton de confirmation de suppression.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteConfirm;

  /// Après suppression d'un morceau.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » supprimé.'**
  String deletedTrack(String title);

  /// Après suppression d'une sélection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 morceau supprimé.} other{{count} morceaux supprimés.}}'**
  String deletedTracks(int count);

  /// Suppression en échec.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer ce fichier.'**
  String get deleteError;

  /// Titre de la carte égaliseur.
  ///
  /// In fr, this message translates to:
  /// **'Égaliseur'**
  String get equalizerTitle;

  /// Interrupteur principal de l'égaliseur.
  ///
  /// In fr, this message translates to:
  /// **'Égaliseur activé'**
  String get equalizerEnabled;

  /// Plateforme sans égaliseur (iOS).
  ///
  /// In fr, this message translates to:
  /// **'L\'égaliseur n\'est pas disponible sur cet appareil.'**
  String get equalizerUnsupported;

  /// Titre des profils prédéfinis.
  ///
  /// In fr, this message translates to:
  /// **'Profils sonores'**
  String get equalizerPresets;

  /// Profil : réglages manuels.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisé'**
  String get equalizerPresetCustom;

  /// Profil : basses renforcées.
  ///
  /// In fr, this message translates to:
  /// **'Bass Boost'**
  String get equalizerPresetBassBoost;

  /// Profil électro.
  ///
  /// In fr, this message translates to:
  /// **'Électro'**
  String get equalizerPresetElectro;

  /// Profil rock.
  ///
  /// In fr, this message translates to:
  /// **'Rock'**
  String get equalizerPresetRock;

  /// Profil acoustique.
  ///
  /// In fr, this message translates to:
  /// **'Acoustique'**
  String get equalizerPresetAcoustic;

  /// Profil voix.
  ///
  /// In fr, this message translates to:
  /// **'Vocal'**
  String get equalizerPresetVocal;

  /// Profil classique.
  ///
  /// In fr, this message translates to:
  /// **'Classique'**
  String get equalizerPresetClassical;

  /// Remet toutes les bandes à 0 dB.
  ///
  /// In fr, this message translates to:
  /// **'Remettre à 0 dB'**
  String get equalizerReset;

  /// Égaliseur en échec.
  ///
  /// In fr, this message translates to:
  /// **'Réglage de l\'égaliseur non appliqué.'**
  String get equalizerError;

  /// Titre de la carte minuteur.
  ///
  /// In fr, this message translates to:
  /// **'Minuteur de sommeil'**
  String get sleepTimerTitle;

  /// Explication, minuteur inactif.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez quand arrêter la lecture. Le volume baisse doucement avant l\'arrêt.'**
  String get sleepTimerOffBody;

  /// Puce : arrêt à la fin du morceau.
  ///
  /// In fr, this message translates to:
  /// **'Fin du morceau'**
  String get sleepTimerEndOfTrack;

  /// Puce : durée au choix.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisé'**
  String get sleepTimerCustom;

  /// Compte à rebours.
  ///
  /// In fr, this message translates to:
  /// **'Arrêt de la lecture dans {time}'**
  String sleepTimerRemaining(String time);

  /// Minuteur fin du morceau actif.
  ///
  /// In fr, this message translates to:
  /// **'Arrêt de la lecture à la fin du morceau'**
  String get sleepTimerEndOfTrackActive;

  /// Bouton d'annulation du minuteur.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le minuteur'**
  String get sleepTimerCancel;

  /// Titre du choix de durée personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Durée du minuteur'**
  String get sleepTimerCustomTitle;

  /// Démarre le minuteur personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer'**
  String get sleepTimerStart;

  /// Pastille du lecteur (lecteur d'écran).
  ///
  /// In fr, this message translates to:
  /// **'Minuteur de sommeil : {time}'**
  String sleepTimerBadge(String time);

  /// Section Audio des paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Audio'**
  String get settingsAudioLabel;

  /// État vide, sans durée minimale.
  ///
  /// In fr, this message translates to:
  /// **'Copiez des fichiers audio sur votre appareil (dossier Musique ou Téléchargements, par exemple), puis tirez vers le bas pour actualiser.'**
  String get emptyLibraryBodyAll;

  /// Réglage de la durée minimale.
  ///
  /// In fr, this message translates to:
  /// **'Durée minimale des morceaux'**
  String get settingsMinDurationTitle;

  /// Explication de la durée minimale.
  ///
  /// In fr, this message translates to:
  /// **'Les fichiers plus courts sont ignorés.'**
  String get settingsMinDurationBody;

  /// Pas de durée minimale.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get settingsMinDurationNone;

  /// Durée en secondes.
  ///
  /// In fr, this message translates to:
  /// **'{seconds} s'**
  String settingsSeconds(int seconds);

  /// Titre des dossiers exclus.
  ///
  /// In fr, this message translates to:
  /// **'Dossiers exclus'**
  String get excludedFoldersTitle;

  /// Nombre de dossiers exclus.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun} =1{1 dossier} other{{count} dossiers}}'**
  String excludedFoldersCount(int count);

  /// Explication des dossiers exclus.
  ///
  /// In fr, this message translates to:
  /// **'La musique de ces dossiers n\'apparaît pas dans la bibliothèque. Les fichiers restent sur l\'appareil.'**
  String get excludedFoldersBody;

  /// État vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun dossier exclu'**
  String get excludedFoldersEmpty;

  /// État vide, explication.
  ///
  /// In fr, this message translates to:
  /// **'Excluez par exemple les notes vocales ou les enregistrements d\'appels.'**
  String get excludedFoldersEmptyBody;

  /// Bouton d'ajout.
  ///
  /// In fr, this message translates to:
  /// **'Exclure un dossier'**
  String get excludedFoldersAdd;

  /// Retire un dossier exclu.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus exclure'**
  String get excludedFoldersRemove;

  /// Choix vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre dossier ne contient de musique.'**
  String get excludedFoldersPickerEmpty;

  /// Enregistrement d'un réglage en échec.
  ///
  /// In fr, this message translates to:
  /// **'Réglage non enregistré.'**
  String get settingsError;

  /// Section À propos.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsAboutLabel;

  /// Version de l'application.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
