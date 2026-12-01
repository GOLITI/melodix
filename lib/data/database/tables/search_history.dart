import 'package:drift/drift.dart';

/// Recherches récentes. Une même requête n'apparaît qu'une fois : sa date est
/// mise à jour quand elle est relancée.
@DataClassName('SearchHistoryRow')
@TableIndex(name: 'idx_search_history_searched_at', columns: {#searchedAt})
class SearchHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get query => text().unique()();
  DateTimeColumn get searchedAt => dateTime()();
}
