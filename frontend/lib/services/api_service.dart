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
            if (first is List && first.isNotEmpty) {
              return first.first.toString();
            }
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

  static Future<List<DailyLogModel>> getLogs({String? month}) async {
    final uri = Uri.parse('${ApiConfig.apiBase}/logs')
        .replace(queryParameters: month != null ? {'month': month} : null);
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return (data['logs'] as List<dynamic>)
        .map((e) => DailyLogModel.fromJson(e))
        .toList();
  }

  static Future<List<DailyLogModel>> getFavoriteLogs() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.apiBase}/logs/favorites'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return (data['logs'] as List<dynamic>)
        .map((e) => DailyLogModel.fromJson(e))
        .toList();
  }

  static Future<DailyLogModel> saveLog({
    String? uuid,
    required String logDate,
    required int stressLevel,
    required bool ateBreakfast,
    required bool ateLunch,
    required bool ateDinner,
    required List<String> symptoms,
    required int symptomSeverity,
    required List<String> triggers,
    String? note,
    XFile? photoFile,
    bool removePhoto = false,
  }) async {
    final url = uuid == null
        ? '${ApiConfig.apiBase}/logs'
        : '${ApiConfig.apiBase}/logs/$uuid';

    final request = http.MultipartRequest('POST', Uri.parse(url));
    final token = await AuthStorage.getToken();
    request.headers['Accept'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    if (uuid != null) {
      request.fields['_method'] = 'PUT';
    }
    request.fields['log_date'] = logDate;
    request.fields['stress_level'] = stressLevel.toString();
    request.fields['ate_breakfast'] = ateBreakfast ? '1' : '0';
    request.fields['ate_lunch'] = ateLunch ? '1' : '0';
    request.fields['ate_dinner'] = ateDinner ? '1' : '0';
    request.fields['symptoms'] = jsonEncode(symptoms);
    request.fields['symptom_severity'] = symptomSeverity.toString();
    request.fields['triggers'] = jsonEncode(triggers);
    if (note != null && note.trim().isNotEmpty) {
      request.fields['note'] = note.trim();
    }
    if (removePhoto) {
      request.fields['remove_photo'] = '1';
    }

    if (photoFile != null) {
      final bytes = await photoFile.readAsBytes();
      final safeName = photoFile.name.contains('.')
          ? photoFile.name
          : 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
      request.files.add(
        http.MultipartFile.fromBytes('photo', bytes, filename: safeName),
      );
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(_extractError(res));
    }
    final data = jsonDecode(res.body);
    return DailyLogModel.fromJson(data['log']);
  }

  static Future<DailyLogModel> toggleFavorite(String uuid) async {
    final res = await http.patch(
      Uri.parse('${ApiConfig.apiBase}/logs/$uuid/favorite'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return DailyLogModel.fromJson(data['log']);
  }

  static Future<void> deleteLog(String uuid) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.apiBase}/logs/$uuid'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
  }

  static Future<PatternModel> getPatterns() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.apiBase}/patterns'),
      headers: await _headers(),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res));
    final data = jsonDecode(res.body);
    return PatternModel.fromJson(data);
  }
}
