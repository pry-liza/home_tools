import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyDefaultCategory = 'pref_default_category';
  static const String _keyLocalAvatarPath = 'pref_local_avatar_path';

  Future<String> getDefaultCategory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDefaultCategory) ?? 'All';
  }

  Future<void> setDefaultCategory(String category) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDefaultCategory, category);
  }

  Future<String?> getLocalAvatarPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLocalAvatarPath);
  }

  Future<void> setLocalAvatarPath(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null || path.isEmpty) {
      await prefs.remove(_keyLocalAvatarPath);
    } else {
      await prefs.setString(_keyLocalAvatarPath, path);
    }
  }
}