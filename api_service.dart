import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/clove_models.dart';

class ApiService {
  // Emulator Android -> 10.0.2.2 | HP fisik via WiFi -> ganti dengan IP laptop (misal 192.168.1.10)
  static String baseUrl = 'http://10.0.2.2/clove/backend/api';

  static Future<List<CloveProduct>> fetchProducts({String query = ''}) async {
    final uri = Uri.parse('$baseUrl/products/index.php?q=${Uri.encodeComponent(query)}');
    final res = await http.get(uri).timeout(const Duration(seconds: 4));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List list = data['products'] ?? [];
      return list.map((e) => CloveProduct.fromJson(e)).toList();
    }
    throw Exception('HTTP ${res.statusCode}');
  }

  static Future<CloveUser?> login(String identifier, String password) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/auth/login.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'identifier': identifier, 'password': password}),
        )
        .timeout(const Duration(seconds: 4));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data['user'] != null) return CloveUser.fromJson(data['user']);
    }
    return null;
  }

  static Future<void> createOrderRemote(Map<String, dynamic> payload) async {
    await http
        .post(
          Uri.parse('$baseUrl/orders/index.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 4));
  }
}
