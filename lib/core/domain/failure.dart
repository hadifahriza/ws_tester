import 'package:equatable/equatable.dart';

/// Base type for expected, user-facing errors thrown by use cases and repositories.
abstract class Failure extends Equatable implements Exception {
  const Failure();

  /// Message suitable for showing to the user.
  String get message;

  @override
  String toString() => message;
}
