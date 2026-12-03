import 'package:melodix/data/database/app_database.dart';
import 'package:melodix/data/database/daos/stats_dao.dart';
import 'package:melodix/data/repositories/failure_guard.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/domain/repositories/stats_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stats_repository_impl.g.dart';

/// [StatsRepository] adossé à la base drift.
final class StatsRepositoryImpl implements StatsRepository {
  const StatsRepositoryImpl(this._dao);

  /// Taille des classements.
  static const int topLimit = 10;

  final StatsDao _dao;

  static const String _readError = 'Calcul des statistiques impossible';

  @override
  Stream<DateTime?> watchFirstListen() =>
      guardFailureStream(_readError, _dao.watchFirstListen());

  @override
  Stream<ListeningSummary> watchSummary(StatsWindow window) =>
      guardFailureStream(_readError, _dao.watchSummary(window));

  @override
  Stream<List<TopItem>> watchTop(
    TopCategory category,
    StatsRange range, {
    TopMetric metric = TopMetric.plays,
    int limit = topLimit,
  }) => guardFailureStream(
    _readError,
    _dao.watchTop(category, range, metric: metric, limit: limit),
  );
}

@Riverpod(keepAlive: true)
StatsRepository statsRepository(Ref ref) =>
    StatsRepositoryImpl(ref.watch(appDatabaseProvider).statsDao);
