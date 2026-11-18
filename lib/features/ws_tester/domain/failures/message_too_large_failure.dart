class MessageTooLargeFailure implements Exception {
  const MessageTooLargeFailure({required this.size, required this.limit});
  final int size;
  final int limit;

  @override
  String toString() => 'Message of $size bytes exceeds the maximum size of $limit bytes';
}
