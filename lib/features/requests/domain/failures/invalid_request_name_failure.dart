import '../../../../core/domain/failure.dart';

class InvalidRequestNameFailure extends Failure {
  const InvalidRequestNameFailure();

  @override
  String get message => 'Request name cannot be empty';

  @override
  List<Object?> get props => [];
}
