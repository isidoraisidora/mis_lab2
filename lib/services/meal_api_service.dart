import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/recipe.dart';

class MealApiService {
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<MealCategory>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['categories'] as List<dynamic>? ?? [])
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php')
        .replace(queryParameters: {'c': category});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['meals'] as List<dynamic>? ?? [])
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php')
        .replace(queryParameters: {'s': query});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['meals'] as List<dynamic>? ?? [])
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Recipe> getRecipe(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php')
        .replace(queryParameters: {'i': id});
    final response = await http.get(uri);
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>? ?? [];
    if (meals.isEmpty) throw Exception('Recipe not found');
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Recipe> getRandomRecipe() async {
    final response = await http.get(Uri.parse('$_baseUrl/random.php'));
    _checkResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>? ?? [];
    if (meals.isEmpty) throw Exception('Random recipe not found');
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('API returned status ${response.statusCode}');
    }
  }
}
