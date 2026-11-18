import '../failures/invalid_request_name_failure.dart';

/// Returns the trimmed [name], or throws [InvalidRequestNameFailure] if it is blank.
String validateRequestName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) throw const InvalidRequestNameFailure();
  return trimmed;
}
