import 'package:flutter/foundation.dart';

import '../../../ws_tester/domain/entities/connection_config.dart';
import '../../domain/entities/saved_request.dart';
import '../../domain/usecases/create_request.dart';
import '../../domain/usecases/delete_request.dart';
import '../../domain/usecases/duplicate_request.dart';
import '../../domain/usecases/get_active_request_id.dart';
import '../../domain/usecases/get_saved_requests.dart';
import '../../domain/usecases/rename_request.dart';
import '../../domain/usecases/set_active_request_id.dart';
import '../../domain/usecases/update_request.dart';

/// Saved requests list and which one is currently open in the editor.
class RequestsController extends ChangeNotifier {
  RequestsController({
    required GetSavedRequests getSavedRequests,
    required CreateRequest createRequest,
    required UpdateRequest updateRequest,
    required RenameRequest renameRequest,
    required DuplicateRequest duplicateRequest,
    required DeleteRequest deleteRequest,
    required GetActiveRequestId getActiveId,
    required SetActiveRequestId setActiveId,
  }) : _getAll = getSavedRequests,
       _create = createRequest,
       _update = updateRequest,
       _rename = renameRequest,
       _duplicate = duplicateRequest,
       _delete = deleteRequest,
       _getActiveId = getActiveId,
       _setActiveId = setActiveId;

  final GetSavedRequests _getAll;
  final CreateRequest _create;
  final UpdateRequest _update;
  final RenameRequest _rename;
  final DuplicateRequest _duplicate;
  final DeleteRequest _delete;
  final GetActiveRequestId _getActiveId;
  final SetActiveRequestId _setActiveId;

  List<SavedRequest> _requests = const [];
  String? _activeId;

  List<SavedRequest> get requests => _requests;
  String? get activeId => _activeId;

  /// The open request, or null when editing an unsaved one.
  SavedRequest? get active {
    for (final r in _requests) {
      if (r.id == _activeId) return r;
    }
    return null;
  }

  Future<void> load() async {
    _requests = List.unmodifiable(await _getAll());
    final id = await _getActiveId();
    _activeId = _requests.any((r) => r.id == id) ? id : null;
    notifyListeners();
  }

  /// Saves the form as a new request and makes it the active one.
  Future<SavedRequest> saveAs(String name, ConnectionConfig config, String message) async {
    final created = await _create(name: name, config: config, message: message);
    await _refresh(activeId: created.id);
    return created;
  }

  /// Overwrites the active request. Returns null if there is no active request.
  Future<SavedRequest?> saveActive(ConnectionConfig config, String message) async {
    final current = active;
    if (current == null) return null;
    final updated = await _update(current, config: config, message: message);
    await _refresh();
    return updated;
  }

  Future<void> rename(SavedRequest request, String name) async {
    await _rename(request, name);
    await _refresh();
  }

  Future<SavedRequest> duplicate(SavedRequest request) async {
    final copy = await _duplicate(request);
    await _refresh();
    return copy;
  }

  Future<void> delete(SavedRequest request) async {
    await _delete(request.id);
    await _refresh(activeId: _activeId == request.id ? null : _activeId);
  }

  /// Opens [request], or starts a new unsaved one when null.
  Future<void> select(SavedRequest? request) async {
    _activeId = request?.id;
    notifyListeners();
    await _setActiveId(_activeId);
  }

  Future<void> _refresh({Object? activeId = _keep}) async {
    _requests = List.unmodifiable(await _getAll());
    if (activeId != _keep) {
      _activeId = activeId as String?;
      await _setActiveId(_activeId);
    }
    notifyListeners();
  }

  static const _keep = Object();
}
