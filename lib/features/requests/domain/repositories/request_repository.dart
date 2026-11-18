import '../entities/saved_request.dart';

abstract interface class RequestRepository {
  /// All saved requests, in display order.
  Future<List<SavedRequest>> getAll();

  /// Inserts or replaces by id. New requests are appended, or inserted
  /// right after [insertAfterId] when given.
  Future<void> upsert(SavedRequest request, {String? insertAfterId});

  Future<void> delete(String id);

  /// The request that was open last time, if any.
  Future<String?> getActiveId();
  Future<void> setActiveId(String? id);
}
