import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Replace with your laptop's current IPv4 address from ipconfig
  static const String baseUrl = 'http://192.168.1.8/backend_akun_asana';

  static Future<dynamic> login({
    required String nama,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: {'nama': nama, 'password': password},
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<dynamic> register({
    required String nama,
    required String email,
    required String password,
    required String gender,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        body: {
          'nama': nama,
          'email': email,
          'password': password,
          'gender': gender,
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<dynamic> updateProgress({
    required String nama,
    required int userLevel,
    required int totalStars,
    String? gender,
  }) async {
    try {
      final Map<String, String> body = {
        'nama': nama,
        'user_level': userLevel.toString(),
        'total_stars': totalStars.toString(),
      };
      if (gender != null && gender.isNotEmpty) {
        body['gender'] = gender;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/update_progress.php'),
        body: body,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }
}
