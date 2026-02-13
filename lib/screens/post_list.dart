import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import 'post_form.dart';

class PostListPage extends StatefulWidget {
  @override
  State<PostListPage> createState() => _PostListPageState();
}

class _PostListPageState extends State<PostListPage> {
  List<Post> allPosts = [];
  List<Post> filteredPosts = [];
  bool isLoading = true;

  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadPosts();

    searchCtrl.addListener(() {
      filterPosts(searchCtrl.text);
    });
  }

  Future<void> loadPosts() async {
    final posts = await ApiService.getPosts();
    setState(() {
      allPosts = posts;
      filteredPosts = posts;
      isLoading = false;
    });
  }

  void filterPosts(String keyword) {
    setState(() {
      filteredPosts = allPosts
          .where((post) =>
              post.title.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    });
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter CRUD'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan title...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PostFormPage()),
          );

          // 🔥 Tambah data langsung ke list (tanpa reload API)
          if (result != null && result is Post) {
            setState(() {
              allPosts.insert(0, result);
              filterPosts(searchCtrl.text);
            });
          }
        },
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredPosts.isEmpty
              ? const Center(child: Text('Data tidak ditemukan'))
              : ListView.builder(
                  itemCount: filteredPosts.length,
                  itemBuilder: (context, i) {
                    final post = filteredPosts[i];
                    return ListTile(
                      title: Text(post.title),
                      subtitle: Text(post.body),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await ApiService.deletePost(post.id ?? 0);
                          setState(() {
                            allPosts.remove(post);
                            filterPosts(searchCtrl.text);
                          });
                        },
                      ),
                      onTap: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PostFormPage(post: post),
                          ),
                        );

                        if (updated != null && updated is Post) {
                          setState(() {
                            final index = allPosts.indexOf(post);
                            allPosts[index] = updated;
                            filterPosts(searchCtrl.text);
                          });
                        }
                      },
                    );
                  },
                ),
    );
  }
}
