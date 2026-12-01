import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/library_sort.dart';

/// Mise en forme des valeurs de la bibliothèque pour l'affichage.
abstract final class LibraryFormat {
  /// Durée d'un morceau : `3:07` ou `1:02:07`.
  static String trackDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
        : '$minutes:$seconds';
  }

  /// Durée totale : `1 h 14 min` ou `42 min`.
  static String totalDuration(Duration duration, AppLocalizations l10n) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return l10n.durationHoursMinutes(hours, minutes);
    }
    return l10n.durationMinutes(
      minutes == 0 && duration > Duration.zero ? 1 : minutes,
    );
  }

  static String artist(String name, AppLocalizations l10n) =>
      name.isEmpty ? l10n.unknownArtist : name;

  static String album(String title, AppLocalizations l10n) =>
      title.isEmpty ? l10n.unknownAlbum : title;

  static String dateTime(DateTime value, BuildContext context) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
          .add_Hm()
          .format(value);

  static String fileSize(int bytes, AppLocalizations l10n) =>
      l10n.sizeMegabytes((bytes / (1024 * 1024) * 10).round() / 10);

  static String trackSortField(TrackSortField field, AppLocalizations l10n) =>
      switch (field) {
        TrackSortField.title => l10n.sortFieldTitle,
        TrackSortField.artist => l10n.sortFieldArtist,
        TrackSortField.album => l10n.sortFieldAlbum,
        TrackSortField.dateAdded => l10n.sortFieldDateAdded,
        TrackSortField.duration => l10n.sortFieldDuration,
      };

  static String albumSortField(AlbumSortField field, AppLocalizations l10n) =>
      switch (field) {
        AlbumSortField.title => l10n.sortFieldTitle,
        AlbumSortField.artist => l10n.sortFieldArtist,
        AlbumSortField.year => l10n.sortFieldYear,
      };

  static String artistSortField(ArtistSortField field, AppLocalizations l10n) =>
      switch (field) {
        ArtistSortField.name => l10n.sortFieldName,
        ArtistSortField.trackCount => l10n.sortFieldTrackCount,
      };

  /// Chiffres à chasse fixe : les durées restent alignées en colonne.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];
}
