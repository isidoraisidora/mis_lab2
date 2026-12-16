class Recipe {
  final String id;
  final String name;
  final String imageUrl;
  final String instructions;
  final String? youtubeUrl;
  final List<String> ingredients;

  const Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i']?.toString().trim();
      final measure = json['strMeasure$i']?.toString().trim();
      if (ingredient != null && ingredient.isNotEmpty) {
        ingredients.add(measure != null && measure.isNotEmpty
            ? '$measure $ingredient'
            : ingredient);
      }
    }

    final youtube = json['strYoutube']?.toString();
    return Recipe(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      youtubeUrl: youtube == null || youtube.isEmpty ? null : youtube,
      ingredients: ingredients,
    );
  }
}
