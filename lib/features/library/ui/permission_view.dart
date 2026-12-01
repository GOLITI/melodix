import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/state_message.dart';
import 'package:melodix/domain/entities/audio_permission_status.dart';
import 'package:melodix/features/library/controllers/audio_permission_controller.dart';

/// Écran d'explication affiché avant la demande d'accès, puis après un
/// refus (nouvelle demande) ou un refus définitif (réglages système).
///
/// L'état est relu au retour au premier plan : l'accès accordé depuis les
/// réglages est pris en compte sans action supplémentaire.
class PermissionView extends ConsumerStatefulWidget {
  const PermissionView({required this.status, super.key});

  final AudioPermissionStatus status;

  @override
  ConsumerState<PermissionView> createState() => _PermissionViewState();
}

class _PermissionViewState extends ConsumerState<PermissionView> {
  late final AppLifecycleListener _lifecycle;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(
        ref.read(audioPermissionControllerProvider.notifier).refresh(),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(audioPermissionControllerProvider.notifier);
    final permanentlyDenied =
        widget.status == AudioPermissionStatus.permanentlyDenied;
    return StateMessage(
      icon: Icons.library_music_outlined,
      title: l10n.permissionTitle,
      body: permanentlyDenied
          ? l10n.permissionPermanentlyDeniedBody
          : _requested
          ? '${l10n.permissionBody}\n\n${l10n.permissionDeniedBody}'
          : l10n.permissionBody,
      action: permanentlyDenied
          ? FilledButton.icon(
              onPressed: () => unawaited(controller.openSettings()),
              icon: const Icon(Icons.settings_outlined),
              label: Text(l10n.permissionOpenSettings),
            )
          : FilledButton(
              onPressed: () {
                setState(() => _requested = true);
                unawaited(controller.request());
              },
              child: Text(l10n.permissionGrant),
            ),
    );
  }
}
