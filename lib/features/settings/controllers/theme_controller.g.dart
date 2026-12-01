// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ViewModel du thème : expose la préférence persistée et permet de la
/// modifier. Partagé par l'écran des paramètres et le widget racine.

@ProviderFor(ThemeController)
final themeControllerProvider = ThemeControllerProvider._();

/// ViewModel du thème : expose la préférence persistée et permet de la
/// modifier. Partagé par l'écran des paramètres et le widget racine.
final class ThemeControllerProvider
    extends $StreamNotifierProvider<ThemeController, ThemePreference> {
  /// ViewModel du thème : expose la préférence persistée et permet de la
  /// modifier. Partagé par l'écran des paramètres et le widget racine.
  ThemeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeControllerHash();

  @$internal
  @override
  ThemeController create() => ThemeController();
}

String _$themeControllerHash() => r'8f0972f78ae24f80d0da9b44f3c2710a918bc466';

/// ViewModel du thème : expose la préférence persistée et permet de la
/// modifier. Partagé par l'écran des paramètres et le widget racine.

abstract class _$ThemeController extends $StreamNotifier<ThemePreference> {
  Stream<ThemePreference> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ThemePreference>, ThemePreference>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ThemePreference>, ThemePreference>,
              AsyncValue<ThemePreference>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
