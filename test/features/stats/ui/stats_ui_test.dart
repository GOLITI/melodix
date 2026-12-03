import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/domain/entities/listening_stats.dart';
import 'package:melodix/features/library/ui/album_detail_screen.dart';
import 'package:melodix/features/library/ui/artist_detail_screen.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';
import '../../../helpers/stats_fakes.dart';

void main() {
  final tracks = [
    buildTrack(title: 'Alpha', artistName: 'Daft Punk', path: '/m/a.mp3'),
    buildTrack(
      id: 2,
      title: 'Beta',
      artistName: 'Joe Dassin',
      path: '/m/b.mp3',
    ),
  ];
  var plays = 12;

  ListeningSummary summary(StatsWindow window) => ListeningSummary.fromBuckets(
    window,
    listened: const Duration(hours: 1, minutes: 5),
    plays: plays,
    listenedByBucket: {window.bucketStarts.first: const Duration(minutes: 30)},
  );

  List<TopItem> top(TopCategory category, TopMetric metric) {
    final items = switch (category) {
      TopCategory.tracks => [
        TopItem(
          id: 1,
          title: 'Alpha',
          subtitle: 'Daft Punk',
          plays: 5,
          listened: const Duration(minutes: 20),
          track: tracks[0],
        ),
        TopItem(
          id: 2,
          title: 'Beta',
          subtitle: 'Joe Dassin',
          plays: 3,
          listened: const Duration(minutes: 45),
          track: tracks[1],
        ),
      ],
      TopCategory.artists => [
        const TopItem(
          id: 1,
          title: 'Daft Punk',
          plays: 5,
          listened: Duration(minutes: 20),
        ),
      ],
      TopCategory.albums => [
        const TopItem(
          id: 1,
          title: 'Discovery',
          subtitle: 'Daft Punk',
          plays: 5,
          listened: Duration(minutes: 20),
        ),
      ],
    };
    return metric == TopMetric.duration && category == TopCategory.tracks
        ? items.reversed.toList()
        : items;
  }

  AppFakes fakesWith({FakeStatsRepository? stats}) => AppFakes(
    library: FakeLibraryRepository(
      tracks: tracks,
      albums: [buildAlbum(title: 'Discovery')],
      artists: [buildArtist(name: 'Daft Punk')],
    ),
    stats:
        stats ??
        FakeStatsRepository(
          firstListen: DateTime(2026, 3),
          summary: summary,
          top: top,
        ),
  );

  Future<void> openStats(
    WidgetTester tester,
    AppFakes fakes, {
    double width = 412,
  }) async {
    await pumpMelodixApp(tester, fakes, logicalWidth: width);
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistiques'));
    await tester.pumpAndSettle();
  }

  setUp(() => plays = 12);

  /// Fait défiler la liste jusqu'au classement.
  Future<void> showTop(WidgetTester tester) => tester.scrollUntilVisible(
    find.text('Beta'),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );

  /// Segment de catégorie du classement.
  Finder segment(String label) => find.descendant(
    of: find.byType(SegmentedButton<TopCategory>),
    matching: find.text(label),
  );

  /// Touche une puce de période (la rangée défile sur un écran étroit).
  Future<void> tapChip(WidgetTester tester, String label) async {
    final chip = find.widgetWithText(ChoiceChip, label);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  testWidgets('aucune écoute : état vide explicite', (tester) async {
    await openStats(tester, fakesWith(stats: FakeStatsRepository()));

    expect(find.text('Cette semaine'), findsOneWidget);
    expect(find.text('Aucune écoute sur cette période'), findsOneWidget);
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('résumé, graphique et classement de la semaine', (tester) async {
    final fakes = fakesWith();
    await openStats(tester, fakes);

    expect(find.text('1 h 5 min'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('lun.'), findsOneWidget);
    expect(
      fakes.stats.windows.last,
      StatsWindow.of(StatsPeriod.week, fakes.now),
    );

    await showTop(tester);
    expect(find.text('5 écoutes'), findsOneWidget);
    expect(find.text('3 écoutes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('périodes et navigation ◀ ▶', (tester) async {
    final fakes = fakesWith();
    await openStats(tester, fakes);

    IconButton next() => tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(next().onPressed, isNull);

    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('La semaine dernière'), findsOneWidget);
    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('Semaine du 16 nov. 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Période suivante'));
    await tester.pumpAndSettle();
    expect(find.text('La semaine dernière'), findsOneWidget);

    final expected = {
      'Jour': 'Aujourd\'hui',
      'Mois': 'Ce mois-ci',
      'Année': 'Cette année',
      'Tout': 'Depuis le début',
    };
    for (final MapEntry(key: chip, value: title) in expected.entries) {
      await tapChip(tester, chip);
      expect(find.text(title), findsOneWidget, reason: chip);
      expect(tester.takeException(), isNull, reason: chip);
    }
    expect(find.byTooltip('Période précédente'), findsNothing);
    expect(
      fakes.stats.windows.last,
      StatsWindow.of(
        StatsPeriod.all,
        fakes.now,
        firstListen: DateTime(2026, 3),
      ),
    );

    await tapChip(tester, 'Mois');
    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('Novembre 2026'), findsOneWidget);
    await tapChip(tester, 'Jour');
    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('Hier'), findsOneWidget);
    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('Mardi 1 décembre 2026'), findsOneWidget);
    await tapChip(tester, 'Année');
    await tester.tap(find.byTooltip('Période précédente'));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);
  });

  testWidgets('classement : critère, lecture d’un morceau', (tester) async {
    final fakes = fakesWith();
    await openStats(tester, fakes);
    await showTop(tester);

    await tester.tap(find.text('Durée'));
    await tester.pumpAndSettle();
    expect(find.text('45 min'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha')).dy),
    );

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(fakes.audioHandler.info.currentTrack, tracks[1]);
  });

  testWidgets('classement des artistes et des albums : ouverture', (
    tester,
  ) async {
    await openStats(tester, fakesWith());
    await showTop(tester);

    await tester.tap(segment('Albums'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discovery'));
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(segment('Artistes'));
    await tester.tap(segment('Artistes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daft Punk'));
    await tester.pumpAndSettle();
    expect(find.byType(ArtistDetailScreen), findsOneWidget);
  });

  testWidgets('mise à jour en temps réel après une nouvelle écoute', (
    tester,
  ) async {
    final fakes = fakesWith();
    await openStats(tester, fakes);
    expect(find.text('12'), findsOneWidget);

    plays = 13;
    fakes.stats.notify();
    await tester.pumpAndSettle();
    expect(find.text('13'), findsOneWidget);
  });

  testWidgets('erreur de calcul : état d’erreur', (tester) async {
    final stats = FakeStatsRepository()
      ..readError = const DatabaseFailure('base illisible');
    await openStats(tester, fakesWith(stats: stats));

    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('écran étroit (360 points) : aucun débordement', (tester) async {
    await openStats(tester, fakesWith(), width: 360);
    await showTop(tester);
    expect(tester.takeException(), isNull);
  });
}
