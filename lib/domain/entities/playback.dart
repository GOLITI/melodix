import 'package:melodix/domain/entities/track.dart';

/// Mode de répétition.
enum PlaybackRepeat {
  off,

  /// Toute la file, en boucle.
  all,

  /// Le morceau courant, en boucle.
  one;

  /// Mode suivant dans le cycle désactivé → tout → un seul → désactivé.
  PlaybackRepeat get next => values[(index + 1) % values.length];

  static PlaybackRepeat fromName(String? name) =>
      values.where((mode) => mode.name == name).firstOrNull ?? off;
}

/// État du lecteur.
enum PlaybackStatus { idle, loading, playing, paused, completed }

/// État de lecture partagé par toute l'application (Now Playing, mini
/// lecteur, notification, contrôles système). La position, qui change en
/// continu, est diffusée à part.
final class PlaybackInfo {
  const PlaybackInfo({
    this.status = PlaybackStatus.idle,
    this.queue = const [],
    this.currentIndex,
    this.duration,
    this.shuffle = false,
    this.repeatMode = PlaybackRepeat.off,
  });

  static const PlaybackInfo empty = PlaybackInfo();

  final PlaybackStatus status;

  /// File dans l'ordre de lecture.
  final List<Track> queue;
  final int? currentIndex;

  /// Durée du morceau courant, connue une fois le fichier chargé.
  final Duration? duration;
  final bool shuffle;
  final PlaybackRepeat repeatMode;

  Track? get currentTrack {
    final index = currentIndex;
    return index == null || index >= queue.length ? null : queue[index];
  }

  bool get isPlaying => status == PlaybackStatus.playing;

  PlaybackInfo copyWith({
    PlaybackStatus? status,
    Duration? duration,
    bool? shuffle,
    PlaybackRepeat? repeatMode,
  }) => PlaybackInfo(
    status: status ?? this.status,
    queue: queue,
    currentIndex: currentIndex,
    duration: duration ?? this.duration,
    shuffle: shuffle ?? this.shuffle,
    repeatMode: repeatMode ?? this.repeatMode,
  );

  @override
  bool operator ==(Object other) =>
      other is PlaybackInfo &&
      other.status == status &&
      other.currentIndex == currentIndex &&
      other.duration == duration &&
      other.shuffle == shuffle &&
      other.repeatMode == repeatMode &&
      _sameTracks(other.queue, queue);

  @override
  int get hashCode => Object.hash(
    status,
    currentIndex,
    duration,
    shuffle,
    repeatMode,
    Object.hashAll(queue.map((track) => track.id)),
  );

  static bool _sameTracks(List<Track> a, List<Track> b) {
    if (identical(a, b)) {
      return true;
    }
    if (a.length != b.length) {
      return false;
    }
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }
    return true;
  }
}

/// Session de lecture enregistrée, restaurée au relancement.
final class PlaybackSession {
  const PlaybackSession({
    required this.tracks,
    required this.originalPositions,
    required this.currentIndex,
    required this.position,
    required this.shuffle,
    required this.repeatMode,
  });

  /// File dans l'ordre de lecture.
  final List<Track> tracks;

  /// Rang de chaque morceau de [tracks] dans l'ordre d'origine (avant
  /// aléatoire).
  final List<int> originalPositions;
  final int? currentIndex;
  final Duration position;
  final bool shuffle;
  final PlaybackRepeat repeatMode;
}
