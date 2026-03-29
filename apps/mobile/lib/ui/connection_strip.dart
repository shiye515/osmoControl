import 'package:flutter/material.dart';

import '../models/session_models.dart';

class ConnectionStrip extends StatelessWidget {
  final SessionStatus status;
  final VoidCallback onTap;

  const ConnectionStrip({super.key, required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isConnected = status.protocolReady;
    final isConnecting = status.connectedDevice != null && !status.protocolReady;
    final statusText = isConnected
        ? status.connectedProfile?.displayName ?? status.connectedDevice!.name
        : isConnecting
            ? '连接中...'
            : '未连接';
    final supportText = isConnected
        ? '协议就绪 · ${status.handshakeStage.name}'
        : status.scanning
            ? '正在扫描...'
            : '点击扫描并连接设备';

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isConnected
                      ? Colors.green
                      : isConnecting
                          ? Colors.orange
                          : Colors.grey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusText,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      supportText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
