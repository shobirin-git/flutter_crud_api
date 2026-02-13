import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostFormPage extends StatefulWidget {
  final Post? post;

  PostFormPage({this.post});

  @override
  State<PostFormPage> createState() => _PostFormPageState();
}

class _PostFormPageState extends State<PostFormPage> {
  final titleCtrl = TextEditingController();
  final bodyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.post != null) {
      titleCtrl.text = widget.post!.title;
      bodyCtrl.text = widget.post!.body;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.post == null ? 'Tambah Post' : 'Edit Post'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyCtrl,
              decoration: InputDecoration(labelText: 'Body'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text('Simpan'),
              onPressed: () async {
                final post = Post(
                  id: widget.post?.id ?? DateTime.now().millisecondsSinceEpoch,
                  title: titleCtrl.text,
                  body: bodyCtrl.text,
                );

                // 👉 API dipanggil (boleh, tapi tidak berpengaruh ke list)
                if (widget.post == null) {
                  await ApiService.createPost(post);
                } else {
                  await ApiService.updatePost(post.id!, post);
                }

                // 🔥 INI YANG PALING PENTING
                Navigator.pop(context, post);
              },
            )
          ],
        ),
      ),
    );
  }
}
