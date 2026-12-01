import 'package:drift/drift.dart';

/// Playlists utilisateur. Les playlists système sont calculées par requête
/// et ne sont pas stockées ici. Un nom vide ou blanc est refusé.
@DataClassName('PlaylistRow')
class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<String> get customConstraints => ['CHECK (length(trim(name)) > 0)'];
}
