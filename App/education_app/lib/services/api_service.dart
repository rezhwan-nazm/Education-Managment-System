import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/student.dart';

class ApiService {
  // Replace with your computer's IP address if testing on physical device or emulator/simulator quirks
  // Android Emulator: 10.0.2.2
  // Genymotion: 10.0.3.2
  // iOS Simulator: localhost
  // Physical Device: Use 'ipconfig' (Windows) or 'ifconfig' (Mac/Linux) to find LAN IP e.g., 192.168.1.41
  // For Windows/Web/iOS Simulator (same machine): localhost
  // For Android Emulator: 10.0.2.2
  static const String baseUrl = 'http://localhost:3000/api';

  Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('Login Error: $e');
      if (e.toString().contains('ClientException') ||
          e.toString().contains('SocketException')) {
        throw Exception(
          'Cannot connect to server. Please ensure the backend is running.',
        );
      }
      rethrow;
    }
  }

  Future<List<Student>> getStudents() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/students'));

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((json) => Student.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load students');
      }
    } catch (e) {
      debugPrint('Get Students Error: $e');
      rethrow;
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/students'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to add student');
      }
    } catch (e) {
      debugPrint('Add Student Error: $e');
      rethrow;
    }
  }

  Future<void> updateStudent(Student student) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/students/${student.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(student.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update student');
      }
    } catch (e) {
      debugPrint('Update Student Error: $e');
      rethrow;
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/students/$id'));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete student');
      }
    } catch (e) {
      debugPrint('Delete Student Error: $e');
      rethrow;
    }
  }
}
