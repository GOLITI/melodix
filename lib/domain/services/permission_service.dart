import 'package:melodix/domain/entities/audio_permission_status.dart';

/// Accès aux fichiers audio de l'appareil.
///
/// Lève uniquement des `Failure`.
abstract interface class PermissionService {
  Future<AudioPermissionStatus> audioStatus();

  /// Affiche la demande système. Retourne le nouvel état.
  Future<AudioPermissionStatus> requestAudio();

  /// Demande l'affichage des notifications (commandes de lecture). Sans
  /// effet si l'autorisation est inutile, déjà accordée ou définitivement
  /// refusée.
  Future<void> requestNotifications();

  /// Ouvre les réglages système de l'application. Retourne faux si la page
  /// n'a pas pu être ouverte.
  Future<bool> openSettings();
}
