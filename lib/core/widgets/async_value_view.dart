import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/core/widgets/state_message.dart';

/// Affiche les états chargement, erreur et données d'un [AsyncValue].
///
/// Pendant un rechargement (dépendance modifiée, par exemple un nouveau
/// tri), les données précédentes restent affichées.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    required this.onRetry,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: true,
    data: data,
    error: (_, _) => ErrorStateView(onRetry: onRetry),
    loading: () => const Center(child: CircularProgressIndicator()),
  );
}

/// État d'erreur générique avec bouton « Réessayer ».
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({required this.onRetry, this.message, super.key});

  final VoidCallback onRetry;

  /// Message affiché à la place du message générique.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StateMessage(
      icon: Icons.error_outline,
      title: message ?? l10n.errorGeneric,
      isError: true,
      action: FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retry)),
    );
  }
}
