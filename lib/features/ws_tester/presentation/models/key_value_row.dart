import 'package:flutter/widgets.dart';

import '../../domain/entities/key_value.dart';

/// Editable row backing the Params / Headers tables.
class KeyValueRow {
  bool enabled = true;
  final TextEditingController key = TextEditingController();
  final TextEditingController value = TextEditingController();

  KeyValue toEntity() => KeyValue(key: key.text, value: value.text, enabled: enabled);

  void dispose() {
    key.dispose();
    value.dispose();
  }
}
