import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/entities/saved_request.dart';
import '../../domain/repositories/request_repository.dart';
import '../datasources/request_local_data_source.dart';
import '../models/saved_request_model.dart';

class RequestRepositoryImpl implements RequestRepository {
  const RequestRepositoryImpl(this._local);

  final RequestLocalDataSource _local;

  @override
  Future<List<SavedRequest>> getAll() async {
    final raw = await _local.readRequests();
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> list;
    try {
      list = jsonDecode(raw) as List<dynamic>;
    } on FormatException catch (e) {
      debugPrint('Saved requests are corrupted, ignoring: $e');
      return [];
    }
    final result = <SavedRequest>[];
    for (final item in list) {
      try {
        result.add(SavedRequestModel.fromJson(item as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipping unreadable saved request: $e');
      }
    }
    return result;
  }

  @override
  Future<void> upsert(SavedRequest request, {String? insertAfterId}) async {
    final all = await getAll();
    final index = all.indexWhere((r) => r.id == request.id);
    if (index >= 0) {
      all[index] = request;
    } else {
      final after = insertAfterId == null ? -1 : all.indexWhere((r) => r.id == insertAfterId);
      all.insert(after >= 0 ? after + 1 : all.length, request);
    }
    await _write(all);
  }

  @override
  Future<void> delete(String id) async {
    final all = await getAll()
      ..removeWhere((r) => r.id == id);
    await _write(all);
    if (await _local.readActiveId() == id) await _local.writeActiveId(null);
  }

  @override
  Future<String?> getActiveId() => _local.readActiveId();

  @override
  Future<void> setActiveId(String? id) => _local.writeActiveId(id);

  Future<void> _write(List<SavedRequest> all) =>
      _local.writeRequests(jsonEncode(all.map(SavedRequestModel.toJson).toList()));
}
