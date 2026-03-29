import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/session_models.dart';
import '../providers/session_provider.dart';
import '../ui/log_entry_tile.dart';

class DebugConsoleScreen extends StatefulWidget {
  const DebugConsoleScreen({super.key});

  @override
  State<DebugConsoleScreen> createState() => _DebugConsoleScreenState();
}

class _DebugConsoleScreenState extends State<DebugConsoleScreen> {
  final _hexController = TextEditingController();
  final _scrollController = ScrollController();
  LogCategory? _filterCategory;

  @override
  void dispose() {
    _hexController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final logs = session.logs;
    final filtered = _filterCategory == null
        ? logs
        : logs.where((l) => l.category == _filterCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('调试台'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('暂无日志'))
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => LogEntryTile(entry: filtered[i]),
                  ),
          ),
          _CommandInput(
            controller: _hexController,
            onSend: () {
              final hex = _hexController.text.trim();
              if (hex.isNotEmpty) {
                session.sendManualCommand(hex);
                _hexController.clear();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _FilterSheet(
        current: _filterCategory,
        onSelected: (cat) {
          setState(() => _filterCategory = cat);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _CommandInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _CommandInput({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: '输入 HEX 命令，如 55 0D ...',
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              style: const TextStyle(fontFamily: 'monospace'),
              textCapitalization: TextCapitalization.characters,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onSend,
            child: const Text('发送'),
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  final LogCategory? current;
  final void Function(LogCategory?) onSelected;

  const _FilterSheet({required this.current, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final opts = <LogCategory?>[null, ...LogCategory.values];
    return ListView(
      shrinkWrap: true,
      children: opts.map((cat) {
        return ListTile(
          title: Text(cat == null ? '全部' : cat.name.toUpperCase()),
          selected: cat == current,
          onTap: () => onSelected(cat),
        );
      }).toList(),
    );
  }
}
