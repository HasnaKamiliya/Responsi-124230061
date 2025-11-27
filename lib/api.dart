import 'dart:convert';
import 'package:http/http.dart' as http;
import 'model.dart';

class ApiSource {
  static const String _baseUrl = 'https://restaurant-api.dicoding.dev';

  static Future<List<Restaurant>> getList() async {
    final response = await http.get(Uri.parse('$_baseUrl/list'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      final List<dynamic> data = json['restaurants'];
      return data.map((e) => Restaurant.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat list restoran');
    }
  }

  static Future<List<Restaurant>> search(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl/search?q=$query'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      final List<dynamic> data = json['restaurants'];
      return data.map((e) => Restaurant.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mencari restoran');
    }
  }

  static Future<RestaurantDetail> getDetail(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/detail/$id'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      return RestaurantDetail.fromJson(json);
    } else {
      throw Exception('Gagal memuat detail');
    }
  }
  
  static String imageUrl(String pictureId) {
    return '$_baseUrl/images/small/$pictureId';
  }
}