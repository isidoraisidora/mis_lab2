import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/recipe.dart';
import '../services/meal_api_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String? mealId;
  final Recipe? recipe;

  const RecipeDetailScreen({super.key, this.mealId, this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final _api = MealApiService();
  Recipe? _recipe;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
    if (_recipe == null) _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final recipe = await _api.getRecipe(widget.mealId ?? '');
      if (!mounted) return;
      setState(() => _recipe = recipe);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_recipe?.name ?? 'Recipe')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadRecipe,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _recipe == null
                  ? const Center(child: Text('Recipe not found'))
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                width: double.infinity,
                                height: 220,
                                child: Image.network(
                                  _recipe!.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Center(
                                    child: Icon(Icons.restaurant, size: 64),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _recipe!.name,
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Ingredients',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                ..._recipe!.ingredients.map(
                                  (ingredient) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('• '),
                                        Expanded(child: Text(ingredient)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Instructions',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _recipe!.instructions,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                if (_recipe!.youtubeUrl != null) ...[
                                  const SizedBox(height: 16),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _openYoutube(_recipe!.youtubeUrl!),
                                    icon: const Icon(Icons.play_circle),
                                    label: const Text('Watch on YouTube'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
