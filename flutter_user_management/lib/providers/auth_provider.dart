import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;

  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService);

  // Getters
  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isManager => _currentUser?.isManager ?? false;

  // Initialize auth state
  Future<void> initialize() async {
    await _apiService.initialize();
    if (_apiService.isAuthenticated) {
      _token = _apiService.token;
      print('🔐 Token loaded: ${_token?.substring(0, 20)}...');
      _decodeToken();
      print('👤 Current User: ${_currentUser?.id} - ${_currentUser?.username}');
    } else {
      print('⚠️ No token found');
    }
  }

  // Register
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(
        username: username,
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );

      if (response.success) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(
        username: username,
        password: password,
      );

      if (response.success && response.token != null) {
        _token = response.token;
        _decodeToken();
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Change Password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _apiService.logout();
    _currentUser = null;
    _token = null;
    _error = null;
    notifyListeners();
  }

  // Decode JWT token to extract user info
  void _decodeToken() {
    if (_token == null) {
      print('❌ Token is null');
      return;
    }

    try {
      final decodedToken = JwtDecoder.decode(_token!);

      print('=== JWT Token Decoded ===');
      print('All claims: $decodedToken');

      // Use full claim names from .NET
      final nameIdentifierKey =
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier';
      final nameKey =
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name';
      final emailKey =
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress';
      final roleKey =
          'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';

      final userId =
          int.tryParse(decodedToken[nameIdentifierKey]?.toString() ?? '0') ?? 0;
      final username = decodedToken[nameKey]?.toString() ?? '';
      final email = decodedToken[emailKey]?.toString() ?? '';
      final role = decodedToken[roleKey]?.toString() ?? 'User';

      print('User ID: $userId');
      print('Username: $username');
      print('Email: $email');
      print('Role: $role');
      print('FirstName: ${decodedToken['FirstName']}');
      print('LastName: ${decodedToken['LastName']}');
      print('========================');

      if (userId == 0) {
        print('❌ User ID is 0!');
      }

      _currentUser = User(
        id: userId,
        username: username,
        email: email,
        firstName: decodedToken['FirstName']?.toString() ?? '',
        lastName: decodedToken['LastName']?.toString() ?? '',
        role: role,
        isActive: decodedToken['IsActive']?.toString() == 'True',
        createdAt: decodedToken['CreatedAt'] != null
            ? DateTime.parse(decodedToken['CreatedAt'].toString())
            : DateTime.now(),
        phoneNumber: decodedToken['PhoneNumber']?.toString(),
        address: decodedToken['Address']?.toString(),
      );

      print(
          '✅ User decoded: ID=${_currentUser?.id}, Name=${_currentUser?.username}');
    } catch (e) {
      _error = 'Failed to decode token: $e';
      print('❌ Error decoding token: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
