import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/track_filter.dart';

void main() {
  const full = TrackFilter(
    genres: {'Rock', 'Jazz'},
    duration: DurationRange.medium,
    folders: {'/m/a'},
    favoritesOnly: true,
  );

  test('aller-retour JSON', () {
    expect(TrackFilter.fromStorageValue(full.toStorageValue()), full);
    expect(
      TrackFilter.fromStorageValue(TrackFilter.none.toStorageValue()),
      TrackFilter.none,
    );
  });

  test('valeur absente, invalide ou d’une autre version : aucun filtre', () {
    for (final value in [
      null,
      '',
      '{',
      '[]',
      '{"v":2,"genres":["Rock"]}',
      '{"v":1,"genres":"Rock","folders":[1],"duration":"x"}',
    ]) {
      expect(
        TrackFilter.fromStorageValue(value).isEmpty,
        isTrue,
        reason: value,
      );
    }
  });

  test('nombre de critères actifs et copie', () {
    expect(full.activeCount, 4);
    expect(TrackFilter.none.activeCount, 0);
    expect(full.copyWith(favoritesOnly: false).activeCount, 3);
    expect(
      TrackFilter.none.copyWith(duration: DurationRange.long).activeCount,
      1,
    );
    expect(
      full.hashCode,
      TrackFilter.fromStorageValue(full.toStorageValue()).hashCode,
    );
  });

  test('options de filtre comparées par valeur', () {
    const a = FilterOptions(genres: ['Rock'], folders: ['/m']);
    const b = FilterOptions(genres: ['Rock'], folders: ['/m']);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == FilterOptions.empty, isFalse);
  });
}
