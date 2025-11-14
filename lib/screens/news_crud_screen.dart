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

  final baseUrl = 'https://hmti-news.hppms-sabala.my.id/api/posts';

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      setState(() => newsList = jsonDecode(response.body));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ambil data (${response.statusCode})')),
      );
    }
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  // ============================================================
  //                       CREATE NEWS
  // ============================================================
  Future<void> createNews() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final request = http.MultipartRequest('POST', Uri.parse(baseUrl));
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['title'] = titleController.text;
    request.fields['content'] = descController.text;
    request.fields['author'] = authorController.text;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile!.path),
      );
    }

    final response = await request.send();

    if (response.statusCode == 201) {
      Navigator.pop(context);
      fetchNews();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berita berhasil ditambahkan 🎉')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambah berita (${response.statusCode})'),
        ),
      );
    }
  }

  // ============================================================
  //                       UPDATE NEWS (FIXED)
  // ============================================================
  Future<void> updateNews(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final url = '$baseUrl/$id';

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['_method'] = 'PUT';
    request.fields['title'] = titleController.text;
    request.fields['content'] = descController.text;
    request.fields['author'] = authorController.text;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile!.path),
      );
    }

    final response = await request.send();
    final resBody = await http.Response.fromStream(response);

    print("UPDATE RESPONSE: ${resBody.body}");

    if (response.statusCode == 200) {
      Navigator.pop(context);
      fetchNews();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berita berhasil diperbarui ✏️')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update (${response.statusCode})')),
      );
    }
  }

  // ============================================================
  //                       DELETE NEWS (FIXED)
  // ============================================================
  Future<void> deleteNews(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final url = '$baseUrl/$id';

    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['_method'] = 'DELETE';

    final response = await request.send();
    final resBody = await http.Response.fromStream(response);
    print("DELETE RESPONSE: ${resBody.body}");

    if (response.statusCode == 200 || response.statusCode == 204) {
      fetchNews();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berita berhasil dihapus 🗑️')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal hapus (${response.statusCode})')),
      );
    }
  }

  // ============================================================
  //                     SHOW EDIT / ADD DIALOG
  // ============================================================
  void showNewsDialog({bool isEdit = false, Map? data}) {
    if (isEdit && data != null) {
      titleController.text = data['title'];
      descController.text = data['content'];
      authorController.text = data['author'];
      imageFile = null;
    } else {
      titleController.clear();
      descController.clear();
      authorController.clear();
      imageFile = null;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Berita' : 'Tambah Berita'),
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
          ElevatedButton(
            onPressed: () {
              if (isEdit) {
                updateNews(data!['id']);
              } else {
                createNews();
              }
            },
            child: Text(isEdit ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  //                           UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Berita'),
        backgroundColor: Colors.blue,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () => showNewsDialog(isEdit: false),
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
                            "https://hmti-news.hppms-sabala.my.id/public_storage/${item['image']}",
                            width: 60,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image_not_supported),
                    title: Text(item['title']),
                    subtitle: Text(item['author'] ?? '-'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () =>
                              showNewsDialog(isEdit: true, data: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteNews(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
