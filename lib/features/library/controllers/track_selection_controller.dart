import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/domain/entities/track.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_selection_controller.g.dart';

/// Sélection multiple de morceaux, dans l'ordre de sélection. Vide : mode
/// normal ; non vide : un appui sur une ligne la sélectionne ou la
/// désélectionne, la barre de sélection remplace le mini lecteur.
@Riverpod(keepAlive: true)
class TrackSelection extends _$TrackSelection {
  @override
  List<Track> build() => const [];

  void toggle(Track track) {
    state = state.any((selected) => selected.id == track.id)
        ? [
            for (final selected in state)
              if (selected.id != track.id) selected,
          ]
        : [...state, track];
  }

  void clear() => state = const [];
}

/// Vrai si le morceau est sélectionné (seules les lignes concernées sont
/// reconstruites).
@riverpod
bool isTrackSelected(Ref ref, int trackId) => ref.watch(
  trackSelectionProvider.select(
    (selection) => selection.any((track) => track.id == trackId),
  ),
);

/// Vrai pendant la sélection multiple.
@riverpod
bool isSelecting(Ref ref) => ref.watch(
  trackSelectionProvider.select((selection) => selection.isNotEmpty),
);
