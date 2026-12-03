// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Routeur de l'application.
///
/// L'accueil (bibliothèque, favoris, playlists et détails) vit dans [AppShell] : tiroir et
/// mini lecteur. Paramètres, Now Playing et la file s'ouvrent par-dessus, en plein
/// écran, avec un bouton de retour.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Routeur de l'application.
///
/// L'accueil (bibliothèque, favoris, playlists et détails) vit dans [AppShell] : tiroir et
/// mini lecteur. Paramètres, Now Playing et la file s'ouvrent par-dessus, en plein
/// écran, avec un bouton de retour.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Routeur de l'application.
  ///
  /// L'accueil (bibliothèque, favoris, playlists et détails) vit dans [AppShell] : tiroir et
  /// mini lecteur. Paramètres, Now Playing et la file s'ouvrent par-dessus, en plein
  /// écran, avec un bouton de retour.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'1106cb103b9674b382868c774b304fdcd92272e4';
