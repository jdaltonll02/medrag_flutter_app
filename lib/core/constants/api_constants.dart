class ApiConstants {
  ApiConstants._();

  // TODO: Replace with your actual VM IP or Domain
  static const String baseUrl = 'https://YOUR_VM_IP/api/v1';
  
  static const Duration receiveTimeout = Duration(milliseconds: 30000);
  static const Duration connectionTimeout = Duration(milliseconds: 30000);

  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String profile = '/user/profile';
  static const String query = '/query/submit';
  static const String history = '/query/history';
}
