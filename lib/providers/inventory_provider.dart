import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/models/tool_models.dart';
import '../data/repositories/inventory_repository.dart';
import '../data/repositories/storage_repository.dart';
import '../data/services/preferences_service.dart';

class InventoryProvider extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService();
  final InventoryRepository _inventoryRepo = InventoryRepository();
  final StorageRepository _storageRepo = StorageRepository();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<StorageLocation>>? _locationsSub;
  StreamSubscription<List<ToolItem>>? _toolsSub;
  StreamSubscription<List<UsageHistoryLog>>? _historySub;

  String _selectedCategory = 'All';
  String _statusFilter = 'All'; // 'All', 'Taken', 'NeedRepair'
  String _searchQuery = '';
  String _historyFilter = 'All';
  String? _localAvatarPath;

  bool _isLoading = false;
  String? _errorMessage;

  List<StorageLocation> _locations = [];
  List<ToolItem> _tools = [];
  List<UsageHistoryLog> _historyLogs = [];

  String get selectedCategory => _selectedCategory;
  String get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;
  String get historyFilter => _historyFilter;
  String? get localAvatarPath => _localAvatarPath;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<StorageLocation> get locations => List.unmodifiable(_locations);
  List<ToolItem> get allTools => List.unmodifiable(_tools);
  List<UsageHistoryLog> get allLogs => List.unmodifiable(_historyLogs);

  int get totalToolsCount => _tools.length;
  int get inProgressCount =>
      _tools.where((t) => t.status == ToolStatus.taken).length;
  int get needsRepairCount =>
      _tools.where((t) => t.condition == ToolCondition.needRepair).length;

  InventoryProvider() {
    _loadPreferences();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _subscribeToFirestore();
      } else {
        _cancelFirestoreSubs();
        _locations = [];
        _tools = [];
        _historyLogs = [];
        notifyListeners();
      }
    });
  }

  Future<void> _loadPreferences() async {
    _selectedCategory = await _prefsService.getDefaultCategory();
    _localAvatarPath = await _prefsService.getLocalAvatarPath();
    notifyListeners();
  }

  void _subscribeToFirestore() {
    _cancelFirestoreSubs();
    _setLoading(true);

    _locationsSub = _inventoryRepo.watchLocations().listen(
      (data) {
        _locations = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load locations: $e';
        _isLoading = false;
        notifyListeners();
      },
    );

    _toolsSub = _inventoryRepo.watchTools().listen(
      (data) {
        _tools = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load tools: $e';
        _isLoading = false;
        notifyListeners();
      },
    );

    _historySub = _inventoryRepo.watchHistory().listen(
      (data) {
        _historyLogs = data;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load history: $e';
        notifyListeners();
      },
    );
  }

  void _cancelFirestoreSubs() {
    _locationsSub?.cancel();
    _toolsSub?.cancel();
    _historySub?.cancel();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _cancelFirestoreSubs();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> setLocalAvatar(String? path) async {
    if (path != null && path.isNotEmpty) {
      // Якщо вибрано локальне фото — завантажуємо в хмарне сховище
      try {
        final uploadedUrl = await _storageRepo.uploadImage(
          localPath: path,
          folder: 'avatars',
        );
        await FirebaseAuth.instance.currentUser?.updatePhotoURL(uploadedUrl);
        await FirebaseAuth.instance.currentUser?.reload();
        _localAvatarPath = null;
        await _prefsService.setLocalAvatarPath(null);
      } catch (e) {
        _localAvatarPath = path;
        await _prefsService.setLocalAvatarPath(path);
      }
    } else {
      _localAvatarPath = null;
      await _prefsService.setLocalAvatarPath(null);
    }
    notifyListeners();
  }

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
    if (_locations.isEmpty) {
      return const StorageLocation(
        id: 'default',
        title: 'Unknown',
        description: '',
        imageUrl: '',
      );
    }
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

  // --- CRUD ДЛЯ ІНСТРУМЕНТІВ ---
  Future<void> addTool({
    required String name,
    String modelSubtitle = '',
    required String category,
    required String locationId,
    required ToolCondition condition,
    required String imageUrl,
  }) async {
    _setLoading(true);
    try {
      final uploadedUrl = await _storageRepo.uploadImage(
        localPath: imageUrl,
        folder: 'tools',
      );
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
        imageUrl: uploadedUrl.trim().isEmpty
            ? 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600'
            : uploadedUrl.trim(),
      );
      await _inventoryRepo.addTool(newTool);
    } catch (e) {
      _errorMessage = 'Failed to add tool: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTool(ToolItem updated) async {
    _setLoading(true);
    try {
      final uploadedUrl = await _storageRepo.uploadImage(
        localPath: updated.imageUrl,
        folder: 'tools',
      );
      await _inventoryRepo.updateTool(updated.copyWith(imageUrl: uploadedUrl));
    } catch (e) {
      _errorMessage = 'Failed to update tool: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTool(String toolId) async {
    _setLoading(true);
    try {
      await _inventoryRepo.deleteTool(toolId);
    } catch (e) {
      _errorMessage = 'Failed to delete tool: $e';
    } finally {
      _setLoading(false);
    }
  }

  // --- CRUD ДЛЯ ЛОКАЦІЙ ---
  Future<void> addLocation({
    required String title,
    required String description,
    String? imageUrl,
  }) async {
    _setLoading(true);
    try {
      final rawUrl = imageUrl?.trim() ?? '';
      final uploadedUrl = rawUrl.isEmpty
          ? 'https://images.unsplash.com/photo-1581244277943-fe4a9c777189?w=600'
          : await _storageRepo.uploadImage(
              localPath: rawUrl,
              folder: 'locations',
            );
      final location = StorageLocation(
        id: 'loc_${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        description: description.trim(),
        imageUrl: uploadedUrl,
      );
      await _inventoryRepo.addLocation(location);
    } catch (e) {
      _errorMessage = 'Failed to add location: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateLocation({
    required String id,
    required String title,
    required String description,
    required String imageUrl,
  }) async {
    _setLoading(true);
    try {
      final uploadedUrl = await _storageRepo.uploadImage(
        localPath: imageUrl,
        folder: 'locations',
      );
      final location = StorageLocation(
        id: id,
        title: title.trim(),
        description: description.trim(),
        imageUrl: uploadedUrl.trim(),
      );
      await _inventoryRepo.updateLocation(location);
    } catch (e) {
      _errorMessage = 'Failed to update location: $e';
    } finally {
      _setLoading(false);
    }
  }

  // --- ВИДАЧА ТА ПОВЕРНЕННЯ ---
  Future<void> borrowTool({
    required String toolId,
    required String borrowerName,
    required String expectedReturnDate,
    required String notes,
  }) async {
    final index = _tools.indexWhere((t) => t.id == toolId);
    if (index == -1) return;

    _setLoading(true);
    try {
      final tool = _tools[index];
      final updatedTool = tool.copyWith(
        status: ToolStatus.taken,
        borrowerName: borrowerName.trim(),
        expectedReturnDate: expectedReturnDate.trim(),
      );
      await _inventoryRepo.updateTool(updatedTool);

      final now = DateTime.now();
      final todayStr =
          '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

      final log = UsageHistoryLog(
        id: 'h_${now.millisecondsSinceEpoch}',
        toolId: tool.id,
        toolName: tool.name,
        toolImageUrl: tool.imageUrl,
        borrowerName: borrowerName.trim(),
        takenDate: todayStr,
        expectedReturnDate: expectedReturnDate.trim(),
        notes: notes.trim(),
      );
      await _inventoryRepo.addHistoryLog(log);
    } catch (e) {
      _errorMessage = 'Failed to borrow tool: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> returnTool({
    required String toolId,
    required ToolCondition conditionAfterReturn,
  }) async {
    _setLoading(true);
    try {
      final toolIndex = _tools.indexWhere((t) => t.id == toolId);
      if (toolIndex != -1) {
        final updatedTool = _tools[toolIndex].copyWith(
          status: ToolStatus.available,
          condition: conditionAfterReturn,
          clearBorrower: true,
        );
        await _inventoryRepo.updateTool(updatedTool);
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
        final updatedLog = _historyLogs[logIndex].copyWith(
          returnedDate: '$todayStr, $timeStr',
          conditionAfterReturn: conditionAfterReturn,
        );
        await _inventoryRepo.updateHistoryLog(updatedLog);
      }
    } catch (e) {
      _errorMessage = 'Failed to return tool: $e';
    } finally {
      _setLoading(false);
    }
  }
}