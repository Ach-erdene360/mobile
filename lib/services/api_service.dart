// Dart convert library - JSON encode/decode
import 'dart:convert';
// HTTP package - HTTP request хийх
import 'package:http/http.dart' as http;
// Product model class
import '../models/product.dart';

// ApiService class - HTTP API сервис
// Static methods - Instance үүсгэхгүйгээр дуудах
class ApiService {
  // baseUrl - API-ийн үндсэн URL (const = compile-time constant)
  static const String baseUrl = 'https://fakestoreapi.com';

  // getProducts() - Бүх бүтээгдэхүнүүдийг авах
  // static - Instance үүсгэхгүйгээр дуудах
  // Future<List<Product>> - Product жагсаалт буцаах async функц
  static Future<List<Product>> getProducts() async {
    try {
      // HTTP GET request хийх
      final response = await http.get(Uri.parse('$baseUrl/products'));

      // Status code 200 (OK) бол амжилттай
      if (response.statusCode == 200) {
        // JSON string-г List<dynamic> болгох
        final List<dynamic> jsonList = json.decode(response.body);
        // JSON list-г Product list болгох (map ашиглах)
        return jsonList.map((json) => Product.fromJson(json)).toList();
      } else {
        // Бусад status code бол алдаа өгөх
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      // Алдаа гарвал алдааны мессеж өгөх
      throw Exception('Failed to load products: $e');
    }
  }

  // getProduct() - Нэг бүтээгдэхүнийг ID-аар авах
  // [id] - Бүтээгдэхүний ID
  static Future<Product> getProduct(int id) async {
    try {
      // HTTP GET request хийх (ID-тэй)
      final response = await http.get(Uri.parse('$baseUrl/products/$id'));
      // Status code 200 (OK) бол амжилттай
      if (response.statusCode == 200) {
        // JSON-г Product object болгох
        return Product.fromJson(json.decode(response.body));
      } else {
        // Бусад status code бол алдаа өгөх
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      // Алдаа гарвал алдааны мессеж өгөх
      throw Exception('Failed to load product: $e');
    }
  }

  // getCategories() - Бүх категориудыг авах
  static Future<List<String>> getCategories() async {
    try {
      // HTTP GET request хийх
      final response = await http.get(
        Uri.parse('$baseUrl/products/categories'), // Categories endpoint
      );
      // Status code 200 (OK) бол амжилттай
      if (response.statusCode == 200) {
        // JSON string-г List<dynamic> болгох
        final List<dynamic> jsonList = json.decode(response.body);
        // List<dynamic>-г List<String> болгох (cast)
        return jsonList.cast<String>();
      } else {
        // Бусад status code бол алдаа өгөх
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      // Алдаа гарвал алдааны мессеж өгөх
      throw Exception('Failed to load categories: $e');
    }
  }

  // getProductsByCategory() - Категориар бүтээгдэхүнүүдийг авах
  // [category] - Категорийн нэр
  static Future<List<Product>> getProductsByCategory(String category) async {
    try {
      // HTTP GET request хийх (category parameter-тэй)
      final response = await http.get(
        Uri.parse('$baseUrl/products/category/$category'),
      );
      // Status code 200 (OK) бол амжилттай
      if (response.statusCode == 200) {
        // JSON string-г List<dynamic> болгох
        final List<dynamic> jsonList = json.decode(response.body);
        // JSON list-г Product list болгох
        return jsonList.map((json) => Product.fromJson(json)).toList();
      } else {
        // Бусад status code бол алдаа өгөх
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      // Алдаа гарвал алдааны мессеж өгөх
      throw Exception('Failed to load products: $e');
    }
  }
}
