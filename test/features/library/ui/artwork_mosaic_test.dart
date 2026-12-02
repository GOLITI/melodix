import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/library/ui/widgets/artwork_mosaic.dart';

void main() {
  Future<void> pumpMosaic(WidgetTester tester, ArtworkMosaic mosaic) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: mosaic)),
        ),
      );

  testWidgets('pastille : aucune icône de remplacement derrière', (
    tester,
  ) async {
    for (final paths in [
      <String?>[],
      <String?>[null],
      <String?>[null, null, null, null],
    ]) {
      await pumpMosaic(
        tester,
        ArtworkMosaic(paths: paths, size: 96, badge: Icons.favorite),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.queue_music), findsNothing, reason: '$paths');
    }
  });

  testWidgets('sans pastille : icône de remplacement si pas de pochette', (
    tester,
  ) async {
    await pumpMosaic(tester, const ArtworkMosaic(paths: [null], size: 56));

    expect(find.byIcon(Icons.queue_music), findsOneWidget);
  });
}
