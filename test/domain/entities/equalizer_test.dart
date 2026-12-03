import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/equalizer.dart';

void main() {
  const fiveBands = EqualizerSpec.standard;

  test('profil sur 5 bandes : courbe telle quelle', () {
    expect(EqualizerPreset.rock.gainsFor(fiveBands), [5, 3, -2, 3, 5]);
    expect(EqualizerPreset.bassBoost.gainAt(20), 8);
    expect(EqualizerPreset.bassBoost.gainAt(20000), 0);
  });

  test('profil interpolé sur un autre nombre de bandes, borné', () {
    const threeBands = EqualizerSpec(
      frequencies: [100, 1000, 10000],
      minDb: -3,
      maxDb: 3,
    );
    final gains = EqualizerPreset.vocal.gainsFor(threeBands);
    expect(gains, hasLength(3));
    expect(gains.every((gain) => gain >= -3 && gain <= 3), isTrue);
    expect(gains[1], 3); // la voix (≈ 1 kHz) est renforcée, puis bornée
    // Entre 230 Hz (1 dB) et 910 Hz (5 dB) : valeur intermédiaire.
    expect(EqualizerPreset.vocal.gainAt(460), inExclusiveRange(1, 5));
  });

  test('gains personnalisés : bornés, ou plats si autre nombre de bandes', () {
    final custom = EqualizerSettings.initial.withCustomGains([
      20,
      0,
      -20,
      1,
      2,
    ]);
    expect(custom.gainsFor(fiveBands), [15, 0, -15, 1, 2]);
    expect(custom.preset, isNull);
    expect(
      custom.gainsFor(
        const EqualizerSpec(frequencies: [60, 1000], minDb: -1, maxDb: 1),
      ),
      [0, 0],
    );
  });

  test('changer de profil conserve les gains personnalisés', () {
    final settings = EqualizerSettings.initial
        .withCustomGains([1, 2, 3, 4, 5])
        .withPreset(EqualizerPreset.rock)
        .withEnabled(enabled: true);
    expect(settings.gainsFor(fiveBands), [5, 3, -2, 3, 5]);
    expect(settings.withPreset(null).gainsFor(fiveBands), [1, 2, 3, 4, 5]);
    expect(settings.enabled, isTrue);
  });

  test('JSON versionné : aller-retour et valeurs invalides', () {
    const settings = EqualizerSettings(
      enabled: true,
      preset: EqualizerPreset.classical,
      customGains: [1, -2.5],
    );
    final restored = EqualizerSettings.fromStorageValue(
      settings.toStorageValue(),
    );
    expect(restored, settings);
    expect(restored.hashCode, settings.hashCode);

    for (final invalid in [null, '', '{', '[]', '{"v":2,"enabled":true}']) {
      expect(
        EqualizerSettings.fromStorageValue(invalid),
        EqualizerSettings.initial,
        reason: invalid,
      );
    }
    final partial = EqualizerSettings.fromStorageValue(
      '{"v":1,"enabled":1,"preset":"inconnu","custom":[1,"x",2]}',
    );
    expect(partial.enabled, isFalse);
    expect(partial.preset, isNull);
    expect(partial.customGains, [1, 2]);
  });

  test('égalité des bandes', () {
    expect(
      const EqualizerSpec(frequencies: [60, 230], minDb: -15, maxDb: 15),
      const EqualizerSpec(frequencies: [60, 230], minDb: -15, maxDb: 15),
    );
    expect(
      const EqualizerSpec(frequencies: [60], minDb: -15, maxDb: 15).hashCode,
      const EqualizerSpec(frequencies: [60], minDb: -15, maxDb: 15).hashCode,
    );
    expect(fiveBands.bandCount, 5);
  });
}
