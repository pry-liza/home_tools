import 'package:flutter/material.dart';
import '../data/models/tool_models.dart';
import '../data/services/preferences_service.dart';

class InventoryProvider extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService();

  String _selectedCategory = 'All';
  String _statusFilter = 'All'; // 'All', 'Taken', 'NeedRepair'
  String _searchQuery = '';
  String _historyFilter = 'All';
  String? _localAvatarPath;

  String get selectedCategory => _selectedCategory;
  String get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;
  String get historyFilter => _historyFilter;
  String? get localAvatarPath => _localAvatarPath;

  InventoryProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _selectedCategory = await _prefsService.getDefaultCategory();
    _localAvatarPath = await _prefsService.getLocalAvatarPath();
    notifyListeners();
  }

  Future<void> setLocalAvatar(String? path) async {
    _localAvatarPath = path;
    await _prefsService.setLocalAvatarPath(path);
    notifyListeners();
  }

  final List<StorageLocation> _locations = [
    const StorageLocation(
      id: 'loc_garage',
      title: 'Garage',
      description: 'Metal shelving unit by the gate, 4 shelves',
      imageUrl: 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600',
    ),
    const StorageLocation(
      id: 'loc_pantry',
      title: 'Pantry',
      description: 'Cabinet №2, plastic organizer boxes',
      imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=600',
    ),
    const StorageLocation(
      id: 'loc_balcony',
      title: 'Balcony',
      description: 'Compact wooden rack for garden tools',
      imageUrl: 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
    ),
  ];

  final List<ToolItem> _tools = [
    const ToolItem(
      id: 't1',
      code: 'IH-001',
      name: 'Drill/screwdriver',
      modelSubtitle: 'Makita DF333D',
      category: 'Electrical',
      locationId: 'loc_pantry',
      condition: ToolCondition.good,
      status: ToolStatus.taken,
      imageUrl: 'https://images.unsplash.com/photo-1504148455328-c376907d081c?w=600',
      borrowerName: 'Oleh',
      expectedReturnDate: '12.12.2026',
    ),
    const ToolItem(
      id: 't2',
      code: 'IH-002',
      name: 'Mechanical hammer',
      modelSubtitle: 'Stanley FatMax 500g',
      category: 'Manual',
      locationId: 'loc_garage',
      condition: ToolCondition.good,
      status: ToolStatus.available,
      imageUrl: 'https://images.unsplash.com/photo-1586864387967-d02ef85d93e8?w=600',
    ),
    const ToolItem(
      id: 't3',
      code: 'IH-003',
      name: 'Electric jigsaw',
      modelSubtitle: 'Bosch PST 650',
      category: 'Electrical',
      locationId: 'loc_garage',
      condition: ToolCondition.needRepair,
      status: ToolStatus.available,
      imageUrl: 'https://images.unsplash.com/photo-1572981779307-38b8cabb2407?w=600',
    ),
    const ToolItem(
      id: 't4',
      code: 'IH-004',
      name: 'Screwdriver set',
      modelSubtitle: 'Wera Kraftform 12 pcs',
      category: 'Manual',
      locationId: 'loc_pantry',
      condition: ToolCondition.worn,
      status: ToolStatus.taken,
      imageUrl: 'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=600',
      borrowerName: 'Maria',
      expectedReturnDate: '15.12.2026',
    ),
    const ToolItem(
      id: 't5',
      code: 'IH-005',
      name: 'Secateurs',
      modelSubtitle: 'Fiskars Bypass P26',
      category: 'Garden',
      locationId: 'loc_balcony',
      condition: ToolCondition.good,
      status: ToolStatus.available,
      imageUrl: 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
    ),
  ];

  final List<UsageHistoryLog> _historyLogs = [
    const UsageHistoryLog(
      id: 'h1',
      toolId: 't1',
      toolName: 'Drill/screwdriver',
      toolImageUrl: 'https://images.unsplash.com/photo-1504148455328-c376907d081c?w=600',
      borrowerName: 'Oleh',
      takenDate: '01.12.2026',
      expectedReturnDate: '12.12.2026',
      notes: 'Installing shelves in hallway',
    ),
    const UsageHistoryLog(
      id: 'h2',
      toolId: 't4',
      toolName: 'Screwdriver set',
      toolImageUrl: 'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=600',
      borrowerName: 'Maria',
      takenDate: '02.12.2026',
      expectedReturnDate: '15.12.2026',
      notes: 'Assembling kitchen cabinet',
    ),
    const UsageHistoryLog(
      id: 'h3',
      toolId: 't2',
      toolName: 'Mechanical hammer',
      toolImageUrl: 'https://images.unsplash.com/photo-1586864387967-d02ef85d93e8?w=600',
      borrowerName: 'Andrii',
      takenDate: '20.11.2026',
      expectedReturnDate: '25.11.2026',
      returnedDate: '24.11.2026, 17:30',
      notes: 'Repairing garden fence',
      conditionAfterReturn: ToolCondition.good,
    ),
    const UsageHistoryLog(
      id: 'h4',
      toolId: 't3',
      toolName: 'Electric jigsaw',
      toolImageUrl: 'https://images.unsplash.com/photo-1572981779307-38b8cabb2407?w=600',
      borrowerName: 'Maria',
      takenDate: '15.11.2026',
      expectedReturnDate: '20.11.2026',
      returnedDate: '21.11.2026, 12:00',
      notes: 'Cutting shelves for wardrobe',
      conditionAfterReturn: ToolCondition.needRepair,
    ),
    const UsageHistoryLog(
      id: 'h5',
      toolId: 't5',
      toolName: 'Secateurs',
      toolImageUrl: 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600',
      borrowerName: 'Oleh',
      takenDate: '02.11.2026',
      expectedReturnDate: '06.11.2026',
      returnedDate: '05.11.2026, 09:15',
      notes: 'Trimming balcony plants',
      conditionAfterReturn: ToolCondition.good,
    ),
  ];

  List<StorageLocation> get locations => List.unmodifiable(_locations);
  List<ToolItem> get allTools => List.unmodifiable(_tools);
  List<UsageHistoryLog> get allLogs => List.unmodifiable(_historyLogs);

  int get totalToolsCount => _tools.length;
  int get inProgressCount =>
      _tools.where((t) => t.status == ToolStatus.taken).length;
  int get needsRepairCount =>
      _tools.where((t) => t.condition == ToolCondition.needRepair).length;

  List<ToolItem> get filteredTools {
    return _tools.where((tool) {
      final matchesCategory =
          _selectedCategory == 'All' || tool.category == _selectedCategory;
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Taken' && tool.status == ToolStatus.taken) ||
          (_statusFilter == 'NeedRepair' &&
              tool.condition == ToolCondition.needRepair);
      final matchesQuery = _searchQuery.isEmpty ||
          tool.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tool.code.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesStatus && matchesQuery;
    }).toList();
  }

  List<UsageHistoryLog> get filteredHistory {
    if (_historyFilter == 'Borrowed') {
      return _historyLogs.where((log) => !log.isReturned).toList();
    }
    if (_historyFilter == 'Returned') {
      return _historyLogs.where((log) => log.isReturned).toList();
    }
    return List.unmodifiable(_historyLogs);
  }

  StorageLocation getLocationById(String id) {
    return _locations.firstWhere(
      (loc) => loc.id == id,
      orElse: () => _locations.first,
    );
  }

  List<ToolItem> getToolsByLocation(String locationId) {
    return _tools.where((t) => t.locationId == locationId).toList();
  }

  List<UsageHistoryLog> getLogsForTool(String toolId) {
    return _historyLogs.where((l) => l.toolId == toolId).toList();
  }

  Future<void> setCategoryFilter(String category) async {
    _selectedCategory = category;
    _statusFilter = 'All';
    await _prefsService.setDefaultCategory(category);
    notifyListeners();
  }

  void setStatusFilter(String statusFilter) {
    _selectedCategory = 'All';
    _statusFilter = statusFilter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setHistoryFilter(String filter) {
    _historyFilter = filter;
    notifyListeners();
  }

  void addTool({
    required String name,
    String modelSubtitle = '',
    required String category,
    required String locationId,
    required ToolCondition condition,
    required String imageUrl,
  }) {
    final nextNum = (_tools.length + 1).toString().padLeft(3, '0');
    final newTool = ToolItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      code: 'IH-$nextNum',
      name: name.trim(),
      modelSubtitle: modelSubtitle.trim(),
      category: category,
      locationId: locationId,
      condition: condition,
      status: ToolStatus.available,
      imageUrl: imageUrl.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600'
          : imageUrl.trim(),
    );
    _tools.insert(0, newTool);
    notifyListeners();
  }

  void updateTool(ToolItem updated) {
    final index = _tools.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tools[index] = updated;
      notifyListeners();
    }
  }

  void deleteTool(String toolId) {
    _tools.removeWhere((t) => t.id == toolId);
    _historyLogs.removeWhere((l) => l.toolId == toolId);
    notifyListeners();
  }

  void addLocation({
    required String title,
    required String description,
    String? imageUrl,
  }) {
    final resolvedImage = (imageUrl == null || imageUrl.trim().isEmpty)
        ? 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600'
        : imageUrl.trim();
    _locations.add(
      StorageLocation(
        id: 'loc_${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        description: description.trim(),
        imageUrl: resolvedImage,
      ),
    );
    notifyListeners();
  }

  void updateLocation({
    required String id,
    required String title,
    required String description,
    required String imageUrl,
  }) {
    final index = _locations.indexWhere((loc) => loc.id == id);
    if (index != -1) {
      _locations[index] = StorageLocation(
        id: id,
        title: title.trim(),
        description: description.trim(),
        imageUrl: imageUrl.trim(),
      );
      notifyListeners();
    }
  }

  void borrowTool({
    required String toolId,
    required String borrowerName,
    required String expectedReturnDate,
    required String notes,
  }) {
    final index = _tools.indexWhere((t) => t.id == toolId);
    if (index == -1) return;

    final tool = _tools[index];
    _tools[index] = tool.copyWith(
      status: ToolStatus.taken,
      borrowerName: borrowerName.trim(),
      expectedReturnDate: expectedReturnDate.trim(),
    );

    final now = DateTime.now();
    final todayStr =
        '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

    _historyLogs.insert(
      0,
      UsageHistoryLog(
        id: 'h_${now.millisecondsSinceEpoch}',
        toolId: tool.id,
        toolName: tool.name,
        toolImageUrl: tool.imageUrl,
        borrowerName: borrowerName.trim(),
        takenDate: todayStr,
        expectedReturnDate: expectedReturnDate.trim(),
        notes: notes.trim(),
      ),
    );
    notifyListeners();
  }

  void returnTool({
    required String toolId,
    required ToolCondition conditionAfterReturn,
  }) {
    final toolIndex = _tools.indexWhere((t) => t.id == toolId);
    if (toolIndex != -1) {
      _tools[toolIndex] = _tools[toolIndex].copyWith(
        status: ToolStatus.available,
        condition: conditionAfterReturn,
        clearBorrower: true,
      );
    }

    final logIndex = _historyLogs.indexWhere(
      (l) => l.toolId == toolId && !l.isReturned,
    );
    if (logIndex != -1) {
      final now = DateTime.now();
      final todayStr =
          '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
      final timeStr =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      _historyLogs[logIndex] = _historyLogs[logIndex].copyWith(
        returnedDate: '$todayStr, $timeStr',
        conditionAfterReturn: conditionAfterReturn,
      );
    }
    notifyListeners();
  }
}