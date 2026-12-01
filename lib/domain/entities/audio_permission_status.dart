/// État de l'accès aux fichiers audio de l'appareil.
enum AudioPermissionStatus {
  granted,

  /// Refusé, mais la demande peut être renouvelée.
  denied,

  /// Refusé définitivement : seul le passage par les réglages système
  /// permet de l'accorder.
  permanentlyDenied,
}
