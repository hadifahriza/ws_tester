class InvalidRequestNameFailure implements Exception {
  const InvalidRequestNameFailure();

  @override
  String toString() => 'Request name cannot be empty';
}

class RequestNotFoundFailure implements Exception {
  const RequestNotFoundFailure(this.id);
  final String id;

  @override
  String toString() => 'Request $id not found';
}
