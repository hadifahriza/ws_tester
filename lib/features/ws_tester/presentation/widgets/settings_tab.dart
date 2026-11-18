import 'package:flutter/material.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.protocols, required this.pingSeconds});

  final TextEditingController protocols;
  final TextEditingController pingSeconds;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 12),
      children: [
        TextField(
          controller: protocols,
          decoration: const InputDecoration(
            labelText: 'Subprotocols (comma separated)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pingSeconds,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Ping interval (seconds, 0 = off)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }
}
