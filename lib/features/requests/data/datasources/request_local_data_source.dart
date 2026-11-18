import 'package:shared_preferences/shared_preferences.dart';

abstract interface class RequestLocalDataSource {
  String? readRequests();
  Future<void> writeRequests(String json);
  String? readActiveId();
  Future<void> writeActiveId(String? id);
}

class SharedPrefsRequestDataSource implements RequestLocalDataSource {
  const SharedPrefsRequestDataSource(this._prefs);

  static const _requestsKey = 'saved_requests';
  static const _activeKey = 'active_request_id';
  final SharedPreferences _prefs;

  @override
  String? readRequests() => _prefs.getString(_requestsKey);

  @override
  Future<void> writeRequests(String json) => _prefs.setString(_requestsKey, json);

  @override
  String? readActiveId() => _prefs.getString(_activeKey);

  @override
  Future<void> writeActiveId(String? id) => id == null ? _prefs.remove(_activeKey) : _prefs.setString(_activeKey, id);
}
