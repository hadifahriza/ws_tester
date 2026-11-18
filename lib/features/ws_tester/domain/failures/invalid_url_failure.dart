class InvalidUrlFailure implements Exception {
  const InvalidUrlFailure([this.message = 'Invalid URL. It must start with ws:// or wss://']);
  final String message;

  @override
  String toString() => message;
}
