import 'package:drift/drift.dart';

import 'package:melodix/data/database/tables/tracks.dart';

/// Morceaux favoris. Un morceau retiré de la bibliothèque disparaît des
/// favoris (cascade).
@DataClassName('FavoriteRow')
class Favorites extends Table {
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {trackId};
}
