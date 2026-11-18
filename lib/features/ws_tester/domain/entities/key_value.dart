/// A single key/value pair (query param or header) entered by the user.
class KeyValue {
  const KeyValue({required this.key, required this.value, this.enabled = true});

  final String key;
  final String value;
  final bool enabled;

  /// True when the pair should be applied to the request.
  bool get isActive => enabled && key.isNotEmpty;
}
