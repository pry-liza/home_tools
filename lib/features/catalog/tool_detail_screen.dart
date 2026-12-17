import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/tool_models.dart';
import '../../providers/inventory_provider.dart';
import 'tool_form_screen.dart';

class ToolDetailScreen extends StatelessWidget {
  final String toolId;

  const ToolDetailScreen({super.key, required this.toolId});

  void _showBorrowModal(BuildContext context, ToolItem tool) {
    final borrowerCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '20.12.2026');
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Borrow tool',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: borrowerCtrl,
              decoration: const InputDecoration(
                labelText: 'Borrower (name or contact)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(
                labelText: 'Planned return date',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Purpose / notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Confirm loan',
              onPressed: () {
                if (borrowerCtrl.text.trim().isEmpty) return;
                context.read<InventoryProvider>().borrowTool(
                      toolId: tool.id,
                      borrowerName: borrowerCtrl.text,
                      expectedReturnDate: dateCtrl.text,
                      notes: notesCtrl.text,
                    );
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, inventory, _) {
        final exists = inventory.allTools.any((t) => t.id == toolId);
        if (!exists) {
          return const Scaffold(body: Center(child: Text('Tool deleted')));
        }
        final tool = inventory.allTools.firstWhere((t) => t.id == toolId);
        final location = inventory.getLocationById(tool.locationId);
        final logs = inventory.getLogsForTool(tool.id);

        return Scaffold(
          appBar: AppBar(title: Text(tool.code)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: tool.imageUrl.startsWith('http')
                      ? Image.network(
                          tool.imageUrl,
                          height: 210,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 210,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.build, size: 48),
                          ),
                        )
                      : Image.file(
                          File(tool.imageUrl),
                          height: 210,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${tool.code} · ${tool.category}',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13),
                ),
                Text(
                  tool.name,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (tool.modelSubtitle.isNotEmpty)
                  Text(
                    tool.modelSubtitle,
                    style: const TextStyle(
                        fontSize: 14, color: AppTheme.textSecondary),
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      _InfoRow('Place', location.title),
                      const Divider(),
                      _InfoRow('Condition', tool.condition.label),
                      const Divider(),
                      _InfoRow('Status', tool.status.label),
                      if (tool.borrowerName != null) ...[
                        const Divider(),
                        _InfoRow(
                          'Currently in',
                          '${tool.borrowerName}, to ${tool.expectedReturnDate}',
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ToolFormScreen(existingTool: tool),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkCharcoal,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (tool.status == ToolStatus.available) {
                            _showBorrowModal(context, tool);
                          } else {
                            inventory.returnTool(
                              toolId: tool.id,
                              conditionAfterReturn: tool.condition,
                            );
                          }
                        },
                        icon: Icon(tool.status == ToolStatus.available
                            ? Icons.handshake_outlined
                            : Icons.assignment_return_outlined),
                        label: Text(tool.status == ToolStatus.available
                            ? 'Borrow'
                            : 'Return'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Recent actions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (logs.isEmpty)
                  const Text('No usage history yet')
                else
                  ...logs.map(
                    (log) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        log.isReturned
                            ? Icons.check_circle_outline
                            : Icons.schedule,
                        color: log.isReturned
                            ? Colors.green
                            : AppTheme.darkCharcoal,
                      ),
                      title: Text(
                        log.isReturned
                            ? 'Returned — ${log.borrowerName}'
                            : 'Taken — ${log.borrowerName}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${log.takenDate} · ${log.notes}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}