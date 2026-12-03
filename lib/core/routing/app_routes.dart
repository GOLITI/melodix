/// Chemins de navigation de l'application.
abstract final class AppRoutes {
  static const String library = '/library';
  static const String settings = '/settings';
  static const String hiddenTracks = '$settings/hidden';
  static const String excludedFolders = '$settings/excluded-folders';
  static const String nowPlaying = '/now-playing';
  static const String queue = '/queue';
  static const String equalizer = '/equalizer';
  static const String favorites = '$library/favorites';
  static const String search = '$library/search';
  static const String playlists = '$library/playlists';
  static const String recentlyAdded = '$playlists/recent';
  static const String recentlyPlayed = '$playlists/recently-played';
  static const String mostPlayed = '$playlists/most-played';
  static const String history = '$library/history';
  static const String stats = '$library/stats';
  static const String playlistParam = 'playlistId';

  static String playlist(int playlistId) => '$playlists/$playlistId';

  static const String albumParam = 'albumId';
  static const String artistParam = 'artistId';

  static String album(int albumId) => '$library/album/$albumId';

  static String artist(int artistId) => '$library/artist/$artistId';
}
