// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/letter.dart'; // ← create this file (see bottom of this message)

class ApiService {
  // For real backend: change this to your actual server URL
  static const String _baseUrl = 'https://your-api-domain.com/api';

  // ────────────────────────────────────────────────
  //    SIMULATED / MOCK MODE (for development & demo)
  //    Comment out when switching to real API
  // ────────────────────────────────────────────────

  /// Simulated login – returns fake token on success, null on failure
  Future<String?> login(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // fake network delay

    // Simple hardcoded check – change these for your test users
    if (username.trim() == 'user' && password == 'pass') {
      return 'fake_jwt_token_abc123xyz789';
    }

    // You can add more test accounts here
    if (username.trim() == 'admin' && password == '123456') {
      return 'admin_token_2026';
    }

    return null; // login failed
  }

  /// Simulated fetch letters – returns fake data based on status
  Future<List<Letter>> fetchLetters(String token, {required String status}) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (token.isEmpty) return [];

    // Simulate different data per status
    List<Map<String, dynamic>> mockData = [];

    switch (status.toLowerCase()) {
      case 'signed':
        mockData = [
          {
            'id': 's1',
            'subject': 'Contract #483 - Approved',
            'body': 'All parties have signed. Document is now legally binding.',
            'date': '2026-02-20',
            'status': 'signed',
          },
          {
            'id': 's2',
            'subject': 'NDA Renewal 2026',
            'body': 'Renewal signed by both parties on Feb 15.',
            'date': '2026-02-15',
            'status': 'signed',
          },
        ];
        break;

      case 'pending':
        mockData = [
          {
            'id': 'p1',
            'subject': 'Invoice #INV-2026-045',
            'body': 'Awaiting signature from client (sent 3 days ago)',
            'date': '2026-02-23',
            'status': 'pending',
          },
          {
            'id': 'p2',
            'subject': 'Service Agreement Update',
            'body': 'Pending review and signature from legal team',
            'date': '2026-02-24',
            'status': 'pending',
          },
        ];
        break;

      case 'not_signed':
        mockData = [
          {
            'id': 'ns1',
            'subject': 'Proposal #PROP-789',
            'body': 'Client has viewed but not signed yet (sent 7 days ago)',
            'date': '2026-02-19',
            'status': 'not_signed',
          },
        ];
        break;

      default:
        mockData = [];
    }

    return mockData.map((json) => Letter.fromJson(json)).toList();
  }

  // ────────────────────────────────────────────────
  //    REAL HTTP IMPLEMENTATION (uncomment when ready)
  // ────────────────────────────────────────────────
  /*
  Future<String?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username.trim(),
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['token'] as String?;
      }
      print('Login failed: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<List<Letter>> fetchLetters(String token, {required String status}) async {
    try {
      final uri = Uri.parse('$_baseUrl/letters?status=$status');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Letter.fromJson(json)).toList();
      } else {
        print('Fetch failed: ${response.statusCode} ${response.body}');
        return [];
      }
    } catch (e) {
      print('Fetch error: $e');
      return [];
    }
  }
  */
}
