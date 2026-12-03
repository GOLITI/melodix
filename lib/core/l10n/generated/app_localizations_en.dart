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

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get playlistsEmpty => 'No playlists yet';

  @override
  String get playlistsEmptyBody =>
      'Create one with “New”, then add tracks from their ⋮ menu.';

  @override
  String get playlistNew => 'New';

  @override
  String get playlistNewTitle => 'New playlist';

  @override
  String get playlistNameLabel => 'Name';

  @override
  String get playlistCreate => 'Create';

  @override
  String get playlistRename => 'Rename';

  @override
  String get playlistDelete => 'Delete';

  @override
  String playlistDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get playlistDeleteBody => 'The tracks stay in your library.';

  @override
  String get playlistLabel => 'Playlist';

  @override
  String get playlistSystemLabel => 'Smart playlist';

  @override
  String get playlistOptions => 'Playlist options';

  @override
  String playlistPlay(String name) {
    return 'Play “$name”';
  }

  @override
  String get recentlyAdded => 'Recently added';

  @override
  String get recentlyAddedEmpty => 'No tracks yet';

  @override
  String get playlistEmpty => 'Empty playlist';

  @override
  String get playlistEmptyBody =>
      'Add tracks from their ⋮ menu, or select several with a long press.';

  @override
  String get playlistNotFound => 'Playlist not found';

  @override
  String get playlistError => 'Could not update the playlist.';

  @override
  String get trackActionAddToPlaylist => 'Add to playlist';

  @override
  String get trackActionRemoveFromPlaylist => 'Remove from playlist';

  @override
  String playlistTrackRemoved(String title) {
    return '“$title” removed from the playlist.';
  }

  @override
  String addedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks added to “$name”.',
      one: '1 track added to “$name”.',
      zero: 'No tracks added to “$name”.',
    );
    return '$_temp0';
  }

  @override
  String get duplicateTitle => 'Already in the playlist';

  @override
  String duplicateSingleBody(String title, String name) {
    return '“$title” is already in “$name”. Add it anyway?';
  }

  @override
  String duplicateManyBody(int count, int total, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of $total tracks are already in “$name”.',
      one: '1 of $total tracks is already in “$name”.',
    );
    return '$_temp0';
  }

  @override
  String get duplicateAddAnyway => 'Add anyway';

  @override
  String get duplicateSkip => 'Skip duplicates';

  @override
  String selectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get selectionClear => 'Clear selection';

  @override
  String get reorderHandle => 'Move';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueNowPlaying => 'Now playing';

  @override
  String get queueUpNext => 'Up next';

  @override
  String queueRemaining(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks left',
      one: '1 track left',
      zero: 'No tracks left',
    );
    return '$_temp0 • $duration';
  }

  @override
  String get queuePlayingLabel => 'Playing';

  @override
  String queueCurrentSubtitle(String artist) {
    return 'Now playing • $artist';
  }

  @override
  String get queueEmpty => 'Queue is empty';

  @override
  String get queueEmptyBody =>
      'Play a track, an album or a playlist to fill it.';

  @override
  String get queueUpNextEmpty => 'Nothing up next';

  @override
  String get queueUpNextEmptyBody =>
      'Add tracks with “Play next” or “Add to queue”.';

  @override
  String get queueRemove => 'Remove from queue';

  @override
  String queueRemoved(String title) {
    return '“$title” removed from the queue.';
  }

  @override
  String get undo => 'Undo';

  @override
  String get queueClear => 'Clear up next';

  @override
  String get queueClearTitle => 'Clear up next?';

  @override
  String get queueClearBody =>
      'Upcoming tracks will be removed. The current track keeps playing.';

  @override
  String get queueClearConfirm => 'Clear';

  @override
  String get queueSaveAsPlaylist => 'Save as playlist';

  @override
  String queueSaved(String name) {
    return 'Queue saved to “$name”.';
  }

  @override
  String get queueOptions => 'Queue options';

  @override
  String collectionPlayNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks will play next.',
      one: '1 track will play next.',
    );
    return '$_temp0';
  }

  @override
  String collectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks added to the queue.',
      one: '1 track added to the queue.',
    );
    return '$_temp0';
  }

  @override
  String get collectionQueueOptions => 'Queue options';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Tracks, artists, albums…';

  @override
  String get searchClear => 'Clear';

  @override
  String searchCategoryAll(int count) {
    return 'All ($count)';
  }

  @override
  String searchCategoryTracks(int count) {
    return 'Tracks ($count)';
  }

  @override
  String searchCategoryAlbums(int count) {
    return 'Albums ($count)';
  }

  @override
  String searchCategoryArtists(int count) {
    return 'Artists ($count)';
  }

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear all';

  @override
  String get searchRemoveRecent => 'Remove from history';

  @override
  String get searchStartTitle => 'Search your music';

  @override
  String get searchStartBody =>
      'Tracks, artists and albums, accents don’t matter.';

  @override
  String searchNoResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchNoResultsFiltered =>
      'Filters are active: try removing them.';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filterGenre => 'Genre';

  @override
  String get filterDuration => 'Duration';

  @override
  String get durationAny => 'Any';

  @override
  String get durationShort => 'Under 3 min';

  @override
  String get durationMedium => '3 to 6 min';

  @override
  String get durationLong => 'Over 6 min';

  @override
  String get filterFolder => 'Folder';

  @override
  String get filterFavoritesOnly => 'Favorites only';

  @override
  String get filtersReset => 'Reset';

  @override
  String get filtersApply => 'Apply';

  @override
  String get filtersNoMatch => 'No tracks match the filters.';

  @override
  String get navHistory => 'History';

  @override
  String get historyEmpty => 'No listens yet';

  @override
  String get historyEmptyBody =>
      'Tracks played for at least 30 seconds will appear here.';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyClear => 'Clear history';

  @override
  String get historyClearTitle => 'Clear history?';

  @override
  String get historyClearBody =>
      'All listens will be deleted. Your tracks stay in the library.';

  @override
  String get historyCleared => 'History cleared';

  @override
  String historyRemoved(String title) {
    return '“$title” removed from history';
  }

  @override
  String get historyMenu => 'History options';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get recentlyPlayedEmpty => 'Nothing played yet';

  @override
  String get mostPlayed => 'Most played';

  @override
  String playCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String get navStats => 'Statistics';

  @override
  String get statsPeriodDay => 'Day';

  @override
  String get statsPeriodWeek => 'Week';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsPeriodAll => 'All';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsLastWeek => 'Last week';

  @override
  String statsWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get statsThisMonth => 'This month';

  @override
  String get statsThisYear => 'This year';

  @override
  String get statsAllTime => 'All time';

  @override
  String get statsPrevious => 'Previous period';

  @override
  String get statsNext => 'Next period';

  @override
  String get statsListened => 'Listening time';

  @override
  String get statsPlays => 'Plays';

  @override
  String get statsByDuration => 'Time';

  @override
  String get statsTop => 'Top';

  @override
  String get statsEmpty => 'No listens in this period';

  @override
  String get statsEmptyBody =>
      'Play a track for at least 30 seconds: your statistics will appear here.';

  @override
  String statsChartValue(String label, int minutes) {
    return '$label: $minutes min';
  }

  @override
  String get trackActionShare => 'Share';

  @override
  String get trackActionHide => 'Hide from library';

  @override
  String hiddenTrack(String title) {
    return '“$title” hidden.';
  }

  @override
  String hiddenTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks hidden.',
      one: '1 track hidden.',
    );
    return '$_temp0';
  }

  @override
  String get shareError => 'This file can\'t be shared.';

  @override
  String addedPlayNextCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks will play next.',
      one: '1 track will play next.',
    );
    return '$_temp0';
  }

  @override
  String addedToQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks added to the queue.',
      one: '1 track added to the queue.',
    );
    return '$_temp0';
  }

  @override
  String favoritesAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks added to favorites.',
      one: '1 track added to favorites.',
    );
    return '$_temp0';
  }

  @override
  String favoritesRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks removed from favorites.',
      one: '1 track removed from favorites.',
    );
    return '$_temp0';
  }

  @override
  String get selectionFavorites => 'Favorites';

  @override
  String get hiddenTracksTitle => 'Hidden tracks';

  @override
  String get hiddenTracksEmpty => 'No hidden tracks';

  @override
  String get hiddenTracksEmptyBody =>
      'Tracks hidden from a track\'s ⋮ menu appear here.';

  @override
  String get unhide => 'Show';

  @override
  String unhiddenTrack(String title) {
    return '“$title” is visible again.';
  }

  @override
  String get settingsLibraryLabel => 'Library';

  @override
  String get trackActionDelete => 'Delete';

  @override
  String deleteTrackTitle(String title) {
    return 'Permanently delete “$title”?';
  }

  @override
  String deleteTracksTitle(int count) {
    return 'Permanently delete $count tracks?';
  }

  @override
  String get deleteTracksBody =>
      'The files and their listening history will be erased from the phone. This can\'t be undone.';

  @override
  String get deleteConfirm => 'Delete';

  @override
  String deletedTrack(String title) {
    return '“$title” deleted.';
  }

  @override
  String deletedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks deleted.',
      one: '1 track deleted.',
    );
    return '$_temp0';
  }

  @override
  String get deleteError => 'This file can\'t be deleted.';

  @override
  String get equalizerTitle => 'Equalizer';

  @override
  String get equalizerEnabled => 'Equalizer on';

  @override
  String get equalizerUnsupported =>
      'The equalizer isn\'t available on this device.';

  @override
  String get equalizerPresets => 'Sound profiles';

  @override
  String get equalizerPresetCustom => 'Custom';

  @override
  String get equalizerPresetBassBoost => 'Bass Boost';

  @override
  String get equalizerPresetElectro => 'Electronic';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetAcoustic => 'Acoustic';

  @override
  String get equalizerPresetVocal => 'Vocal';

  @override
  String get equalizerPresetClassical => 'Classical';

  @override
  String get equalizerReset => 'Reset to 0 dB';

  @override
  String get equalizerError => 'Equalizer setting not applied.';

  @override
  String get sleepTimerTitle => 'Sleep timer';

  @override
  String get sleepTimerOffBody =>
      'Choose when to stop playback. The volume fades out gently before it stops.';

  @override
  String get sleepTimerEndOfTrack => 'End of track';

  @override
  String get sleepTimerCustom => 'Custom';

  @override
  String sleepTimerRemaining(String time) {
    return 'Playback stops in $time';
  }

  @override
  String get sleepTimerEndOfTrackActive =>
      'Playback stops at the end of the track';

  @override
  String get sleepTimerCancel => 'Cancel timer';

  @override
  String get sleepTimerCustomTitle => 'Timer duration';

  @override
  String get sleepTimerStart => 'Start';

  @override
  String sleepTimerBadge(String time) {
    return 'Sleep timer: $time';
  }

  @override
  String get settingsAudioLabel => 'Audio';

  @override
  String get emptyLibraryBodyAll =>
      'Copy audio files to your device (for example to the Music or Download folder), then pull down to refresh.';

  @override
  String get settingsMinDurationTitle => 'Minimum track length';

  @override
  String get settingsMinDurationBody => 'Shorter files are ignored.';

  @override
  String get settingsMinDurationNone => 'None';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get excludedFoldersTitle => 'Excluded folders';

  @override
  String excludedFoldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String get excludedFoldersBody =>
      'Music in these folders doesn\'t appear in the library. The files stay on your device.';

  @override
  String get excludedFoldersEmpty => 'No excluded folders';

  @override
  String get excludedFoldersEmptyBody =>
      'For example, exclude voice notes or call recordings.';

  @override
  String get excludedFoldersAdd => 'Exclude a folder';

  @override
  String get excludedFoldersRemove => 'Stop excluding';

  @override
  String get excludedFoldersPickerEmpty => 'No other folder contains music.';

  @override
  String get settingsError => 'Setting not saved.';

  @override
  String get settingsAboutLabel => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }
}
