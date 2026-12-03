import 'package:flutter_test/flutter_test.dart';
import 'package:melodix/domain/entities/excluded_folders.dart';

void main() {
  test('un dossier exclut ses fichiers et ses sous-dossiers seulement', () {
    final folders = ExcludedFolders.none.add('/storage/emulated/0/WhatsApp/');
    expect(folders.paths, {'/storage/emulated/0/WhatsApp'});
    expect(folders.excludes('/storage/emulated/0/WhatsApp/a.opus'), isTrue);
    expect(
      folders.excludes('/storage/emulated/0/WhatsApp/Notes/b.opus'),
      isTrue,
    );
    // Même préfixe, autre dossier.
    expect(folders.excludes('/storage/emulated/0/WhatsApp2/c.mp3'), isFalse);
    expect(folders.excludes('/storage/emulated/0/Music/d.mp3'), isFalse);
    expect(folders.remove('/storage/emulated/0/WhatsApp').isEmpty, isTrue);
  });

  test('chemins invalides refusés (traversée, relatif, nul, trop long)', () {
    for (final invalid in [
      'Music',
      '/',
      '/storage/../data',
      '/storage/./Music',
      '/storage/Mu\u0000sic',
      '/${'a' * ExcludedFolders.maxPathLength}',
    ]) {
      expect(ExcludedFolders.sanitize(invalid), isNull, reason: invalid);
      expect(ExcludedFolders.none.add(invalid), ExcludedFolders.none);
    }
    expect(ExcludedFolders.sanitize('//storage//Music/'), '/storage/Music');
  });

  test('JSON versionné : aller-retour, valeurs invalides ignorées', () {
    final folders = ExcludedFolders.none.add('/m/b').add('/m/a');
    final restored = ExcludedFolders.fromStorageValue(folders.toStorageValue());
    expect(restored, folders);
    expect(restored.hashCode, folders.hashCode);

    for (final invalid in [null, '', '{', '[]', '{"v":2,"paths":["/m"]}']) {
      expect(
        ExcludedFolders.fromStorageValue(invalid),
        ExcludedFolders.none,
        reason: invalid,
      );
    }
    expect(
      ExcludedFolders.fromStorageValue(
        '{"v":1,"paths":["/ok","../x","/a/../b",3]}',
      ).paths,
      {'/ok'},
    );
  });
}
