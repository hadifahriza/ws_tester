import '../entities/connection_config.dart';
import '../failures/invalid_url_failure.dart';

/// Validates the URL and merges enabled query params into it.
class BuildConnectionUri {
  const BuildConnectionUri();

  /// Throws [InvalidUrlFailure] if the URL is not a ws:// or wss:// URL.
  Uri call(ConnectionConfig config) {
    final parsed = Uri.tryParse(config.url.trim());
    if (parsed == null || !(parsed.scheme == 'ws' || parsed.scheme == 'wss')) {
      throw const InvalidUrlFailure();
    }
    final query = {...parsed.queryParameters};
    for (final p in config.params.where((p) => p.isActive)) {
      query[p.key] = p.value;
    }
    return parsed.replace(queryParameters: query.isEmpty ? null : query);
  }
}
