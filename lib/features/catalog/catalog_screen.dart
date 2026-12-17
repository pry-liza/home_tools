import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/tool_models.dart';
import '../../providers/inventory_provider.dart';
import 'tool_detail_screen.dart';
import 'tool_form_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  static const _categories = ['All', 'Electrical', 'Manual', 'Garden'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalog')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.darkCharcoal,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ToolFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventory, _) {
          final tools = inventory.filteredTools;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  onChanged: inventory.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search by name',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = inventory.selectedCategory == cat &&
                        inventory.statusFilter == 'All';
                    final label = cat == 'All'
                        ? 'All · ${inventory.totalToolsCount}'
                        : cat;
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: AppTheme.darkCharcoal,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.darkCharcoal,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => inventory.setCategoryFilter(cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: tools.isEmpty
                    ? const Center(child: Text('No tools found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: tools.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final tool = tools[index];
                          final location =
                              inventory.getLocationById(tool.locationId);
                          return _ToolCard(
                            tool: tool,
                            locationName: location.title,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ToolDetailScreen(toolId: tool.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final ToolItem tool;
  final String locationName;
  final VoidCallback onTap;

  const _ToolCard({
    required this.tool,
    required this.locationName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = tool.status == ToolStatus.available;
    final isRepair = tool.condition == ToolCondition.needRepair;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: tool.imageUrl.startsWith('http')
                  ? Image.network(
                      tool.imageUrl,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 68,
                        height: 68,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.build_outlined),
                      ),
                    )
                  : Image.file(
                      File(tool.imageUrl),
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tool.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkCharcoal,
                          ),
                        ),
                      ),
                      Text(
                        tool.code,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '$locationName · ${tool.category}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      _Badge(
                        text: tool.status.label,
                        bgColor: isAvailable
                            ? Colors.green.shade50
                            : AppTheme.primaryYellow.withValues(alpha: 0.25),
                        textColor: isAvailable
                            ? Colors.green.shade800
                            : AppTheme.darkCharcoal,
                      ),
                      _Badge(
                        text: '• ${tool.condition.label}',
                        bgColor: isRepair
                            ? AppTheme.dangerBg
                            : Colors.grey.shade100,
                        textColor: isRepair
                            ? AppTheme.dangerRed
                            : AppTheme.darkCharcoal,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;

  const _Badge({
    required this.text,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}