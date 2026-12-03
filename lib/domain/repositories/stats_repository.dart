import 'package:melodix/domain/entities/listening_stats.dart';

/// Statistiques d'écoute, calculées par requêtes SQL agrégées sur
/// l'historique. Les flux réémettent à chaque nouvelle écoute.
///
/// Les implémentations lèvent ou émettent uniquement des `Failure`.
abstract interface class StatsRepository {
  /// Date de la première écoute (`null` si l'historique est vide).
  Stream<DateTime?> watchFirstListen();

  /// Totaux de la fenêtre et temps d'écoute de chaque intervalle.
  Stream<ListeningSummary> watchSummary(StatsWindow window);

  /// Les [limit] premiers de [category] sur [range], selon [metric].
  Stream<List<TopItem>> watchTop(
    TopCategory category,
    StatsRange range, {
    TopMetric metric,
    int limit,
  });
}
