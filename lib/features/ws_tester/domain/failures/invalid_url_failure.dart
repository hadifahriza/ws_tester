import '../../../../core/domain/failure.dart';

class InvalidUrlFailure extends Failure {
  const InvalidUrlFailure();

  @override
  String get message => 'Invalid URL. It must start with ws:// or wss://';

  @override
  List<Object?> get props => [];
}
