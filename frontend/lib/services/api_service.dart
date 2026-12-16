import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/config/api_config.dart';
import '../models/daily_log_model.dart';
import '../models/pattern_model.dart';
import '../models/user_model.dart';
import 'auth_storage.dart';

class ApiService {
  static Future<Map<String, String>> _headers({bool jsonContent = true}) async {
    final token = await AuthStorage.getToken();
    return {
      'Accept': 'application/json',
      if (jsonContent) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static String _extractError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        if (body['errors'] is Map) {
          final errors = body['errors'] as Map;
          if (errors.isNotEmpty) {
            final first = errors.values.first;
            if (first is List && first.isNotEmpty)
              return first.first.toString();
          }
        }
        if (body['message'] != null) return body['message'].toString();
      }
    } catch (_) {}
    return 'Terjadi kesalahan (${response.statusCode})';
  }

  static Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.apiBase}/register'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception(_extractError(res));
    }
    final data = jsonDecode(res.body);
    await AuthStorage.saveToken(data['token']);
    return UserModel.fromJson(data['user']);
  }

  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.apiBase}/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw Exception(_extractError(res));
    }
    final data = jsonDecode(res.body);
    await AuthStorage.saveToken(data['token']);
    return UserModel.fromJson(data['user']);
  }

  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('${ApiConfig.apiBase}/logout'),
        headers: await _headers(),
      );
    } finally {
      await AuthStorage.clearToken();
    }
  }

  static Future<UserModel> getProfile() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.apiBase}/profile'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return UserModel.fromJson(data['user']);
  }

  static Future<UserModel> updateName(String name) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.apiBase}/profile'),
      headers: await _headers(),
      body: jsonEncode({'name': name}),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return UserModel.fromJson(data['user']);
  }
}
