import '../../../../core/domain/clock.dart';
import '../../../ws_tester/domain/entities/connection_config.dart';
import '../entities/saved_request.dart';
import '../repositories/request_repository.dart';

/// Overwrites an existing request with the current form contents.
class UpdateRequest {
  const UpdateRequest(this._repository, this._clock);

  final RequestRepository _repository;
  final Clock _clock;

  Future<SavedRequest> call(SavedRequest existing, {required ConnectionConfig config, String message = ''}) async {
    final updated = existing.copyWith(config: config, message: message, updatedAt: _clock.now());
    await _repository.upsert(updated);
    return updated;
  }
}
