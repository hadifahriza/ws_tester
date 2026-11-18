import '../repositories/request_repository.dart';

class DeleteRequest {
  const DeleteRequest(this._repository);

  final RequestRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}
