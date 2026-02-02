import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  static const String baseUrl = 'http://localhost:3000'; // iOS Simulator / Web

  static Future<String?> getToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('token');
  }

  static Future<void> setToken(String? token) async {
    final sp = await SharedPreferences.getInstance();
    if (token == null) {
      await sp.remove('token');
    } else {
      await sp.setString('token', token);
    }
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static String? _extractError(String body) {
    try {
      final d = jsonDecode(body);
      if (d is Map && d['error'] is String) return d['error'] as String;
    } catch (_) {}
    return null;
  }

  static Future<void> register(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Rejestracja nieudana');
  }

  static Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Logowanie nieudane');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['token'] as String?;
    if (token == null) throw Exception('Brak tokenu');
    await setToken(token);
  }

  static Future<Map<String, dynamic>> wallet() async {
    final res = await http.get(Uri.parse('$baseUrl/api/wallet'), headers: await _headers(auth: true));
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Błąd portfela');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<void> topup(double amount) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/wallet/topup'),
      headers: await _headers(auth: true),
      body: jsonEncode({'amount': amount}),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Błąd doładowania');
  }

  static Future<Map<String, dynamic>> rates() async {
    final res = await http.get(Uri.parse('$baseUrl/api/rates/current'), headers: await _headers(auth: true));
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Błąd kursów');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<void> exchange(String side, String currency, double amount) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/exchange'),
      headers: await _headers(auth: true),
      body: jsonEncode({'side': side, 'currency': currency, 'amount': amount}),
    );
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Błąd wymiany');
  }

  static Future<List<dynamic>> transactions() async {
    final res = await http.get(Uri.parse('$baseUrl/api/transactions'), headers: await _headers(auth: true));
    if (res.statusCode != 200) throw Exception(_extractError(res.body) ?? 'Błąd historii');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['transactions'] as List<dynamic>? ?? []);
  }
}
