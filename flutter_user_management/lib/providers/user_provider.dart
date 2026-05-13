import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<User> _users = [];
  User? _selectedUser;
  bool _isLoading = false;
  String? _error;

  UserProvider(this._apiService);

  // Getters
  List<User> get users => _users;
  User? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch all users (Admin/Manager only)
  Future<void> fetchAllUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await _apiService.getAllUsers();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch user by ID
  Future<void> fetchUserById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedUser = await _apiService.getUserById(id);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user
  Future<bool> updateUser(
    int id, {
    required String firstName,
    required String lastName,
    String? phoneNumber,
    String? address,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await _apiService.updateUser(
        id,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        address: address,
      );

      // Update in list
      final index = _users.indexWhere((u) => u.id == id);
      if (index != -1) {
        _users[index] = updatedUser;
      }

      // Update selected user
      if (_selectedUser?.id == id) {
        _selectedUser = updatedUser;
      }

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

  // Delete user
  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.deleteUser(id);
      _users.removeWhere((u) => u.id == id);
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

  // Toggle user status
  Future<bool> toggleUserStatus(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.toggleUserStatus(id);

      // Update in list
      final index = _users.indexWhere((u) => u.id == id);
      if (index != -1) {
        _users[index] = _users[index].copyWith(
          isActive: !_users[index].isActive,
        );
      }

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

  // Update user role
  Future<bool> updateUserRole(int id, String newRole) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.updateUserRole(id, newRole);

      // Update in list
      final index = _users.indexWhere((u) => u.id == id);
      if (index != -1) {
        _users[index] = _users[index].copyWith(role: newRole);
      }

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

  // Search users
  List<User> searchUsers(String query) {
    if (query.isEmpty) return _users;

    return _users
        .where(
          (user) =>
              user.username.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase()) ||
              user.fullName.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  // Filter users by role
  List<User> filterByRole(String role) {
    return _users.where((user) => user.role == role).toList();
  }

  // Filter active users
  List<User> get activeUsers => _users.where((user) => user.isActive).toList();

  // Filter inactive users
  List<User> get inactiveUsers =>
      _users.where((user) => !user.isActive).toList();

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedUser() {
    _selectedUser = null;
    notifyListeners();
  }
}
