class ApiConfig {
  // API Base URL - Change this to your backend URL
  static const String baseUrl = 'http://localhost:5069/api';

  // Endpoints
  static const String authRegister = '$baseUrl/auth/register';
  static const String authLogin = '$baseUrl/auth/login';
  static const String authChangePassword = '$baseUrl/auth/change-password';

  static const String usersGetAll = '$baseUrl/users';
  static const String usersGetById = '$baseUrl/users';
  static const String usersUpdate = '$baseUrl/users';
  static const String usersDelete = '$baseUrl/users';
  static const String usersToggleStatus = '$baseUrl/users';
  static const String usersUpdateRole = '$baseUrl/users';

  // Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
}
