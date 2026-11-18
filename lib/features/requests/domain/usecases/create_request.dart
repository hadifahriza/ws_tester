import '../../../../core/domain/clock.dart';
import '../../../../core/domain/id_generator.dart';
import '../../../ws_tester/domain/entities/connection_config.dart';
import '../entities/saved_request.dart';
import '../repositories/request_repository.dart';
import '../validators/request_name.dart';

/// Saves the current form as a new request with a user-chosen name.
class CreateRequest {
  const CreateRequest(this._repository, this._ids, this._clock);

  final RequestRepository _repository;
  final IdGenerator _ids;
  final Clock _clock;

  Future<SavedRequest> call({required String name, required ConnectionConfig config, String message = ''}) async {
    final request = SavedRequest(
      id: _ids.next(),
      name: validateRequestName(name),
      config: config,
      message: message,
      updatedAt: _clock.now(),
    );
    await _repository.upsert(request);
    return request;
  }
}
