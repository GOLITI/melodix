// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(libraryScanPreferences)
final libraryScanPreferencesProvider = LibraryScanPreferencesProvider._();

final class LibraryScanPreferencesProvider
    extends
        $FunctionalProvider<
          LibraryScanPreferences,
          LibraryScanPreferences,
          LibraryScanPreferences
        >
    with $Provider<LibraryScanPreferences> {
  LibraryScanPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryScanPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryScanPreferencesHash();

  @$internal
  @override
  $ProviderElement<LibraryScanPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryScanPreferences create(Ref ref) {
    return libraryScanPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryScanPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryScanPreferences>(value),
    );
  }
}

String _$libraryScanPreferencesHash() =>
    r'805725d3bc4de35ece0b4f564e26ae5afc475fa6';

/// Durée minimale d'un morceau indexé.

@ProviderFor(minTrackDuration)
final minTrackDurationProvider = MinTrackDurationProvider._();

/// Durée minimale d'un morceau indexé.

final class MinTrackDurationProvider
    extends
        $FunctionalProvider<AsyncValue<Duration>, Duration, Stream<Duration>>
    with $FutureModifier<Duration>, $StreamProvider<Duration> {
  /// Durée minimale d'un morceau indexé.
  MinTrackDurationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'minTrackDurationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$minTrackDurationHash();

  @$internal
  @override
  $StreamProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration> create(Ref ref) {
    return minTrackDuration(ref);
  }
}

String _$minTrackDurationHash() => r'06ae89867050298f720ffd29e7e61e7ee4193d0b';

/// Dossiers exclus de la bibliothèque.

@ProviderFor(excludedFolders)
final excludedFoldersProvider = ExcludedFoldersProvider._();

/// Dossiers exclus de la bibliothèque.

final class ExcludedFoldersProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExcludedFolders>,
          ExcludedFolders,
          Stream<ExcludedFolders>
        >
    with $FutureModifier<ExcludedFolders>, $StreamProvider<ExcludedFolders> {
  /// Dossiers exclus de la bibliothèque.
  ExcludedFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'excludedFoldersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$excludedFoldersHash();

  @$internal
  @override
  $StreamProviderElement<ExcludedFolders> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ExcludedFolders> create(Ref ref) {
    return excludedFolders(ref);
  }
}

String _$excludedFoldersHash() => r'af027f3119bb906914a97e98e71978d2565c04ba';

/// Réglages de l'analyse de la bibliothèque. Chaque changement est
/// enregistré puis appliqué par une nouvelle analyse.
///
/// Les commandes lèvent une `Failure` si l'enregistrement échoue.

@ProviderFor(LibrarySettings)
final librarySettingsProvider = LibrarySettingsProvider._();

/// Réglages de l'analyse de la bibliothèque. Chaque changement est
/// enregistré puis appliqué par une nouvelle analyse.
///
/// Les commandes lèvent une `Failure` si l'enregistrement échoue.
final class LibrarySettingsProvider
    extends $NotifierProvider<LibrarySettings, void> {
  /// Réglages de l'analyse de la bibliothèque. Chaque changement est
  /// enregistré puis appliqué par une nouvelle analyse.
  ///
  /// Les commandes lèvent une `Failure` si l'enregistrement échoue.
  LibrarySettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'librarySettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$librarySettingsHash();

  @$internal
  @override
  LibrarySettings create() => LibrarySettings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$librarySettingsHash() => r'4ca20dae096dedc54d5b14aa588855ba849ae0c3';

/// Réglages de l'analyse de la bibliothèque. Chaque changement est
/// enregistré puis appliqué par une nouvelle analyse.
///
/// Les commandes lèvent une `Failure` si l'enregistrement échoue.

abstract class _$LibrarySettings extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
