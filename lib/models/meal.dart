class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String? category;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString(),
    );
  }
}
