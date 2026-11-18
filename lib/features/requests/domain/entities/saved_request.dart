import 'package:equatable/equatable.dart';

import '../../../ws_tester/domain/entities/connection_config.dart';

/// A named WebSocket request stored locally so it can be reopened later.
class SavedRequest extends Equatable {
  const SavedRequest({
    required this.id,
    required this.name,
    required this.config,
    this.message = '',
    required this.updatedAt,
  });

  final String id;
  final String name;
  final ConnectionConfig config;

  /// Draft text in the Message tab.
  final String message;
  final DateTime updatedAt;

  SavedRequest copyWith({String? id, String? name, ConnectionConfig? config, String? message, DateTime? updatedAt}) {
    return SavedRequest(
      id: id ?? this.id,
      name: name ?? this.name,
      config: config ?? this.config,
      message: message ?? this.message,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, name, config, message, updatedAt];
}
