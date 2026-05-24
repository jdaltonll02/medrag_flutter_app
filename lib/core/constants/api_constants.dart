class ApiConstants {
  ApiConstants._();

  // -----------------------------------------------------------------------
  // SERVER ADDRESS
  // Set this to the IP or hostname of the machine running the FastAPI server.
  //
  // Local development (server and phone on the same WiFi):
  //   static const String baseUrl = 'http://192.168.x.x:8000/api/v1';
  //
  // Android emulator hitting localhost on the same machine:
  //   static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  //
  // iOS simulator hitting localhost on the same machine:
  //   static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  //
  // Production server with a domain and HTTPS:
  //   static const String baseUrl = 'https://your-domain.com/api/v1';
  // -----------------------------------------------------------------------
  static const String baseUrl = 'http://YOUR_SERVER_IP:8000/api/v1';
  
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
