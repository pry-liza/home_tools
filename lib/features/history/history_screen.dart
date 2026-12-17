import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/tool_models.dart';
import '../../providers/inventory_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _filters = ['All', 'Borrowed', 'Returned'];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const Color _softGrey = Color(0xFFF2F1EC);

  // Ефемерний стан екрана: відкрите поле пошуку та текст запиту
  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _query = '';
      }
    });
  }

  bool _matchesQuery(UsageHistoryLog log) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return log.toolName.toLowerCase().contains(q) ||
        log.borrowerName.toLowerCase().contains(q);
  }

  /// Дата у форматі "dd.MM.yyyy" або "dd.MM.yyyy, HH:mm"
  DateTime _parseDate(String value) {
    final parts = value.split(',');
    final d = parts.first.trim().split('.');
    var hour = 0, minute = 0;
    if (parts.length > 1) {
      final t = parts[1].trim().split(':');
      hour = int.tryParse(t.first) ?? 0;
      minute = t.length > 1 ? int.tryParse(t[1]) ?? 0 : 0;
    }
    return DateTime(
      int.tryParse(d.length > 2 ? d[2] : '') ?? 2000,
      int.tryParse(d.length > 1 ? d[1] : '') ?? 1,
      int.tryParse(d.first) ?? 1,
      hour,
      minute,
    );
  }

  void _showReturnModal(BuildContext context, UsageHistoryLog log) {
    ToolCondition selectedCondition = ToolCondition.good;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Return tool',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text('${log.toolName} · Borrower: ${log.borrowerName}'),
              const SizedBox(height: 16),
              const Text(
                'Condition after return',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ToolCondition>(
                segments: const [
                  ButtonSegment(
                      value: ToolCondition.good, label: Text('Good')),
                  ButtonSegment(
                      value: ToolCondition.worn, label: Text('Worn')),
                  ButtonSegment(
                      value: ToolCondition.needRepair,
                      label: Text('Need repair')),
                ],
                selected: {selectedCondition},
                onSelectionChanged: (s) =>
                    setModalState(() => selectedCondition = s.first),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Complete return',
                onPressed: () {
                  context.read<InventoryProvider>().returnTool(
                        toolId: log.toolId,
                        conditionAfterReturn: selectedCondition,
                      );
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v.trim()),
                style: const TextStyle(fontSize: 17),
                decoration: const InputDecoration(
                  hintText: 'Search by tool or borrower',
                  border: InputBorder.none,
                ),
              )
            : const Text('History'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, size: 26),
            onPressed: _toggleSearch,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventory, _) {
          final filter = inventory.historyFilter;
          final logs = inventory.allLogs.where(_matchesQuery).toList();
          final onLoan = logs.where((l) => !l.isReturned).toList();
          final returned = logs.where((l) => l.isReturned).toList()
            ..sort((a, b) => _parseDate(b.returnedDate!)
                .compareTo(_parseDate(a.returnedDate!)));

          final showLoan = filter == 'All' || filter == 'Borrowed';
          final showTimeline = filter == 'All' || filter == 'Returned';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _buildFilterChips(inventory),
              if (showLoan) ...[
                const SizedBox(height: 18),
                _sectionTitle('Currently on loan · ${onLoan.length}'),
                const SizedBox(height: 12),
                if (onLoan.isEmpty)
                  _emptyText('No tools on loan right now')
                else
                  ...onLoan.map((log) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LoanCard(
                          log: log,
                          softGrey: _softGrey,
                          onReturn: () => _showReturnModal(context, log),
                        ),
                      )),
              ],
              if (showTimeline) ...[
                const SizedBox(height: 16),
                ..._buildTimeline(returned),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChips(InventoryProvider inventory) {
    return Row(
      children: _filters.map((f) {
        final selected = inventory.historyFilter == f;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => inventory.setHistoryFilter(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? AppTheme.darkCharcoal : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? AppTheme.darkCharcoal : AppTheme.borderLight,
                ),
              ),
              child: Text(
                f,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: selected ? Colors.white : AppTheme.darkCharcoal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<Widget> _buildTimeline(List<UsageHistoryLog> returned) {
    if (returned.isEmpty) {
      return [
        _sectionTitle('Timeline'),
        const SizedBox(height: 12),
        _emptyText('No returned tools yet'),
      ];
    }

    // Групування повернень за місяцем
    final groups = <String, List<UsageHistoryLog>>{};
    for (final log in returned) {
      final date = _parseDate(log.returnedDate!);
      final key = '${_months[date.month - 1]} ${date.year}';
      groups.putIfAbsent(key, () => []).add(log);
    }

    final widgets = <Widget>[];
    groups.forEach((month, items) {
      widgets
        ..add(_sectionTitle('Timeline · $month'))
        ..add(const SizedBox(height: 12));
      for (var i = 0; i < items.length; i++) {
        widgets.add(_TimelineItem(
          log: items[i],
          isLast: i == items.length - 1,
        ));
      }
      widgets.add(const SizedBox(height: 16));
    });
    return widgets;
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppTheme.darkCharcoal,
        ),
      );

  Widget _emptyText(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
      );
}

class _LoanCard extends StatelessWidget {
  final UsageHistoryLog log;
  final Color softGrey;
  final VoidCallback onReturn;

  const _LoanCard({
    required this.log,
    required this.softGrey,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ToolThumb(imageUrl: log.toolImageUrl, softGrey: softGrey),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.toolName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Borrower: ${log.borrowerName}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryYellow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Borrowed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkCharcoal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: softGrey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Return by',
                  style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                ),
                Text(
                  log.expectedReturnDate,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkCharcoal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.darkCharcoal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onReturn,
              icon: const Icon(Icons.check, size: 20),
              label: const Text(
                'Return',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolThumb extends StatelessWidget {
  final String imageUrl;
  final Color softGrey;

  const _ToolThumb({required this.imageUrl, required this.softGrey});

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Icon(Icons.handyman_outlined,
        color: AppTheme.textSecondary.withValues(alpha: 0.7));

    Widget image;
    if (imageUrl.isEmpty) {
      image = fallback();
    } else if (imageUrl.startsWith('http')) {
      image = Image.network(imageUrl,
          fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback());
    } else {
      image = Image.file(File(imageUrl),
          fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback());
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 48,
        color: softGrey,
        child: image,
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final UsageHistoryLog log;
  final bool isLast;

  const _TimelineItem({required this.log, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppTheme.darkCharcoal,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 1.5, color: AppTheme.borderLight),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.toolName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkCharcoal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Returned · ${log.borrowerName} · ${log.returnedDate}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
