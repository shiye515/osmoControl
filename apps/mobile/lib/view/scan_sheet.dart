import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/session_models.dart';
import '../providers/session_provider.dart';
import '../providers/ble_provider.dart';

class ScanSheet extends StatefulWidget {
  const ScanSheet({super.key});

  @override
  State<ScanSheet> createState() => _ScanSheetState();
}

class _ScanSheetState extends State<ScanSheet> {
  String _filter = '';
  SessionDevice? _selected;

  @override
  Widget build(BuildContext context) {
    final ble = context.watch<BleProvider>();
    final session = context.watch<SessionProvider>();
    final status = session.status;

    final devices = ble.devices
        .where((d) =>
            _filter.isEmpty ||
            d.name.toLowerCase().contains(_filter.toLowerCase()) ||
            d.macAddress.toLowerCase().contains(_filter.toLowerCase()))
        .toList();

    final isConnected = status.connectedDevice != null;
    final isScanning = ble.scanning;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (ctx, scroll) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('蓝牙连接', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (status.latestError != null)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.latestError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            TextField(
              onChanged: (v) => setState(() => _filter = v),
              decoration: const InputDecoration(
                hintText: '搜索设备名或 MAC...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('${devices.length} 台设备'),
                const Spacer(),
                if (isScanning)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: isScanning
                      ? () => session.stopScan()
                      : () => session.startScan(),
                  child: Text(isScanning ? '停止' : '扫描'),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: devices.length,
                itemBuilder: (ctx, i) {
                  final d = devices[i];
                  final isSelected = _selected?.macAddress == d.macAddress;
                  return ListTile(
                    title: Text(d.name),
                    subtitle: Text(d.macAddress),
                    trailing: d.workbenchSupported
                        ? const Chip(label: Text('支持工作台'))
                        : null,
                    selected: isSelected,
                    onTap: () => setState(() => _selected = d),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (isConnected)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await session.disconnect();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('断开连接'),
                    ),
                  ),
                if (isConnected) const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: _selected != null && !isScanning
                        ? () async {
                            await session.connect(_selected!);
                            if (context.mounted) Navigator.pop(context);
                          }
                        : null,
                    child: const Text('连接'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
