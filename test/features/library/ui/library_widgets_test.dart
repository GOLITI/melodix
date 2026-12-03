import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_action_registry.dart';
import 'package:melodix/features/library/ui/track_actions/track_actions_sheet.dart';
import 'package:melodix/features/library/ui/widgets/library_format.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/library_fakes.dart';

void main() {
  testWidgets('feuille d’actions : actions triées et extensibles', (
    tester,
  ) async {
    final selected = <String>[];
    final fakes = AppFakes(
      library: FakeLibraryRepository(tracks: [buildTrack(title: 'Solo')]),
    );
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...fakes.overrides,
          trackActionsProvider.overrideWithValue([
            TrackAction(
              id: 'test.second',
              order: 2,
              icon: Icons.star,
              label: (_) => 'Deuxième',
              onSelected: (_, track, _) => selected.add(track.title),
            ),
            TrackAction(
              id: 'test.hidden',
              order: 3,
              icon: Icons.block,
              label: (_) => 'Masquée',
              isVisible: (_, _) => false,
              onSelected: (_, _, _) {},
            ),
          ]),
        ],
        child: const _ActionsHost(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Deuxième'), findsOneWidget);
    expect(find.text('Masquée'), findsNothing);
    await tester.tap(find.text('Deuxième'));
    await tester.pumpAndSettle();
    expect(selected, ['Solo']);
    expect(find.text('Deuxième'), findsNothing);
  });

  testWidgets('formats de durée, de taille et libellés de repli', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(LibraryFormat.trackDuration(const Duration(seconds: 65)), '1:05');
    expect(
      LibraryFormat.trackDuration(const Duration(hours: 1, seconds: 7)),
      '1:00:07',
    );
    expect(
      LibraryFormat.totalDuration(const Duration(hours: 1, minutes: 14), l10n),
      '1 h 14 min',
    );
    expect(
      LibraryFormat.totalDuration(const Duration(seconds: 20), l10n),
      '1 min',
    );
    expect(LibraryFormat.fileSize(5 * 1024 * 1024, l10n), '5 Mo');
    expect(LibraryFormat.artist('', l10n), 'Artiste inconnu');
    expect(LibraryFormat.album('', l10n), 'Album inconnu');
  });
}

class _ActionsHost extends StatelessWidget {
  const _ActionsHost();

  @override
  Widget build(BuildContext context) => MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              showTrackActionsSheet(context, buildTrack(title: 'Solo')),
          child: const Text('Ouvrir'),
        ),
      ),
    ),
  );
}
