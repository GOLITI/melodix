// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Identifiants des favoris : un seul flux pour toute l'application. Chaque
/// cœur lit son morceau via [isFavoriteProvider] et se met à jour dès qu'un
/// favori change, sur tous les écrans visibles.

@ProviderFor(favoriteIds)
final favoriteIdsProvider = FavoriteIdsProvider._();

/// Identifiants des favoris : un seul flux pour toute l'application. Chaque
/// cœur lit son morceau via [isFavoriteProvider] et se met à jour dès qu'un
/// favori change, sur tous les écrans visibles.

final class FavoriteIdsProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  /// Identifiants des favoris : un seul flux pour toute l'application. Chaque
  /// cœur lit son morceau via [isFavoriteProvider] et se met à jour dès qu'un
  /// favori change, sur tous les écrans visibles.
  FavoriteIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteIdsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteIdsHash();

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    return favoriteIds(ref);
  }
}

String _$favoriteIdsHash() => r'41c980ba9971739ded9b10b04f4752778543e0d9';

/// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
/// l'état change.

@ProviderFor(isFavorite)
final isFavoriteProvider = IsFavoriteFamily._();

/// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
/// l'état change.

final class IsFavoriteProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
  /// l'état change.
  IsFavoriteProvider._({
    required IsFavoriteFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'isFavoriteProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isFavoriteHash();

  @override
  String toString() {
    return r'isFavoriteProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as int;
    return isFavorite(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsFavoriteProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isFavoriteHash() => r'e11e95f67c4d3147d52f47ae9e4600a5abb1bb81';

/// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
/// l'état change.

final class IsFavoriteFamily extends $Family
    with $FunctionalFamilyOverride<bool, int> {
  IsFavoriteFamily._()
    : super(
        retry: null,
        name: r'isFavoriteProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Vrai si le morceau est favori. Riverpod ne notifie que les cœurs dont
  /// l'état change.

  IsFavoriteProvider call(int trackId) =>
      IsFavoriteProvider._(argument: trackId, from: this);

  @override
  String toString() => r'isFavoriteProvider';
}

/// Morceaux favoris, du plus récemment ajouté au plus ancien.

@ProviderFor(favoriteTracks)
final favoriteTracksProvider = FavoriteTracksProvider._();

/// Morceaux favoris, du plus récemment ajouté au plus ancien.

final class FavoriteTracksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          Stream<List<Track>>
        >
    with $FutureModifier<List<Track>>, $StreamProvider<List<Track>> {
  /// Morceaux favoris, du plus récemment ajouté au plus ancien.
  FavoriteTracksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteTracksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteTracksHash();

  @$internal
  @override
  $StreamProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Track>> create(Ref ref) {
    return favoriteTracks(ref);
  }
}

String _$favoriteTracksHash() => r'e4f3d823f9376426a921835e5f864c6e5972dd63';

/// Commandes des favoris. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

@ProviderFor(FavoritesController)
final favoritesControllerProvider = FavoritesControllerProvider._();

/// Commandes des favoris. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.
final class FavoritesControllerProvider
    extends $NotifierProvider<FavoritesController, void> {
  /// Commandes des favoris. Une écriture qui échoue lève sa `Failure` à
  /// l'appelant, qui l'affiche.
  FavoritesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesControllerHash();

  @$internal
  @override
  FavoritesController create() => FavoritesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$favoritesControllerHash() =>
    r'374d4b68736c1e45aa6877ab9ec3c419f472409c';

/// Commandes des favoris. Une écriture qui échoue lève sa `Failure` à
/// l'appelant, qui l'affiche.

abstract class _$FavoritesController extends $Notifier<void> {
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
