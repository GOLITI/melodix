// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Melodix';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get settingsThemeLabel => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get errorGeneric => 'Une erreur est survenue.';

  @override
  String get retry => 'Réessayer';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get libraryTabTracks => 'Morceaux';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabArtists => 'Artistes';

  @override
  String get unknownArtist => 'Artiste inconnu';

  @override
  String get unknownAlbum => 'Album inconnu';

  @override
  String trackCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString morceaux',
      one: '1 morceau',
      zero: 'Aucun morceau',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString albums',
      one: '1 album',
      zero: 'Aucun album',
    );
    return '$_temp0';
  }

  @override
  String artistCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString artistes',
      one: '1 artiste',
      zero: 'Aucun artiste',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get permissionTitle => 'Accédez à votre musique';

  @override
  String get permissionBody =>
      'Melodix lit les fichiers audio de votre appareil pour construire votre bibliothèque. Tout reste sur votre appareil : rien n\'est envoyé.';

  @override
  String get permissionGrant => 'Autoriser l\'accès';

  @override
  String get permissionDeniedBody =>
      'Sans cet accès, Melodix ne peut pas afficher votre musique.';

  @override
  String get permissionPermanentlyDeniedBody =>
      'L\'accès a été refusé. Autorisez l\'accès aux fichiers audio dans les réglages de l\'application, puis revenez ici.';

  @override
  String get permissionOpenSettings => 'Ouvrir les réglages';

  @override
  String get scanListing => 'Recherche des fichiers audio…';

  @override
  String scanReading(int processed, int total) {
    final intl.NumberFormat processedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String processedString = processedNumberFormat.format(processed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Analyse des fichiers : $processedString / $totalString';
  }

  @override
  String get scanFinishing => 'Finalisation…';

  @override
  String get scanFailed => 'L\'analyse de la bibliothèque a échoué.';

  @override
  String scanLastAt(String date) {
    return 'Dernière analyse : $date';
  }

  @override
  String get scanNever => 'Bibliothèque pas encore analysée';

  @override
  String get scanFull => 'Analyse complète';

  @override
  String unavailableCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fichiers indisponibles',
      one: '1 fichier indisponible',
    );
    return '$_temp0';
  }

  @override
  String get emptyLibraryTitle => 'Aucune musique trouvée';

  @override
  String emptyLibraryBody(int seconds) {
    return 'Copiez des fichiers audio sur votre appareil (dossier Musique ou Téléchargements, par exemple), puis tirez vers le bas pour actualiser. Les fichiers de moins de $seconds secondes sont ignorés.';
  }

  @override
  String get sortTooltip => 'Trier';

  @override
  String get sortTitle => 'Trier par';

  @override
  String get sortAscending => 'Croissant';

  @override
  String get sortDescending => 'Décroissant';

  @override
  String get sortFieldTitle => 'Titre';

  @override
  String get sortFieldArtist => 'Artiste';

  @override
  String get sortFieldAlbum => 'Album';

  @override
  String get sortFieldDateAdded => 'Date d\'ajout';

  @override
  String get sortFieldDuration => 'Durée';

  @override
  String get sortFieldYear => 'Année';

  @override
  String get sortFieldName => 'Nom';

  @override
  String get sortFieldTrackCount => 'Nombre de morceaux';

  @override
  String get moreActions => 'Plus d\'actions';

  @override
  String get trackActionGoToAlbum => 'Aller à l\'album';

  @override
  String get trackActionGoToArtist => 'Aller à l\'artiste';

  @override
  String get trackActionDetails => 'Informations';

  @override
  String get trackUnavailable => 'Fichier indisponible';

  @override
  String get detailsFormat => 'Format';

  @override
  String get detailsBitrate => 'Débit';

  @override
  String get detailsDuration => 'Durée';

  @override
  String get detailsSize => 'Taille';

  @override
  String get detailsTrackNumber => 'Piste';

  @override
  String get detailsDiscNumber => 'Disque';

  @override
  String get detailsYear => 'Année';

  @override
  String get detailsGenre => 'Genre';

  @override
  String get detailsDateAdded => 'Ajouté le';

  @override
  String get detailsDateModified => 'Modifié le';

  @override
  String get detailsLocation => 'Emplacement';

  @override
  String bitrateValue(int kbps) {
    final intl.NumberFormat kbpsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kbpsString = kbpsNumberFormat.format(kbps);

    return '$kbpsString kbit/s';
  }

  @override
  String sizeMegabytes(double size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString Mo';
  }

  @override
  String discNumber(int number) {
    return 'Disque $number';
  }

  @override
  String get albumNotFound => 'Cet album n\'est plus dans la bibliothèque.';

  @override
  String get artistNotFound => 'Cet artiste n\'est plus dans la bibliothèque.';

  @override
  String get back => 'Retour';

  @override
  String get nothingPlaying => 'Rien en cours de lecture';

  @override
  String get nothingPlayingBody =>
      'Choisissez un morceau dans la bibliothèque.';

  @override
  String get playerPlay => 'Lecture';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerNext => 'Suivant';

  @override
  String get playerPrevious => 'Précédent';

  @override
  String get playerShuffle => 'Aléatoire';

  @override
  String get playerRepeatOff => 'Répétition désactivée';

  @override
  String get playerRepeatAll => 'Répéter la file';

  @override
  String get playerRepeatOne => 'Répéter le morceau';

  @override
  String get playerClose => 'Fermer le lecteur';

  @override
  String get playerOpen => 'Ouvrir le lecteur';

  @override
  String trackSkipped(String title) {
    return '« $title » est introuvable : morceau suivant.';
  }

  @override
  String get trackActionPlayNext => 'Lire ensuite';

  @override
  String get trackActionAddToQueue => 'Ajouter à la fin';

  @override
  String addedPlayNext(String title) {
    return '« $title » sera lu ensuite.';
  }

  @override
  String addedToQueue(String title) {
    return '« $title » ajouté à la file.';
  }

  @override
  String get openMenu => 'Ouvrir le menu';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get favoriteAdd => 'Ajouter aux favoris';

  @override
  String get favoriteRemove => 'Retirer des favoris';

  @override
  String favoriteAdded(String title) {
    return '« $title » ajouté aux favoris.';
  }

  @override
  String favoriteRemoved(String title) {
    return '« $title » retiré des favoris.';
  }

  @override
  String get favoriteError => 'Impossible de modifier les favoris.';

  @override
  String get favoritesHeroLabel => 'Coup de cœur';

  @override
  String get favoritesHeroTitle => 'Morceaux favoris';

  @override
  String get favoritesEmpty => 'Aucun favori';

  @override
  String get favoritesEmptyBody =>
      'Touchez ♡ sur un morceau pour le retrouver ici.';

  @override
  String get playAll => 'Tout lire';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get playlistsEmpty => 'Aucune playlist';

  @override
  String get playlistsEmptyBody =>
      'Créez-en une avec « Nouvelle », puis ajoutez-y des morceaux depuis leur menu ⋮.';

  @override
  String get playlistNew => 'Nouvelle';

  @override
  String get playlistNewTitle => 'Nouvelle playlist';

  @override
  String get playlistNameLabel => 'Nom';

  @override
  String get playlistCreate => 'Créer';

  @override
  String get playlistRename => 'Renommer';

  @override
  String get playlistDelete => 'Supprimer';

  @override
  String playlistDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get playlistDeleteBody =>
      'Les morceaux restent dans votre bibliothèque.';

  @override
  String get playlistLabel => 'Playlist';

  @override
  String get playlistSystemLabel => 'Playlist automatique';

  @override
  String get playlistOptions => 'Options de la playlist';

  @override
  String playlistPlay(String name) {
    return 'Lire « $name »';
  }

  @override
  String get recentlyAdded => 'Récemment ajoutés';

  @override
  String get recentlyAddedEmpty => 'Aucun morceau pour l\'instant';

  @override
  String get playlistEmpty => 'Playlist vide';

  @override
  String get playlistEmptyBody =>
      'Ajoutez des morceaux depuis leur menu ⋮, ou sélectionnez-en plusieurs d\'un appui long.';

  @override
  String get playlistNotFound => 'Playlist introuvable';

  @override
  String get playlistError => 'Impossible de modifier la playlist.';

  @override
  String get trackActionAddToPlaylist => 'Ajouter à une playlist';

  @override
  String get trackActionRemoveFromPlaylist => 'Retirer de la playlist';

  @override
  String playlistTrackRemoved(String title) {
    return '« $title » retiré de la playlist.';
  }

  @override
  String addedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés à « $name ».',
      one: '1 morceau ajouté à « $name ».',
      zero: 'Aucun morceau ajouté à « $name ».',
    );
    return '$_temp0';
  }

  @override
  String get duplicateTitle => 'Déjà dans la playlist';

  @override
  String duplicateSingleBody(String title, String name) {
    return '« $title » est déjà dans « $name ». L\'ajouter quand même ?';
  }

  @override
  String duplicateManyBody(int count, int total, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux sur $total sont déjà dans « $name ».',
      one: '1 morceau sur $total est déjà dans « $name ».',
    );
    return '$_temp0';
  }

  @override
  String get duplicateAddAnyway => 'Ajouter quand même';

  @override
  String get duplicateSkip => 'Ignorer les doublons';

  @override
  String selectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get selectionClear => 'Annuler la sélection';

  @override
  String get reorderHandle => 'Déplacer';

  @override
  String get queueTitle => 'File d\'attente';

  @override
  String get queueNowPlaying => 'En cours';

  @override
  String get queueUpNext => 'À suivre';

  @override
  String queueRemaining(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres restants',
      one: '1 titre restant',
      zero: 'Aucun titre restant',
    );
    return '$_temp0 • $duration';
  }

  @override
  String get queuePlayingLabel => 'Lecture';

  @override
  String queueCurrentSubtitle(String artist) {
    return 'En cours • $artist';
  }

  @override
  String get queueEmpty => 'File d\'attente vide';

  @override
  String get queueEmptyBody =>
      'Lancez un morceau, un album ou une playlist pour la remplir.';

  @override
  String get queueUpNextEmpty => 'Rien à suivre';

  @override
  String get queueUpNextEmptyBody =>
      'Ajoutez des morceaux avec « Lire ensuite » ou « Ajouter à la fin ».';

  @override
  String get queueRemove => 'Retirer de la file';

  @override
  String queueRemoved(String title) {
    return '« $title » retiré de la file.';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get queueClear => 'Vider la suite';

  @override
  String get queueClearTitle => 'Vider la suite ?';

  @override
  String get queueClearBody =>
      'Les morceaux à suivre seront retirés. Le morceau en cours continue.';

  @override
  String get queueClearConfirm => 'Vider';

  @override
  String get queueSaveAsPlaylist => 'Enregistrer comme playlist';

  @override
  String queueSaved(String name) {
    return 'File enregistrée dans « $name ».';
  }

  @override
  String get queueOptions => 'Options de la file';

  @override
  String collectionPlayNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux seront lus ensuite.',
      one: '1 morceau sera lu ensuite.',
    );
    return '$_temp0';
  }

  @override
  String collectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés à la file.',
      one: '1 morceau ajouté à la file.',
    );
    return '$_temp0';
  }

  @override
  String get collectionQueueOptions => 'Options de file';

  @override
  String get searchTitle => 'Rechercher';

  @override
  String get searchHint => 'Titres, artistes, albums…';

  @override
  String get searchClear => 'Effacer';

  @override
  String searchCategoryAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String searchCategoryTracks(int count) {
    return 'Morceaux ($count)';
  }

  @override
  String searchCategoryAlbums(int count) {
    return 'Albums ($count)';
  }

  @override
  String searchCategoryArtists(int count) {
    return 'Artistes ($count)';
  }

  @override
  String get searchRecent => 'Recherches récentes';

  @override
  String get searchClearHistory => 'Tout effacer';

  @override
  String get searchRemoveRecent => 'Supprimer de l\'historique';

  @override
  String get searchStartTitle => 'Recherchez dans votre musique';

  @override
  String get searchStartBody =>
      'Titres, artistes et albums, sans vous soucier des accents.';

  @override
  String searchNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchNoResultsFiltered =>
      'Des filtres sont actifs : essayez de les retirer.';

  @override
  String get filtersTitle => 'Filtres';

  @override
  String get filterGenre => 'Genre';

  @override
  String get filterDuration => 'Durée';

  @override
  String get durationAny => 'Toutes';

  @override
  String get durationShort => 'Moins de 3 min';

  @override
  String get durationMedium => '3 à 6 min';

  @override
  String get durationLong => 'Plus de 6 min';

  @override
  String get filterFolder => 'Dossier';

  @override
  String get filterFavoritesOnly => 'Favoris uniquement';

  @override
  String get filtersReset => 'Réinitialiser';

  @override
  String get filtersApply => 'Appliquer';

  @override
  String get filtersNoMatch => 'Aucun morceau ne correspond aux filtres.';

  @override
  String get navHistory => 'Historique';

  @override
  String get historyEmpty => 'Aucune écoute pour l\'instant';

  @override
  String get historyEmptyBody =>
      'Les morceaux écoutés au moins 30 secondes apparaîtront ici.';

  @override
  String get historyToday => 'Aujourd\'hui';

  @override
  String get historyYesterday => 'Hier';

  @override
  String get historyClear => 'Effacer l\'historique';

  @override
  String get historyClearTitle => 'Effacer l\'historique ?';

  @override
  String get historyClearBody =>
      'Toutes les écoutes seront supprimées. Vos morceaux restent dans la bibliothèque.';

  @override
  String get historyCleared => 'Historique effacé';

  @override
  String historyRemoved(String title) {
    return '« $title » retiré de l\'historique';
  }

  @override
  String get historyMenu => 'Options de l\'historique';

  @override
  String get recentlyPlayed => 'Récemment écoutés';

  @override
  String get recentlyPlayedEmpty => 'Aucun morceau écouté pour l\'instant';

  @override
  String get mostPlayed => 'Plus écoutés';

  @override
  String playCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count écoutes',
      one: '1 écoute',
    );
    return '$_temp0';
  }

  @override
  String get navStats => 'Statistiques';

  @override
  String get statsPeriodDay => 'Jour';

  @override
  String get statsPeriodWeek => 'Semaine';

  @override
  String get statsPeriodMonth => 'Mois';

  @override
  String get statsPeriodYear => 'Année';

  @override
  String get statsPeriodAll => 'Tout';

  @override
  String get statsThisWeek => 'Cette semaine';

  @override
  String get statsLastWeek => 'La semaine dernière';

  @override
  String statsWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String get statsThisMonth => 'Ce mois-ci';

  @override
  String get statsThisYear => 'Cette année';

  @override
  String get statsAllTime => 'Depuis le début';

  @override
  String get statsPrevious => 'Période précédente';

  @override
  String get statsNext => 'Période suivante';

  @override
  String get statsListened => 'Temps d\'écoute';

  @override
  String get statsPlays => 'Écoutes';

  @override
  String get statsByDuration => 'Durée';

  @override
  String get statsTop => 'Classement';

  @override
  String get statsEmpty => 'Aucune écoute sur cette période';

  @override
  String get statsEmptyBody =>
      'Écoutez au moins 30 secondes d\'un morceau : vos statistiques apparaîtront ici.';

  @override
  String statsChartValue(String label, int minutes) {
    return '$label : $minutes min';
  }

  @override
  String get trackActionShare => 'Partager';

  @override
  String get trackActionHide => 'Masquer de la bibliothèque';

  @override
  String hiddenTrack(String title) {
    return '« $title » masqué.';
  }

  @override
  String hiddenTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux masqués.',
      one: '1 morceau masqué.',
    );
    return '$_temp0';
  }

  @override
  String get shareError => 'Impossible de partager ce fichier.';

  @override
  String addedPlayNextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux seront lus ensuite.',
      one: '1 morceau sera lu ensuite.',
    );
    return '$_temp0';
  }

  @override
  String addedToQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés à la file.',
      one: '1 morceau ajouté à la file.',
    );
    return '$_temp0';
  }

  @override
  String favoritesAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés aux favoris.',
      one: '1 morceau ajouté aux favoris.',
    );
    return '$_temp0';
  }

  @override
  String favoritesRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux retirés des favoris.',
      one: '1 morceau retiré des favoris.',
    );
    return '$_temp0';
  }

  @override
  String get selectionFavorites => 'Favoris';

  @override
  String get hiddenTracksTitle => 'Morceaux masqués';

  @override
  String get hiddenTracksEmpty => 'Aucun morceau masqué';

  @override
  String get hiddenTracksEmptyBody =>
      'Les morceaux masqués depuis le menu ⋮ d\'un morceau apparaissent ici.';

  @override
  String get unhide => 'Réafficher';

  @override
  String unhiddenTrack(String title) {
    return '« $title » réaffiché.';
  }

  @override
  String get settingsLibraryLabel => 'Bibliothèque';

  @override
  String get trackActionDelete => 'Supprimer';

  @override
  String deleteTrackTitle(String title) {
    return 'Supprimer définitivement « $title » ?';
  }

  @override
  String deleteTracksTitle(int count) {
    return 'Supprimer définitivement $count morceaux ?';
  }

  @override
  String get deleteTracksBody =>
      'Les fichiers seront effacés du téléphone, avec leurs écoutes. Cette action est irréversible.';

  @override
  String get deleteConfirm => 'Supprimer';

  @override
  String deletedTrack(String title) {
    return '« $title » supprimé.';
  }

  @override
  String deletedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux supprimés.',
      one: '1 morceau supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get deleteError => 'Impossible de supprimer ce fichier.';

  @override
  String get equalizerTitle => 'Égaliseur';

  @override
  String get equalizerEnabled => 'Égaliseur activé';

  @override
  String get equalizerUnsupported =>
      'L\'égaliseur n\'est pas disponible sur cet appareil.';

  @override
  String get equalizerPresets => 'Profils sonores';

  @override
  String get equalizerPresetCustom => 'Personnalisé';

  @override
  String get equalizerPresetBassBoost => 'Bass Boost';

  @override
  String get equalizerPresetElectro => 'Électro';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetAcoustic => 'Acoustique';

  @override
  String get equalizerPresetVocal => 'Vocal';

  @override
  String get equalizerPresetClassical => 'Classique';

  @override
  String get equalizerReset => 'Remettre à 0 dB';

  @override
  String get equalizerError => 'Réglage de l\'égaliseur non appliqué.';

  @override
  String get sleepTimerTitle => 'Minuteur de sommeil';

  @override
  String get sleepTimerOffBody =>
      'Choisissez quand arrêter la lecture. Le volume baisse doucement avant l\'arrêt.';

  @override
  String get sleepTimerEndOfTrack => 'Fin du morceau';

  @override
  String get sleepTimerCustom => 'Personnalisé';

  @override
  String sleepTimerRemaining(String time) {
    return 'Arrêt de la lecture dans $time';
  }

  @override
  String get sleepTimerEndOfTrackActive =>
      'Arrêt de la lecture à la fin du morceau';

  @override
  String get sleepTimerCancel => 'Annuler le minuteur';

  @override
  String get sleepTimerCustomTitle => 'Durée du minuteur';

  @override
  String get sleepTimerStart => 'Démarrer';

  @override
  String sleepTimerBadge(String time) {
    return 'Minuteur de sommeil : $time';
  }

  @override
  String get settingsAudioLabel => 'Audio';

  @override
  String get emptyLibraryBodyAll =>
      'Copiez des fichiers audio sur votre appareil (dossier Musique ou Téléchargements, par exemple), puis tirez vers le bas pour actualiser.';

  @override
  String get settingsMinDurationTitle => 'Durée minimale des morceaux';

  @override
  String get settingsMinDurationBody =>
      'Les fichiers plus courts sont ignorés.';

  @override
  String get settingsMinDurationNone => 'Aucune';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get excludedFoldersTitle => 'Dossiers exclus';

  @override
  String excludedFoldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers',
      one: '1 dossier',
      zero: 'Aucun',
    );
    return '$_temp0';
  }

  @override
  String get excludedFoldersBody =>
      'La musique de ces dossiers n\'apparaît pas dans la bibliothèque. Les fichiers restent sur l\'appareil.';

  @override
  String get excludedFoldersEmpty => 'Aucun dossier exclu';

  @override
  String get excludedFoldersEmptyBody =>
      'Excluez par exemple les notes vocales ou les enregistrements d\'appels.';

  @override
  String get excludedFoldersAdd => 'Exclure un dossier';

  @override
  String get excludedFoldersRemove => 'Ne plus exclure';

  @override
  String get excludedFoldersPickerEmpty =>
      'Aucun autre dossier ne contient de musique.';

  @override
  String get settingsError => 'Réglage non enregistré.';

  @override
  String get settingsAboutLabel => 'À propos';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }
}
