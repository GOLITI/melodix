import 'package:melodix/data/repositories/stats_repository_impl.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stats_controllers.g.dart';

/// Période affichée : [period], décalée de [offset] périodes (0 : en cours).
typedef StatsSelection = ({StatsPeriod period, int offset});

/// Classement affiché.
typedef TopSelection = ({TopCategory category, TopMetric metric});

/// Horloge des statistiques (remplacée dans les tests).
@Riverpod(keepAlive: true)
DateTime Function() statsClock(Ref ref) => DateTime.now;

/// Choix de la période et navigation ◀ ▶.
@riverpod
class StatsSelectionController extends _$StatsSelectionController {
  @override
  StatsSelection build() => (period: StatsPeriod.week, offset: 0);

  void select(StatsPeriod period) => state = (period: period, offset: 0);

  void previous() => state = (period: state.period, offset: state.offset - 1);

  /// Période suivante, jamais au-delà de la période en cours.
  void next() {
    if (state.offset < 0) {
      state = (period: state.period, offset: state.offset + 1);
    }
  }
}

/// Choix du classement : catégorie et critère.
@riverpod
class TopSelectionController extends _$TopSelectionController {
  @override
  TopSelection build() =>
      (category: TopCategory.tracks, metric: TopMetric.plays);

  void category(TopCategory category) =>
      state = (category: category, metric: state.metric);

  void metric(TopMetric metric) =>
      state = (category: state.category, metric: metric);
}

/// Date de la première écoute (période « Tout »).
@riverpod
Stream<DateTime?> firstListen(Ref ref) =>
    ref.watch(statsRepositoryProvider).watchFirstListen();

/// Fenêtre de dates de la période choisie.
@riverpod
Future<StatsWindow> statsWindow(Ref ref) async {
  final selection = ref.watch(statsSelectionControllerProvider);
  final now = ref.watch(statsClockProvider)();
  final firstListen = selection.period == StatsPeriod.all
      ? await ref.watch(firstListenProvider.future)
      : null;
  return StatsWindow.of(
    selection.period,
    now,
    offset: selection.offset,
    firstListen: firstListen,
  );
}

/// Totaux et graphique de la période choisie.
@riverpod
Stream<ListeningSummary> statsSummary(Ref ref) async* {
  final window = await ref.watch(statsWindowProvider.future);
  yield* ref.watch(statsRepositoryProvider).watchSummary(window);
}

/// Classement de la période choisie.
@riverpod
Stream<List<TopItem>> statsTop(Ref ref) async* {
  final window = await ref.watch(statsWindowProvider.future);
  final selection = ref.watch(topSelectionControllerProvider);
  yield* ref
      .watch(statsRepositoryProvider)
      .watchTop(selection.category, window.range, metric: selection.metric);
}
