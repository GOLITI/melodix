import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/app_bar_button.dart';
import 'package:melodix/features/audio_effects/ui/equalizer_card.dart';

/// Écran Égaliseur, ouvert depuis les paramètres ou le lecteur. Les
/// réglages s'appliquent à toute la musique de l'application.
class EqualizerScreen extends StatelessWidget {
  const EqualizerScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const AppBackButton(),
      title: Text(AppLocalizations.of(context).equalizerTitle),
    ),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: const [EqualizerCard()],
      ),
    ),
  );
}
