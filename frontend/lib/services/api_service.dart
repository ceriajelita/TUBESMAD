import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/health_record.dart';
import '../models/advice_response.dart';
import '../utils/constants.dart';
import 'token_service.dart';

class ApiService {
  // Get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final token = await TokenService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Register
  Future<AuthResponse> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(jsonData);
        if (authResponse.data?.token != null) {
          await TokenService.saveToken(authResponse.data!.token!);
          if (authResponse.data?.user != null) {
            await TokenService.saveUser(jsonEncode(authResponse.data!.user!.toJson()));
          }
        }
        return authResponse;
      } else {
        throw Exception(jsonData['message'] ?? 'Registrasi gagal');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Login
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonData);
        if (authResponse.data?.token != null) {
          await TokenService.saveToken(authResponse.data!.token!);
          if (authResponse.data?.user != null) {
            await TokenService.saveUser(jsonEncode(authResponse.data!.user!.toJson()));
          }
        }
        return authResponse;
      } else {
        throw Exception(jsonData['message'] ?? 'Login gagal');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Get Profile
  Future<ApiResponse<User>> getProfile() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profile}'),
        headers: headers,
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonData,
          (data) => User.fromJson(data),
        );
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal mengambil profile');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Get Health Records
  Future<ApiResponse<List<HealthRecord>>> getHealthRecords() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthRecords}'),
        headers: headers,
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonData,
          (data) => (data as List)
              .map((item) => HealthRecord.fromJson(item))
              .toList(),
        );
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal mengambil data kesehatan');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Create Health Record
  Future<ApiResponse<HealthRecord>> createHealthRecord(HealthRecord record) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthRecords}'),
        headers: headers,
        body: jsonEncode(record.toRequestJson()),
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return ApiResponse.fromJson(
          jsonData,
          (data) => HealthRecord.fromJson(data),
        );
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal menyimpan data kesehatan');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Update Health Record
  Future<ApiResponse<HealthRecord>> updateHealthRecord(int id, HealthRecord record) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthRecords}/$id'),
        headers: headers,
        body: jsonEncode(record.toRequestJson()),
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonData,
          (data) => HealthRecord.fromJson(data),
        );
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal mengupdate data kesehatan');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Delete Health Record
  Future<void> deleteHealthRecord(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthRecords}/$id'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final jsonData = jsonDecode(response.body);
        throw Exception(jsonData['message'] ?? 'Gagal menghapus data kesehatan');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Get Chart Data
  Future<ApiResponse<List<dynamic>>> getChartData(String type, {int days = 30}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthCharts}?type=$type&days=$days'),
        headers: headers,
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse.fromJson(
          jsonData,
          (data) => data as List,
        );
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal mengambil data chart');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Get Health Advice
  Future<AdviceResponse> getHealthAdvice() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.healthAdvice}'),
        headers: headers,
      );

      final jsonData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return AdviceResponse.fromJson(jsonData);
      } else {
        throw Exception(jsonData['message'] ?? 'Gagal mengambil saran kesehatan');
      }
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }
}



