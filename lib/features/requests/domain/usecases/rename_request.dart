import '../../../../core/domain/clock.dart';
import '../entities/saved_request.dart';
import '../repositories/request_repository.dart';
import '../validators/request_name.dart';

class RenameRequest {
  const RenameRequest(this._repository, this._clock);

  final RequestRepository _repository;
  final Clock _clock;

  Future<SavedRequest> call(SavedRequest request, String newName) async {
    final renamed = request.copyWith(name: validateRequestName(newName), updatedAt: _clock.now());
    await _repository.upsert(renamed);
    return renamed;
  }
}
