import 'dart:convert';
import 'package:http/http.dart' as http;
import 'menu_item.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static const String baseUrl = 'https://api-eosin-psi-69.vercel.app/api/menu';
  static const _headers = {'Content-Type': 'application/json'};

  Future<List<MenuItem>> fetchMenuItems() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        return (json.decode(res.body) as List).map((e) => MenuItem.fromJson(e)).toList();
      }
      debugPrint('Failed to load menu: Status ${res.statusCode}');
    } catch (e) {
      debugPrint("Network Error: $e");
    }
    return [];
  }

  Future<bool> saveMenuItem(MenuItem item, bool isUpdate) async {
    try {
      final url = isUpdate ? '$baseUrl/${item.id}' : baseUrl;
      final method = isUpdate ? http.put : http.post;
      final res = await method(Uri.parse(url), headers: _headers, body: json.encode(item.toJson()));
      return res.statusCode == 200;
    } catch (e) {
      debugPrint("Error saving: $e");
      return false;
    }
  }

  Future<bool> deleteMenuItem(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/$id'), headers: const {});
      return res.statusCode == 200;
    } catch (e) {
      debugPrint("Error deleting: $e");
      return false;
    }
  }
}