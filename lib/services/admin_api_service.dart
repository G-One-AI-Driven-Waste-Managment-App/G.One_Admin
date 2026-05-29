import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminApiService {
  // Change this to your backend URL
  // Running Flutter Web locally: use http://localhost:8080/api
  static const String baseUrl =
      'https://gonebackend-production.up.railway.app/api';

  static String? _token;
  static String? get token => _token;
  static bool get isLoggedIn => _token != null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      };

  static const Map<String, String> _publicHeaders = {
    'Content-Type': 'application/json',
  };

  // ── AUTH ──────────────────────────────────────────────
  static Future<bool> login(String username, String password) async {
    try {
      final r = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _publicHeaders,
        body: jsonEncode({'username': username, 'password': password}),
      );
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        _token = data['token'] as String;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static void logout() => _token = null;

  // ── STATS ─────────────────────────────────────────────
  static Future<Map<String, dynamic>> getStats() async {
    final r =
        await http.get(Uri.parse('$baseUrl/admin/stats'), headers: _headers);
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Failed to load stats');
  }

  // ── USERS ─────────────────────────────────────────────
  static Future<List<dynamic>> getUsers() async {
    final r =
        await http.get(Uri.parse('$baseUrl/admin/users'), headers: _headers);
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Failed to load users');
  }

  static Future<void> updatePoints(String userId, int delta) async {
    await http.patch(
      Uri.parse('$baseUrl/admin/users/$userId/points'),
      headers: _headers,
      body: jsonEncode({'delta': delta}),
    );
  }

  static Future<void> deleteUser(String userId) async {
    await http.delete(Uri.parse('$baseUrl/admin/users/$userId'),
        headers: _headers);
  }

  // ── REPORTS ───────────────────────────────────────────
  static Future<List<dynamic>> getReports({String? status}) async {
    final url = status != null
        ? '$baseUrl/admin/reports?status=$status'
        : '$baseUrl/admin/reports';
    final r = await http.get(Uri.parse(url), headers: _headers);
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Failed to load reports');
  }

  static Future<void> assignReport(String reportId, String centerName) async {
    await http.patch(
      Uri.parse('$baseUrl/admin/reports/$reportId/assign'),
      headers: _headers,
      body: jsonEncode({'centerName': centerName}),
    );
  }

  static Future<void> resolveReport(String reportId) async {
    await http.patch(Uri.parse('$baseUrl/admin/reports/$reportId/resolve'),
        headers: _headers);
  }

  static Future<void> deleteReport(String reportId) async {
    await http.delete(Uri.parse('$baseUrl/admin/reports/$reportId'),
        headers: _headers);
  }

  // ── PICKUPS ───────────────────────────────────────────
  static Future<List<dynamic>> getPickups({String? status}) async {
    final url = status != null
        ? '$baseUrl/admin/pickups?status=$status'
        : '$baseUrl/admin/pickups';
    final r = await http.get(Uri.parse(url), headers: _headers);
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Failed to load pickups');
  }

  static Future<void> updatePickupStatus(String pickupId, String status) async {
    await http.patch(
      Uri.parse('$baseUrl/admin/pickups/$pickupId/status'),
      headers: _headers,
      body: jsonEncode({'status': status}),
    );
  }

  // ── CENTERS ───────────────────────────────────────────
  static Future<List<dynamic>> getCenters() async {
    final r =
        await http.get(Uri.parse('$baseUrl/admin/centers'), headers: _headers);
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Failed to load centers');
  }

  static Future<void> addCenter(Map<String, dynamic> center) async {
    await http.post(
      Uri.parse('$baseUrl/admin/centers'),
      headers: _headers,
      body: jsonEncode(center),
    );
  }

  static Future<void> updateCenter(String id, Map<String, dynamic> data) async {
    await http.patch(
      Uri.parse('$baseUrl/admin/centers/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
  }

  static Future<void> deleteCenter(String id) async {
    await http.delete(Uri.parse('$baseUrl/admin/centers/$id'),
        headers: _headers);
  }
}
