import 'package:flutter/material.dart';

import '../models/key_value_row.dart';

class KeyValueEditor extends StatelessWidget {
  const KeyValueEditor({super.key, required this.items, required this.onChanged});

  final List<KeyValueRow> items;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        for (final item in items)
          Row(
            children: [
              Checkbox(
                value: item.enabled,
                onChanged: (v) {
                  item.enabled = v ?? true;
                  onChanged();
                },
              ),
              Expanded(
                child: TextField(
                  controller: item.key,
                  decoration: const InputDecoration(
                    hintText: 'Key',
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: UnderlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: item.value,
                  decoration: const InputDecoration(
                    hintText: 'Value',
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: UnderlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  if (items.length > 1) {
                    items.remove(item);
                    item.dispose();
                  } else {
                    item.key.clear();
                    item.value.clear();
                  }
                  onChanged();
                },
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              items.add(KeyValueRow());
              onChanged();
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add row'),
          ),
        ),
      ],
    );
  }
}
