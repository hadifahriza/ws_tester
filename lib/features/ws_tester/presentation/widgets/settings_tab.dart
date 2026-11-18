import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/connection_settings_form.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.form, required this.onChanged});

  final ConnectionSettingsForm form;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      children: [
        _SettingRow(
          title: 'Enable server certificate verification',
          description: 'Verify server certificate when connecting over a secure connection.',
          control: _Toggle(
            value: form.verifyCertificate,
            onChanged: (v) {
              form.verifyCertificate = v;
              onChanged();
            },
          ),
        ),
        _SettingRow(
          title: 'Handshake request timeout',
          description:
              'Set how long the handshake request should wait before timing out in milliseconds. '
              'To never time out, set to 0.',
          control: _NumberField(controller: form.handshakeTimeoutMs),
        ),
        _SettingRow(
          title: 'Reconnection attempts',
          description: 'Maximum reconnection attempts when the connection closes abruptly.',
          control: _NumberField(controller: form.reconnectAttempts),
        ),
        _SettingRow(
          title: 'Reconnection intervals',
          description: 'Interval between each reconnection attempt in milliseconds.',
          control: _NumberField(controller: form.reconnectIntervalMs),
        ),
        _SettingRow(
          title: 'Maximum message size',
          description: 'Maximum allowed message size in MB. To receive messages of any size, set to 0.',
          control: _NumberField(controller: form.maxMessageSizeMb),
        ),
        _SettingRow(
          title: 'Ping interval',
          description: 'Send a ping every N seconds to keep the connection alive. To disable, set to 0.',
          control: _NumberField(controller: form.pingSeconds),
        ),
        _SettingRow(
          title: 'Subprotocols',
          description: 'Comma-separated list sent in the Sec-WebSocket-Protocol header.',
          control: TextField(
            controller: form.protocols,
            decoration: const InputDecoration(hintText: 'e.g. chat', border: OutlineInputBorder(), isDense: true),
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.title, required this.description, required this.control});

  final String title;
  final String description;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(width: 110, child: control),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Switch(value: value, onChanged: onChanged),
        const SizedBox(width: 4),
        Text(value ? 'ON' : 'OFF'),
      ],
    );
  }
}
