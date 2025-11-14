import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewsCrudScreen extends StatefulWidget {
  const NewsCrudScreen({super.key});

  @override
  State<NewsCrudScreen> createState() => _NewsCrudScreenState();
}

class _NewsCrudScreenState extends State<NewsCrudScreen> {
  List<dynamic> newsList = [];
  final picker = ImagePicker();
  File? imageFile;
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final authorController = TextEditingController();

  final baseUrl = ' https://hppms-sabala.my.id/api/news';

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() => newsList = data);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ambil data (${response.statusCode})')),
      );
    }
  }

  Future<void> createNews() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final request = http.MultipartRequest('POST', Uri.parse(baseUrl))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['title'] = titleController.text
      ..fields['description'] = descController.text
      ..fields['author'] = authorController.text;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile!.path),
      );
    }

    final response = await request.send();
    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berita berhasil ditambahkan 🎉')),
      );
      fetchNews();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambah berita (${response.statusCode})'),
        ),
      );
    }
  }

  Future<void> deleteNews(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Berita dihapus ✅')));
      fetchNews();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal hapus (${response.statusCode})')),
      );
    }
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Berita'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Judul'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: authorController,
                decoration: const InputDecoration(labelText: 'Penulis'),
              ),
              const SizedBox(height: 10),
              imageFile != null
                  ? Image.file(imageFile!, height: 100)
                  : const Text('Belum ada gambar'),
              TextButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Pilih Gambar'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(onPressed: createNews, child: const Text('Simpan')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Berita'),
        backgroundColor: const Color(0xFF1877F2),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1877F2),
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: newsList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final item = newsList[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: item['image'] != null
                        ? Image.network(
                            'https://hmti-news.hppms-sabala.my.id/public_storage/${item['image']}',
                            width: 60,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image_not_supported),
                    title: Text(item['title'] ?? 'Tanpa Judul'),
                    subtitle: Text(item['author'] ?? 'Tanpa Penulis'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteNews(item['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
