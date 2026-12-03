import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/audio_effects/ui/sleep_timer_sheet.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audio_effects_track_actions.g.dart';

/// Actions de morceau apportées par l'audio avancé (F10) : le minuteur de
/// sommeil, après les actions de lecture.
@Riverpod(keepAlive: true)
List<TrackAction> audioEffectsTrackActions(Ref ref) => [
  TrackAction(
    id: 'audioEffects.sleepTimer',
    order: 120,
    icon: Icons.bedtime_outlined,
    label: (l10n) => l10n.sleepTimerTitle,
    onSelected: (context, _, _) => unawaited(showSleepTimerSheet(context)),
  ),
];
