import '../../../ws_tester/domain/entities/connection_config.dart';
import '../entities/saved_request.dart';
import '../failures/request_failures.dart';
import '../repositories/request_repository.dart';

typedef IdGenerator = String Function();
typedef Clock = DateTime Function();

String _defaultId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

String _validName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) throw const InvalidRequestNameFailure();
  return trimmed;
}

class GetSavedRequests {
  const GetSavedRequests(this._repository);
  final RequestRepository _repository;

  Future<List<SavedRequest>> call() => _repository.getAll();
}

/// Saves the current form as a new request with a user-chosen name.
class CreateRequest {
  CreateRequest(this._repository, {IdGenerator? newId, Clock? now})
    : _newId = newId ?? _defaultId,
      _now = now ?? DateTime.now;

  final RequestRepository _repository;
  final IdGenerator _newId;
  final Clock _now;

  Future<SavedRequest> call({required String name, required ConnectionConfig config, String message = ''}) async {
    final request = SavedRequest(
      id: _newId(),
      name: _validName(name),
      config: config,
      message: message,
      updatedAt: _now(),
    );
    await _repository.upsert(request);
    return request;
  }
}

/// Overwrites an existing request with the current form contents.
class UpdateRequest {
  UpdateRequest(this._repository, {Clock? now}) : _now = now ?? DateTime.now;

  final RequestRepository _repository;
  final Clock _now;

  Future<SavedRequest> call(SavedRequest existing, {required ConnectionConfig config, String message = ''}) async {
    final updated = existing.copyWith(config: config, message: message, updatedAt: _now());
    await _repository.upsert(updated);
    return updated;
  }
}

class RenameRequest {
  RenameRequest(this._repository, {Clock? now}) : _now = now ?? DateTime.now;

  final RequestRepository _repository;
  final Clock _now;

  Future<SavedRequest> call(SavedRequest request, String newName) async {
    final renamed = request.copyWith(name: _validName(newName), updatedAt: _now());
    await _repository.upsert(renamed);
    return renamed;
  }
}

/// Copies a request, naming it "Name (copy)", "Name (copy 2)", ...
class DuplicateRequest {
  DuplicateRequest(this._repository, {IdGenerator? newId, Clock? now})
    : _newId = newId ?? _defaultId,
      _now = now ?? DateTime.now;

  final RequestRepository _repository;
  final IdGenerator _newId;
  final Clock _now;

  Future<SavedRequest> call(SavedRequest source) async {
    final names = (await _repository.getAll()).map((r) => r.name).toSet();
    var name = '${source.name} (copy)';
    for (var n = 2; names.contains(name); n++) {
      name = '${source.name} (copy $n)';
    }
    final copy = source.copyWith(id: _newId(), name: name, updatedAt: _now());
    await _repository.upsert(copy, insertAfterId: source.id);
    return copy;
  }
}

class DeleteRequest {
  const DeleteRequest(this._repository);
  final RequestRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}

class GetActiveRequestId {
  const GetActiveRequestId(this._repository);
  final RequestRepository _repository;

  Future<String?> call() => _repository.getActiveId();
}

class SetActiveRequestId {
  const SetActiveRequestId(this._repository);
  final RequestRepository _repository;

  Future<void> call(String? id) => _repository.setActiveId(id);
}
