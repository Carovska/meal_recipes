
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<dynamic>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['categories'] ?? [];
    } else {
      throw Exception('Грешка при преземање категории');
    }
  }

  Future<List<dynamic>> getMealsByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Грешка при преземање јадења');
    }
  }

  Future<List<dynamic>> searchMeals(String query) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(query)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Грешка при пребарување јадења');
    }
  }

  Future<Map<String, dynamic>> getMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['meals'] != null && data['meals'].isNotEmpty) {
        return data['meals'][0];
      }

      throw Exception('Рецептот не е пронајден');
    } else {
      throw Exception('Грешка при преземање рецепт');
    }
  }

  Future<Map<String, dynamic>> getRandomMeal() async {
    final url = Uri.parse('$baseUrl/random.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['meals'] != null && data['meals'].isNotEmpty) {
        return data['meals'][0];
      }

      throw Exception('Не е пронајден случаен рецепт');
    } else {
      throw Exception('Грешка при преземање случаен рецепт');
    }
  }
}

