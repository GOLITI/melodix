import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/routing/app_routes.dart';
import 'package:melodix/features/library/ui/track_actions/track_action.dart';
import 'package:melodix/features/library/ui/track_actions/track_commands.dart';
import 'package:melodix/features/library/ui/track_actions/track_details_sheet.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_track_actions.g.dart';

/// Actions de morceau apportées par la bibliothèque (F1, F9).
@Riverpod(keepAlive: true)
List<TrackAction> libraryTrackActions(Ref ref) => [
  TrackAction(
    id: 'library.goToAlbum',
    order: 900,
    icon: Icons.album_outlined,
    label: (l10n) => l10n.trackActionGoToAlbum,
    isVisible: (track, origin) => origin.albumId != track.albumId,
    onSelected: (context, track, _) =>
        unawaited(context.push(AppRoutes.album(track.albumId))),
  ),
  TrackAction(
    id: 'library.goToArtist',
    order: 910,
    icon: Icons.person_outline,
    label: (l10n) => l10n.trackActionGoToArtist,
    isVisible: (track, origin) => origin.artistId != track.artistId,
    onSelected: (context, track, _) =>
        unawaited(context.push(AppRoutes.artist(track.artistId))),
  ),
  TrackAction(
    id: 'library.details',
    order: 990,
    icon: Icons.info_outline,
    label: (l10n) => l10n.trackActionDetails,
    onSelected: (context, track, _) =>
        unawaited(showTrackDetailsSheet(context, track)),
  ),
  TrackAction(
    id: 'library.share',
    order: 993,
    icon: Icons.share_outlined,
    label: (l10n) => l10n.trackActionShare,
    isVisible: (track, _) => track.isAvailable,
    onSelected: (context, track, _) => unawaited(shareTrack(context, track)),
  ),
  TrackAction(
    id: 'library.hide',
    order: 996,
    icon: Icons.visibility_off_outlined,
    label: (l10n) => l10n.trackActionHide,
    onSelected: (context, track, _) => unawaited(hideTracks(context, [track])),
  ),
  TrackAction(
    id: 'library.delete',
    order: 999,
    icon: Icons.delete_outline,
    label: (l10n) => l10n.trackActionDelete,
    onSelected: (context, track, _) =>
        unawaited(deleteTracks(context, [track])),
  ),
];
