/// Chemins de navigation de l'application.
abstract final class AppRoutes {
  static const String library = '/library';
  static const String settings = '/settings';
  static const String nowPlaying = '/now-playing';
  static const String favorites = '$library/favorites';

  static const String albumParam = 'albumId';
  static const String artistParam = 'artistId';

  static String album(int albumId) => '$library/album/$albumId';

  static String artist(int artistId) => '$library/artist/$artistId';
}
