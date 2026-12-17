import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/tool_models.dart';

class InventoryRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  InventoryRepository({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User is not authenticated');
    return user.uid;
  }

  // --- LOCATIONS ---
  Stream<List<StorageLocation>> watchLocations() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('locations')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => StorageLocation.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addLocation(StorageLocation location) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('locations')
        .doc(location.id)
        .set(location.toMap());
  }

  Future<void> updateLocation(StorageLocation location) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('locations')
        .doc(location.id)
        .update(location.toMap());
  }

  // --- TOOLS ---
  Stream<List<ToolItem>> watchTools() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('tools')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ToolItem.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addTool(ToolItem tool) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('tools')
        .doc(tool.id)
        .set(tool.toMap());
  }

  Future<void> updateTool(ToolItem tool) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('tools')
        .doc(tool.id)
        .update(tool.toMap());
  }

  Future<void> deleteTool(String toolId) async {
    final batch = _db.batch();
    batch.delete(
      _db.collection('users').doc(_uid).collection('tools').doc(toolId),
    );
    final logs = await _db
        .collection('users')
        .doc(_uid)
        .collection('usage_history')
        .where('toolId', isEqualTo: toolId)
        .get();
    for (final doc in logs.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // --- USAGE HISTORY ---
  Stream<List<UsageHistoryLog>> watchHistory() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('usage_history')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UsageHistoryLog.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addHistoryLog(UsageHistoryLog log) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('usage_history')
        .doc(log.id)
        .set(log.toMap());
  }

  Future<void> updateHistoryLog(UsageHistoryLog log) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('usage_history')
        .doc(log.id)
        .update(log.toMap());
  }
}