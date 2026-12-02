// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Melodix';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get retry => 'Retry';

  @override
  String get navLibrary => 'Library';

  @override
  String get libraryTabTracks => 'Songs';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabArtists => 'Artists';

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String trackCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString songs',
      one: '1 song',
      zero: 'No songs',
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
      zero: 'No albums',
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
      other: '$countString artists',
      one: '1 artist',
      zero: 'No artists',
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
  String get permissionTitle => 'Access your music';

  @override
  String get permissionBody =>
      'Melodix reads the audio files on your device to build your library. Everything stays on your device: nothing is uploaded.';

  @override
  String get permissionGrant => 'Allow access';

  @override
  String get permissionDeniedBody =>
      'Without this access, Melodix cannot show your music.';

  @override
  String get permissionPermanentlyDeniedBody =>
      'Access was denied. Allow access to audio files in the app settings, then come back here.';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get scanListing => 'Looking for audio files…';

  @override
  String scanReading(int processed, int total) {
    final intl.NumberFormat processedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String processedString = processedNumberFormat.format(processed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Reading files: $processedString / $totalString';
  }

  @override
  String get scanFinishing => 'Finishing…';

  @override
  String get scanFailed => 'The library scan failed.';

  @override
  String scanLastAt(String date) {
    return 'Last scan: $date';
  }

  @override
  String get scanNever => 'Library not scanned yet';

  @override
  String get scanFull => 'Full scan';

  @override
  String get scanFullHint => 'Rereads every file and removes missing ones.';

  @override
  String unavailableCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString unavailable files',
      one: '1 unavailable file',
    );
    return '$_temp0';
  }

  @override
  String get emptyLibraryTitle => 'No music found';

  @override
  String emptyLibraryBody(int seconds) {
    return 'Copy audio files to your device (for example to the Music or Download folder), then pull down to refresh. Files shorter than $seconds seconds are ignored.';
  }

  @override
  String get sortTooltip => 'Sort';

  @override
  String get sortTitle => 'Sort by';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get sortFieldTitle => 'Title';

  @override
  String get sortFieldArtist => 'Artist';

  @override
  String get sortFieldAlbum => 'Album';

  @override
  String get sortFieldDateAdded => 'Date added';

  @override
  String get sortFieldDuration => 'Duration';

  @override
  String get sortFieldYear => 'Year';

  @override
  String get sortFieldName => 'Name';

  @override
  String get sortFieldTrackCount => 'Number of songs';

  @override
  String get moreActions => 'More actions';

  @override
  String get trackActionGoToAlbum => 'Go to album';

  @override
  String get trackActionGoToArtist => 'Go to artist';

  @override
  String get trackActionDetails => 'Details';

  @override
  String get trackUnavailable => 'File unavailable';

  @override
  String get detailsFormat => 'Format';

  @override
  String get detailsBitrate => 'Bitrate';

  @override
  String get detailsDuration => 'Duration';

  @override
  String get detailsSize => 'Size';

  @override
  String get detailsTrackNumber => 'Track';

  @override
  String get detailsDiscNumber => 'Disc';

  @override
  String get detailsYear => 'Year';

  @override
  String get detailsGenre => 'Genre';

  @override
  String get detailsDateAdded => 'Added on';

  @override
  String get detailsDateModified => 'Modified on';

  @override
  String get detailsLocation => 'Location';

  @override
  String bitrateValue(int kbps) {
    final intl.NumberFormat kbpsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kbpsString = kbpsNumberFormat.format(kbps);

    return '$kbpsString kbps';
  }

  @override
  String sizeMegabytes(double size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString MB';
  }

  @override
  String discNumber(int number) {
    return 'Disc $number';
  }

  @override
  String get albumNotFound => 'This album is no longer in the library.';

  @override
  String get artistNotFound => 'This artist is no longer in the library.';

  @override
  String get back => 'Back';

  @override
  String get alphabetIndex => 'Alphabetical index';

  @override
  String get nowPlayingTitle => 'Now playing';

  @override
  String get nothingPlaying => 'Nothing playing';

  @override
  String get nothingPlayingBody => 'Pick a song from your library.';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerNext => 'Next';

  @override
  String get playerPrevious => 'Previous';

  @override
  String get playerShuffle => 'Shuffle';

  @override
  String get playerRepeatOff => 'Repeat off';

  @override
  String get playerRepeatAll => 'Repeat queue';

  @override
  String get playerRepeatOne => 'Repeat song';

  @override
  String get playerClose => 'Close player';

  @override
  String get playerOpen => 'Open player';

  @override
  String trackSkipped(String title) {
    return '“$title” could not be found: skipping.';
  }

  @override
  String get trackActionPlayNext => 'Play next';

  @override
  String get trackActionAddToQueue => 'Add to queue';

  @override
  String addedPlayNext(String title) {
    return '“$title” will play next.';
  }

  @override
  String addedToQueue(String title) {
    return '“$title” added to the queue.';
  }

  @override
  String get openMenu => 'Open menu';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String favoriteAdded(String title) {
    return '“$title” added to favorites.';
  }

  @override
  String favoriteRemoved(String title) {
    return '“$title” removed from favorites.';
  }

  @override
  String get favoriteError => 'Could not update favorites.';

  @override
  String get favoritesHeroLabel => 'Loved';

  @override
  String get favoritesHeroTitle => 'Favorite tracks';

  @override
  String get favoritesEmpty => 'No favorites yet';

  @override
  String get favoritesEmptyBody => 'Tap ♡ on a track to find it here.';

  @override
  String get playAll => 'Play all';
}
