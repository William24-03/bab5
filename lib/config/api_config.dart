// lib/config/api_config.dart

class ApiConfig {
  // GANTI BASE URL INI SESUAI BACKEND YANG BENAR
  static const String baseUrl = 'https://hmti-news.hppms-sabala.my.id';

  // Endpoints
  static const String loginEndpoint = '$baseUrl/api/login';
  static const String registerEndpoint = '$baseUrl/api/register';
  static const String newsEndpoint = '$baseUrl/api/news';

  // Base URL untuk gambar
  static const String imageBaseUrl = '$baseUrl/public_storage/uploads/posts';

  // Headers default
  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Headers dengan token
  static Map<String, String> headersWithToken(String token) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}
