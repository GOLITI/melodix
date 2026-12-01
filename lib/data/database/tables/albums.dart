import 'package:drift/drift.dart';

import 'package:melodix/data/database/tables/artists.dart';

/// Albums, uniques par couple (titre, artiste).
///
/// La suppression d'un artiste encore référencé est refusée (`RESTRICT`) :
/// le nettoyage des orphelins est explicite, jamais en cascade.
@DataClassName('AlbumRow')
class Albums extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get artistId =>
      integer().references(Artists, #id, onDelete: KeyAction.restrict)();
  IntColumn get year => integer().nullable()();
  TextColumn get artworkPath => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {title, artistId},
  ];
}
