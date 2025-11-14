// lib/config/api_config.dart

class ApiConfig {
  // BASE URL BACKEND (pastikan ini benar untuk environment kamu)
  static const String baseUrl = 'https://hmti-news.hppms-sabala.my.id';

  // Endpoints
  static const String loginEndpoint = '$baseUrl/api/login';
  static const String registerEndpoint = '$baseUrl/api/register';
  // posts endpoint (dipakai sebagai "books" di service mu)
  static const String booksEndpoint = '$baseUrl/api/posts';

  // Lokasi base gambar (pastikan backend menyimpan gambar di public_storage)
  static const String imageBaseUrl = '$baseUrl/public_storage/';

  // Default headers
  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Headers dengan token — menerima token nullable
  static Map<String, String> headersWithToken(String? token) {
    if (token == null || token.isEmpty) return headers;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}
