// lib/services/book_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class BookService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// GET ALL POSTS (returns List)
  Future<List<dynamic>> getBooks() async {
    final token = await _getToken();
    final headers = ApiConfig.headersWithToken(token);

    final response = await http.get(
      Uri.parse(ApiConfig.booksEndpoint),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      // API bisa mengembalikan { data: [...] } atau langsung list
      if (body is Map && body.containsKey('data')) {
        return body['data'] as List<dynamic>;
      } else if (body is List) {
        return body;
      } else {
        return [];
      }
    } else {
      throw Exception("Gagal mengambil data (${response.statusCode})");
    }
  }

  /// CREATE POST (multipart, optional image)
  Future<bool> createBook({
    required String title,
    required String author,
    required String description,
    File? image,
  }) async {
    final token = await _getToken();

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(ApiConfig.booksEndpoint),
    );

    request.headers.addAll(ApiConfig.headersWithToken(token));
    request.fields['title'] = title;
    request.fields['author'] = author;
    request.fields['content'] = description; // backend posts memakai 'content'

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);
    return streamed.statusCode == 201 || streamed.statusCode == 200;
  }

  /// UPDATE POST (multipart with _method=PUT)
  Future<bool> updateBook({
    required int id,
    required String title,
    required String author,
    required String description,
    File? image,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse('${ApiConfig.booksEndpoint}/$id');
    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll(ApiConfig.headersWithToken(token));
    request.fields['_method'] = 'PUT';
    request.fields['title'] = title;
    request.fields['author'] = author;
    request.fields['content'] = description;

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamed = await request.send();
    return streamed.statusCode == 200;
  }

  /// DELETE POST
  Future<bool> deleteBook(int id) async {
    final token = await _getToken();
    final headers = ApiConfig.headersWithToken(token);

    final response = await http.delete(
      Uri.parse('${ApiConfig.booksEndpoint}/$id'),
      headers: headers,
    );

    return response.statusCode == 200 || response.statusCode == 204;
  }
}
