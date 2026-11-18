import '../../../../core/domain/failure.dart';

class MessageTooLargeFailure extends Failure {
  const MessageTooLargeFailure({required this.size, required this.limit});

  final int size;
  final int limit;

  @override
  String get message => 'Message of $size bytes exceeds the maximum size of $limit bytes';

  @override
  List<Object?> get props => [size, limit];
}
