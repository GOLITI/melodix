import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/routing/app_router.dart';
import 'package:melodix/core/theme/app_theme.dart';
import 'package:melodix/domain/entities/theme_preference.dart';
import 'package:melodix/features/settings/controllers/theme_controller.dart';

/// Widget racine : Material 3, navigation et localisation.
class MelodixApp extends ConsumerWidget {
  const MelodixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference =
        ref.watch(themeControllerProvider).value ?? ThemePreference.system;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: preference.themeMode,
      // Les délégués de material_ui (et non ceux de flutter_localizations,
      // repris par AppLocalizations.localizationsDelegates) fournissent les
      // MaterialLocalizations attendues par les widgets de material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
