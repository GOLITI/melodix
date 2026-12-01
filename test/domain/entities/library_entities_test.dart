import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/library_sort.dart';
import 'package:melodix/domain/entities/library_summary.dart';
import 'package:melodix/domain/entities/scan.dart';

import '../../helpers/library_fakes.dart';

void main() {
  group('LibrarySort', () {
    const fallback = LibrarySort(TrackSortField.title);

    LibrarySort<TrackSortField> parse(String? value) =>
        LibrarySort.fromStorageValue(
          value,
          fields: TrackSortField.values,
          fallback: fallback,
        );

    test('aller-retour avec la valeur persistée', () {
      const sort = LibrarySort(TrackSortField.duration, ascending: false);

      expect(sort.storageValue, 'duration:desc');
      expect(parse(sort.storageValue), sort);
      expect(
        parse('dateAdded:asc'),
        const LibrarySort(TrackSortField.dateAdded),
      );
    });

    test('une valeur absente ou invalide retombe sur le tri par défaut', () {
      for (final value in [null, '', 'title', 'inconnu:asc', 'title:haut']) {
        expect(parse(value), fallback, reason: '$value');
      }
    });

    test('copyWith modifie le critère ou le sens', () {
      expect(
        fallback.copyWith(ascending: false),
        const LibrarySort(TrackSortField.title, ascending: false),
      );
      expect(
        fallback.copyWith(field: TrackSortField.album),
        const LibrarySort(TrackSortField.album),
      );
      expect(
        fallback.hashCode,
        const LibrarySort(TrackSortField.title).hashCode,
      );
    });
  });

  group('AudioFileStamp', () {
    test('compare taille et date à la seconde près', () {
      final base = stamp(
        '/a.mp3',
        modified: DateTime(2026, 1, 1, 12, 0, 0, 100),
      );

      expect(
        base.hasSameContentAs(
          stamp('/a.mp3', modified: DateTime(2026, 1, 1, 12, 0, 0, 900)),
        ),
        isTrue,
      );
      expect(
        base.hasSameContentAs(
          stamp('/a.mp3', modified: DateTime(2026, 1, 1, 12, 0, 1)),
        ),
        isFalse,
      );
      expect(
        base.hasSameContentAs(
          stamp('/a.mp3', size: 2, modified: base.modified),
        ),
        isFalse,
      );
    });

    test('égalité de valeur', () {
      expect(stamp('/a.mp3'), stamp('/a.mp3'));
      expect(stamp('/a.mp3').hashCode, stamp('/a.mp3').hashCode);
      expect(stamp('/a.mp3'), isNot(stamp('/b.mp3')));
    });
  });

  test('égalité de valeur des entités', () {
    expect(buildTrack(), buildTrack());
    expect(buildTrack().hashCode, buildTrack().hashCode);
    expect(buildTrack(), isNot(buildTrack(isAvailable: false)));
    expect(buildAlbum(), buildAlbum());
    expect(buildAlbum().hashCode, buildAlbum().hashCode);
    expect(buildArtist(), buildArtist());
    expect(buildArtist().hashCode, buildArtist().hashCode);
    expect(buildMetadata('/a'), buildMetadata('/a'));
    expect(buildMetadata('/a').hashCode, buildMetadata('/a').hashCode);
    expect(LibrarySummary.empty, LibrarySummary.empty);
    expect(LibrarySummary.empty.hashCode, LibrarySummary.empty.hashCode);
    expect(
      const ScanRunning(ScanPhase.reading, processed: 1, total: 2).hashCode,
      const ScanRunning(ScanPhase.reading, processed: 1, total: 2).hashCode,
    );
  });
}
