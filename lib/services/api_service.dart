import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // Use localhost for Web, 10.0.2.2 for Android Emulator
  final String baseUrl = kIsWeb ? 'http://localhost:3000/api/v1' : 'http://10.0.2.2:3000/api/v1';
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'jwt_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders();
      print('[ApiService] POST $url');
      final response = await http.post(url, headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 30));
      return response;
    } on SocketException catch (e) {
      print('[ApiService] SocketException: ${e.message}');
      throw 'Cannot reach backend server. Ensure it is running.';
    } on HttpException catch (e) {
      print('[ApiService] HttpException: ${e.message}');
      throw 'Backend server error.';
    } catch (e) {
      print('[ApiService] Error: $e');
      rethrow;
    }
  }

  Future<http.Response> get(String endpoint) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders();
      print('[ApiService] GET $url');
      final response = await http.get(url, headers: headers)
          .timeout(const Duration(seconds: 30));
      return response;
    } catch (e) {
      print('[ApiService] GET Error: $e');
      rethrow;
    }
  }

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }
}
