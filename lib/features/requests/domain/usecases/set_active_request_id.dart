import '../repositories/request_repository.dart';

class SetActiveRequestId {
  const SetActiveRequestId(this._repository);

  final RequestRepository _repository;

  Future<void> call(String? id) => _repository.setActiveId(id);
}
