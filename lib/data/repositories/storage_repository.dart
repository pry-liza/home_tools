import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class StorageRepository {
  // Встав свої дані з Supabase -> Project Settings -> API
  static const String _supabaseUrl = 'https://qlqrdwuytdvtgwapbnrp.supabase.co';
  static const String _supabaseAnonKey = 'sb_publishable_USEkP2QnQO3KQv2Xg_1Yfg_5zvPh2dG';
  static const String _bucketName = 'images';

  final FirebaseAuth _auth;

  StorageRepository({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  Future<String> uploadImage({
    required String localPath,
    required String folder, // 'tools', 'locations', 'avatars'
  }) async {
    if (localPath.isEmpty || localPath.startsWith('http')) {
      return localPath;
    }

    final file = File(localPath);
    if (!await file.exists()) {
      return localPath;
    }

    final uid = _auth.currentUser?.uid ?? 'anonymous';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final objectPath = 'users/$uid/$folder/$fileName';

    final uploadUri = Uri.parse(
      '$_supabaseUrl/storage/v1/object/$_bucketName/$objectPath',
    );

    final bytes = await file.readAsBytes();
    final response = await http.post(
      uploadUri,
      headers: {
        'Authorization': 'Bearer $_supabaseAnonKey',
        'apikey': _supabaseAnonKey,
        'Content-Type': 'image/jpeg',
        'x-upsert': 'true',
      },
      body: bytes,
    );

      if (response.statusCode == 200 || response.statusCode == 201) {
      return '$_supabaseUrl/storage/v1/object/public/$_bucketName/$objectPath';
    } else {
      throw Exception(
        'Supabase upload failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}