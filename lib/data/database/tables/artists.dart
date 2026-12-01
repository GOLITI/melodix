import 'package:drift/drift.dart';

/// Artistes de la bibliothèque.
///
/// `name_normalized` contient le nom en minuscules et sans accents, utilisé
/// pour le tri et la recherche.
@DataClassName('ArtistRow')
@TableIndex(name: 'idx_artists_name_normalized', columns: {#nameNormalized})
class Artists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get nameNormalized => text()();
}
