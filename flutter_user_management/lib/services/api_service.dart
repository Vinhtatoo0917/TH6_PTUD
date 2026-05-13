import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart' as user_model;
import '../models/auth_response.dart';

class ApiService {
  late Dio _dio;
  late SharedPreferences _prefs;
  String? _token;

  ApiService() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConfig.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConfig.receiveTimeout),
        contentType: 'application/json',
      ),
    );

    // Add interceptor for token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (_token != null) {
            print(
                '🔐 Adding Authorization header: Bearer ${_token!.substring(0, 20)}...');
            options.headers['Authorization'] = 'Bearer $_token';
          } else {
            print('⚠️ No token available!');
          }
          print('📤 Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onError: (error, handler) {
          print('❌ API Error: ${error.response?.statusCode}');
          print('Error Data: ${error.response?.data}');
          if (error.response?.statusCode == 401) {
            // Token expired or invalid
            _clearToken();
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs.getString('auth_token');
  }

  // Auth Endpoints
  Future<AuthResponse> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Registration failed',
      );
    }
  }

  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      );

      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.success && authResponse.token != null) {
        _token = authResponse.token;
        await _prefs.setString('auth_token', _token!);
        await _prefs.setString('user_data', response.data.toString());
      }

      return authResponse;
    } on DioException catch (e) {
      return AuthResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Login failed',
      );
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return response.data['success'] as bool? ?? false;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to change password',
      );
    }
  }

  // Fetch current user profile from API
  Future<user_model.User> getCurrentUserProfile() async {
    try {
      // Get user ID from token
      final userId = int.parse(_dio.options.headers['UserId'] ?? '0');
      if (userId == 0) {
        throw Exception('User ID not found');
      }

      final response = await _dio.get('/users/$userId');
      return user_model.User.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Failed to fetch profile');
    }
  }

  // User Endpoints
  Future<user_model.User> getUserById(int id) async {
    try {
      final response = await _dio.get('/users/$id');
      return user_model.User.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Failed to fetch user');
    }
  }

  Future<List<user_model.User>> getAllUsers() async {
    try {
      final response = await _dio.get('/users');
      final List<dynamic> data = response.data;
      return data
          .map((json) => user_model.User.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Failed to fetch users');
    }
  }

  Future<user_model.User> updateUser(
    int id, {
    required String firstName,
    required String lastName,
    String? phoneNumber,
    String? address,
  }) async {
    try {
      print('API: Updating user $id');
      print(
          'Data: firstName=$firstName, lastName=$lastName, phone=$phoneNumber, address=$address');

      final response = await _dio.put(
        '/users/$id',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'phoneNumber': phoneNumber,
          'address': address,
        },
      );

      print('API Response: ${response.data}');
      return user_model.User.fromJson(response.data);
    } on DioException catch (e) {
      print('API Error: ${e.response?.statusCode}');
      print('Error Message: ${e.response?.data}');
      throw Exception(e.response?.data['message'] ?? 'Failed to update user');
    } catch (e) {
      print('Unexpected Error: $e');
      throw Exception('Failed to update user: $e');
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      await _dio.delete('/users/$id');
      return true;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Failed to delete user');
    }
  }

  Future<bool> toggleUserStatus(int id) async {
    try {
      final response = await _dio.patch('/users/$id/toggle-status');
      return response.statusCode == 200;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to toggle user status',
      );
    }
  }

  Future<bool> updateUserRole(int id, String role) async {
    try {
      final response = await _dio.patch(
        '/users/$id/role',
        data: {'role': role},
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to update user role',
      );
    }
  }

  // Token Management
  Future<void> logout() async {
    _clearToken();
  }

  void _clearToken() {
    _token = null;
    _prefs.remove('auth_token');
    _prefs.remove('user_data');
  }

  bool get isAuthenticated => _token != null;
  String? get token => _token;
}
