import 'package:flutter/widgets.dart';

import '../../domain/entities/key_value.dart';

/// Editable row backing the Params / Headers tables.
class KeyValueRow {
  KeyValueRow({this.enabled = true, String key = '', String value = ''})
    : key = TextEditingController(text: key),
      value = TextEditingController(text: value);

  KeyValueRow.fromEntity(KeyValue kv) : this(enabled: kv.enabled, key: kv.key, value: kv.value);

  bool enabled;
  final TextEditingController key;
  final TextEditingController value;

  KeyValue toEntity() => KeyValue(key: key.text, value: value.text, enabled: enabled);

  void dispose() {
    key.dispose();
    value.dispose();
  }
}
