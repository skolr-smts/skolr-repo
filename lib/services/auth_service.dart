import 'dart:convert';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────────────────
//  Change this to your actual server URL.
//  If testing on a physical phone:  use your computer's local IP e.g. 192.168.1.5
//  If testing on Android emulator:  use http://10.0.2.2:3000
//  If testing on iOS simulator:     use http://localhost:3000
// ─────────────────────────────────────────────────────────────────────────────
const String _baseUrl = 'http://192.168.3.57:3000';

class AuthService {
  // ── LOGIN ──────────────────────────────────────────────────────────────────
  // Pass either email or studentId (the other can be empty string)
  static Future<Map<String, dynamic>> login({
    required String emailOrStudentId,
    required String password,
  }) async {
    try {
      // Detect whether the input is an email or a student ID
      final bool isEmail = emailOrStudentId.contains('@');

      final Map<String, String> body = {
        if (isEmail) 'email': emailOrStudentId.trim(),
        if (!isEmail) 'studentId': emailOrStudentId.trim(),
        'password': password,
      };

      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data;
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Cannot reach server. Check your connection.\n$e',
      };
    }
  }

  // ── REGISTER ───────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String studentId = '',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'studentId': studentId,
            }),
          )
          .timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Cannot reach server. Check your connection.\n$e',
      };
    }
  }

  // ── GET PROFILE ────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Cannot reach server.\n$e',
      };
    }
  }
}