/// Politique de relance des providers en erreur : aucune relance automatique.
///
/// Riverpod 3 relance par défaut un provider en échec. Melodix expose au
/// contraire chaque erreur à l'interface, qui propose de réessayer.
Duration? noAutomaticRetry(int retryCount, Object error) => null;
