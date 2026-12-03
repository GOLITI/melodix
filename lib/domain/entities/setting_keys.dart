/// Clés des paramètres persistés.
abstract final class SettingKeys {
  static const String themePreference = 'theme_preference';

  /// Durée minimale (en secondes) d'un fichier indexé.
  static const String libraryMinDurationSeconds =
      'library_min_duration_seconds';

  /// Dossiers exclus de la bibliothèque (JSON versionné, voir
  /// `ExcludedFolders`).
  static const String libraryExcludedFolders = 'library_excluded_folders';

  /// Fin du dernier scan réussi, en millisecondes depuis l'epoch.
  static const String libraryLastScanAt = 'library_last_scan_at';

  static const String trackSort = 'library_track_sort';
  static const String albumSort = 'library_album_sort';
  static const String artistSort = 'library_artist_sort';

  /// Filtres des morceaux (JSON versionné, voir `TrackFilter`).
  static const String trackFilter = 'library_track_filter';

  /// Session de lecture restaurée au relancement (la file est dans
  /// `queue_items`).
  static const String playbackCurrentIndex = 'playback_current_index';
  static const String playbackPositionMs = 'playback_position_ms';
  static const String playbackShuffle = 'playback_shuffle';
  static const String playbackRepeatMode = 'playback_repeat_mode';

  /// Réglages de l'égaliseur (JSON versionné, voir `EqualizerSettings`).
  static const String equalizer = 'audio_equalizer';
}
