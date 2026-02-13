import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // READ
  static Future<List<Post>> getPosts() async {
    final response = await http.get(Uri.parse(baseUrl));
    final List data = json.decode(response.body);
    return data.map((e) => Post.fromJson(e)).toList();
  }

  // CREATE
  static Future<Post> createPost(Post post) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(post.toJson()),
    );
    return Post.fromJson(json.decode(response.body));
  }

  // UPDATE
  static Future<Post> updatePost(int id, Post post) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(post.toJson()),
    );
    return Post.fromJson(json.decode(response.body));
  }

  // DELETE
  static Future<void> deletePost(int id) async {
    await http.delete(Uri.parse('$baseUrl/$id'));
  }
}
