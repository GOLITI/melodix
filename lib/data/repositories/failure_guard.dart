import 'dart:async';

import 'package:melodix/core/errors/failure.dart';
import 'package:melodix/core/utils/app_logger.dart';

/// Exécute [action] et convertit toute exception en [Failure] créée par
/// [toFailure] (une [Failure] déjà typée est propagée telle quelle).
///
/// [message] est un texte fixe : jamais de chemin ni de donnée utilisateur.
Future<T> guardFailure<T>(
  String message,
  Future<T> Function() action, {
  Failure Function(String message) toFailure = DatabaseFailure.new,
}) async {
  try {
    return await action();
  } on Exception catch (error, stackTrace) {
    throw convertToFailure(message, error, stackTrace, toFailure: toFailure);
  }
}

/// Convertit les erreurs de [stream] en [Failure].
Stream<T> guardFailureStream<T>(
  String message,
  Stream<T> stream, {
  Failure Function(String message) toFailure = DatabaseFailure.new,
}) => stream.transform(
  StreamTransformer.fromHandlers(
    handleError: (error, stackTrace, sink) => sink.addError(
      convertToFailure(message, error, stackTrace, toFailure: toFailure),
      stackTrace,
    ),
  ),
);

/// Journalise [error] puis le convertit en [Failure].
Failure convertToFailure(
  String message,
  Object error,
  StackTrace stackTrace, {
  Failure Function(String message) toFailure = DatabaseFailure.new,
}) {
  if (error is Failure) {
    return error;
  }
  appLogger.e(message, error: error, stackTrace: stackTrace);
  return toFailure(message);
}
