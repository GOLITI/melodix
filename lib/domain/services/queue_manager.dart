import 'dart:math';

import 'package:melodix/domain/entities/playback.dart';
import 'package:melodix/domain/entities/track.dart';

/// File de lecture : ordre d'origine, ordre de lecture (aléatoire ou non),
/// morceau courant et répétition. Dart pur, testé sans lecteur audio.
///
/// Aléatoire : sans répétition, le morceau courant reste en tête, l'ordre
/// d'origine est restauré à la désactivation.
final class QueueManager {
  QueueManager({Random? random}) : _random = random ?? Random();

  /// Au-delà, « précédent » revient au début du morceau.
  static const Duration restartThreshold = Duration(seconds: 3);

  final Random _random;
  List<_Entry> _original = [];
  List<_Entry> _playOrder = [];
  int? _currentIndex;
  bool _shuffle = false;
  int _nextEntryId = 0;

  /// File dans l'ordre de lecture.
  List<Track> get tracks => [for (final entry in _playOrder) entry.track];

  int? get currentIndex => _currentIndex;

  Track? get current => _currentEntry?.track;

  /// Identifiant de l'entrée courante : change quand le morceau courant
  /// change, même si le même morceau figure deux fois dans la file.
  int? get currentEntryId => _currentEntry?.id;

  /// Identifiant stable de chaque entrée, dans l'ordre de lecture (clé
  /// d'affichage : un même morceau peut figurer plusieurs fois).
  List<int> get entryIds => [for (final entry in _playOrder) entry.id];

  bool get isEmpty => _playOrder.isEmpty;

  bool get shuffle => _shuffle;

  /// Mode de répétition appliqué par [next] et [previous].
  PlaybackRepeat repeatMode = PlaybackRepeat.off;

  /// Rang de chaque morceau de [tracks] dans l'ordre d'origine.
  List<int> get originalPositions {
    final ranks = {
      for (var index = 0; index < _original.length; index++)
        _original[index].id: index,
    };
    return [for (final entry in _playOrder) ranks[entry.id]!];
  }

  _Entry? get _currentEntry {
    final index = _currentIndex;
    return index == null ? null : _playOrder[index];
  }

  List<_Entry> _entries(List<Track> tracks) => [
    for (final track in tracks) _Entry(_nextEntryId++, track),
  ];

  /// Remplace la file par [tracks], positionnée sur [startIndex].
  void replace(List<Track> tracks, {int startIndex = 0}) {
    if (tracks.isEmpty) {
      clear();
      return;
    }
    RangeError.checkValidIndex(startIndex, tracks, 'startIndex');
    _original = _entries(tracks);
    _playOrder = List.of(_original);
    _currentIndex = startIndex;
    if (_shuffle) {
      _shuffleAroundCurrent();
    }
  }

  /// Restaure une file enregistrée. Des positions d'origine incohérentes
  /// sont remplacées par l'ordre de lecture.
  void restore({
    required List<Track> tracks,
    required List<int> originalPositions,
    required int? currentIndex,
    required bool shuffle,
    required PlaybackRepeat repeatMode,
  }) {
    _shuffle = shuffle;
    this.repeatMode = repeatMode;
    _playOrder = _entries(tracks);
    final valid =
        originalPositions.length == tracks.length &&
        originalPositions.toSet().length == tracks.length;
    final ranked = [
      for (var index = 0; index < _playOrder.length; index++)
        (valid ? originalPositions[index] : index, _playOrder[index]),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _original = [for (final (_, entry) in ranked) entry];
    _currentIndex = tracks.isEmpty
        ? null
        : (currentIndex ?? 0).clamp(0, tracks.length - 1);
  }

  /// Remplace la file par [tracks] en mode aléatoire, à partir d'un morceau
  /// tiré au hasard (« Lecture aléatoire » d'une liste).
  void replaceShuffled(List<Track> tracks) {
    _shuffle = true;
    replace(
      tracks,
      startIndex: tracks.isEmpty ? 0 : _random.nextInt(tracks.length),
    );
  }

  void clear() {
    _original = [];
    _playOrder = [];
    _currentIndex = null;
  }

  void setShuffle(bool enabled) {
    if (enabled == _shuffle) {
      return;
    }
    _shuffle = enabled;
    if (_playOrder.isEmpty) {
      return;
    }
    if (enabled) {
      _shuffleAroundCurrent();
    } else {
      final current = _currentEntry;
      _playOrder = List.of(_original);
      _currentIndex = current == null ? null : _playOrder.indexOf(current);
    }
  }

  void _shuffleAroundCurrent() {
    final current = _currentEntry;
    final others = [
      for (final entry in _original)
        if (!identical(entry, current)) entry,
    ]..shuffle(_random);
    _playOrder = [?current, ...others];
    _currentIndex = current == null ? null : 0;
  }

  /// Passe au morceau suivant et retourne vrai, ou retourne faux en fin de
  /// file.
  ///
  /// La répétition d'un seul morceau ne s'applique qu'à l'enchaînement
  /// automatique ([userInitiated] faux) : un appui sur « suivant » change
  /// toujours de morceau.
  bool next({bool userInitiated = true}) {
    final index = _currentIndex;
    if (index == null) {
      return false;
    }
    if (!userInitiated && repeatMode == PlaybackRepeat.one) {
      return true;
    }
    if (index < _playOrder.length - 1) {
      _currentIndex = index + 1;
      return true;
    }
    if (repeatMode != PlaybackRepeat.off) {
      _currentIndex = 0;
      return true;
    }
    return false;
  }

  /// Applique « précédent » à la position [position] du morceau courant.
  ///
  /// Retourne vrai si le morceau courant change, faux s'il faut revenir au
  /// début du morceau (plus de [restartThreshold] écoulées, ou aucun
  /// morceau avant).
  bool previous(Duration position) {
    final index = _currentIndex;
    if (index == null || position > restartThreshold) {
      return false;
    }
    if (index > 0) {
      _currentIndex = index - 1;
      return true;
    }
    if (repeatMode != PlaybackRepeat.off && _playOrder.length > 1) {
      _currentIndex = _playOrder.length - 1;
      return true;
    }
    return false;
  }

  void skipTo(int index) {
    RangeError.checkValidIndex(index, _playOrder);
    _currentIndex = index;
  }

  /// Insère [tracks] juste après le morceau courant (file vide : elles
  /// deviennent la file).
  void playNext(List<Track> tracks) {
    final current = _currentEntry;
    if (current == null) {
      replace(tracks);
      return;
    }
    final entries = _entries(tracks);
    _playOrder.insertAll(_currentIndex! + 1, entries);
    _original.insertAll(_original.indexOf(current) + 1, entries);
  }

  /// Ajoute [tracks] à la fin (file vide : elles deviennent la file).
  void addToEnd(List<Track> tracks) {
    if (_playOrder.isEmpty) {
      replace(tracks);
      return;
    }
    final entries = _entries(tracks);
    _playOrder.addAll(entries);
    _original.addAll(entries);
  }

  /// Retire le morceau en position [index] de l'ordre de lecture. Si c'est
  /// le morceau courant, le suivant le remplace (ou le premier en fin de
  /// file).
  void removeAt(int index) {
    RangeError.checkValidIndex(index, _playOrder);
    final removed = _playOrder.removeAt(index);
    _original.remove(removed);
    final current = _currentIndex!;
    if (_playOrder.isEmpty) {
      _currentIndex = null;
    } else if (index < current) {
      _currentIndex = current - 1;
    } else if (current >= _playOrder.length) {
      _currentIndex = 0;
    }
  }

  /// Retire toutes les entrées des morceaux [trackIds] (morceaux
  /// supprimés). Retourne vrai si le morceau courant en faisait partie : le
  /// suivant restant devient courant.
  bool removeTracks(Set<int> trackIds) {
    final currentRemoved = trackIds.contains(current?.id);
    for (var index = _playOrder.length - 1; index >= 0; index--) {
      if (trackIds.contains(_playOrder[index].track.id)) {
        removeAt(index);
      }
    }
    return currentRemoved;
  }

  /// Insère [track] à la position [index] de l'ordre de lecture (annulation
  /// d'une suppression) ; le morceau courant ne change pas.
  void insertAt(int index, Track track) {
    if (_playOrder.isEmpty) {
      replace([track]);
      return;
    }
    RangeError.checkValueInInterval(index, 0, _playOrder.length, 'index');
    final current = _currentEntry;
    final entry = _Entry(_nextEntryId++, track);
    _playOrder.insert(index, entry);
    if (_shuffle) {
      _original.add(entry);
    } else {
      _original = List.of(_playOrder);
    }
    _currentIndex = current == null ? null : _playOrder.indexOf(current);
  }

  /// Retire les morceaux après le morceau courant (« Vider la suite ») ; le
  /// morceau courant continue.
  void clearUpcoming() {
    final current = _currentIndex;
    if (current == null) {
      return;
    }
    final removed = _playOrder.sublist(current + 1).toSet();
    _playOrder = _playOrder.sublist(0, current + 1);
    _original = [
      for (final entry in _original)
        if (!removed.contains(entry)) entry,
    ];
  }

  /// Déplace un morceau de [from] à [to] dans l'ordre de lecture ; le
  /// morceau courant ne change pas. Hors aléatoire, l'ordre d'origine suit.
  void move(int from, int to) {
    RangeError.checkValidIndex(from, _playOrder, 'from');
    RangeError.checkValidIndex(to, _playOrder, 'to');
    final current = _currentEntry;
    _playOrder.insert(to, _playOrder.removeAt(from));
    _currentIndex = current == null ? null : _playOrder.indexOf(current);
    if (!_shuffle) {
      _original = List.of(_playOrder);
    }
  }
}

/// Entrée de file : un même morceau peut figurer plusieurs fois.
final class _Entry {
  _Entry(this.id, this.track);

  final int id;
  final Track track;
}
