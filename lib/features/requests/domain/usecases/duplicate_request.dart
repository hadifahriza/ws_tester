import '../../../../core/domain/clock.dart';
import '../../../../core/domain/id_generator.dart';
import '../entities/saved_request.dart';
import '../repositories/request_repository.dart';

/// Copies a request, naming it "Name (copy)", "Name (copy 2)", ...
class DuplicateRequest {
  const DuplicateRequest(this._repository, this._ids, this._clock);

  final RequestRepository _repository;
  final IdGenerator _ids;
  final Clock _clock;

  Future<SavedRequest> call(SavedRequest source) async {
    final names = (await _repository.getAll()).map((r) => r.name).toSet();
    var name = '${source.name} (copy)';
    for (var n = 2; names.contains(name); n++) {
      name = '${source.name} (copy $n)';
    }
    final copy = source.copyWith(id: _ids.next(), name: name, updatedAt: _clock.now());
    await _repository.upsert(copy, insertAfterId: source.id);
    return copy;
  }
}
