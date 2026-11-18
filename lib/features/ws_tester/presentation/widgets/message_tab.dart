import 'package:flutter/material.dart';

class MessageTab extends StatelessWidget {
  const MessageTab({super.key, required this.controller, required this.onSend});

  final TextEditingController controller;

  /// Null disables the Send button.
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                hintText: 'Type a message (text or JSON)',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onSend,
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Send'),
            ),
          ),
        ],
      ),
    );
  }
}
