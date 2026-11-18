import '../entities/saved_request.dart';
import '../repositories/request_repository.dart';

class GetSavedRequests {
  const GetSavedRequests(this._repository);

  final RequestRepository _repository;

  Future<List<SavedRequest>> call() => _repository.getAll();
}
