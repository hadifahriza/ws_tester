import '../repositories/request_repository.dart';

class GetActiveRequestId {
  const GetActiveRequestId(this._repository);

  final RequestRepository _repository;

  Future<String?> call() => _repository.getActiveId();
}
