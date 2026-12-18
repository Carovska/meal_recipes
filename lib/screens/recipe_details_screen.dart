
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final String mealId;

  const RecipeDetailsScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final ApiService apiService = ApiService();

  Map<String, dynamic>? meal;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadRecipe();
  }

  Future<void> loadRecipe() async {
    try {
      final data = await apiService.getMealDetails(widget.mealId);

      setState(() {
        meal = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Не може да се преземе рецептот.';
        isLoading = false;
      });
    }
  }

  List<Widget> buildIngredients() {
    List<Widget> ingredients = [];

    if (meal == null) return ingredients;

    for (int i = 1; i <= 20; i++) {
      final ingredient = meal!['strIngredient$i'] ?? '';
      final measure = meal!['strMeasure$i'] ?? '';

      if (ingredient.toString().trim().isNotEmpty) {
        ingredients.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.circle,
                  size: 8,
                  color: Colors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$ingredient - $measure',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return ingredients;
  }

  Future<void> openYoutube() async {
    final youtube = meal?['strYoutube'];

    if (youtube != null && youtube.toString().isNotEmpty) {
      final uri = Uri.parse(youtube);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : meal == null
          ? const Center(child: Text('Рецептот не е пронајден'))
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Image.network(
                        meal!['strMealThumb'] ?? '',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.restaurant,
                              size: 50,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                meal!['strMeal'] ?? '',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                children: [
                  if ((meal!['strCategory'] ?? '')
                      .toString()
                      .isNotEmpty)
                    Chip(
                      label: Text(meal!['strCategory']),
                      backgroundColor: Colors.orange.shade50,
                    ),
                  if ((meal!['strArea'] ?? '')
                      .toString()
                      .isNotEmpty)
                    Chip(
                      label: Text(meal!['strArea']),
                      backgroundColor: Colors.orange.shade50,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Состојки',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...buildIngredients(),
              const SizedBox(height: 20),
              const Text(
                'Инструкции за подготовка',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                meal!['strInstructions'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              if ((meal!['strYoutube'] ?? '')
                  .toString()
                  .isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: openYoutube,
                    icon: const Icon(Icons.play_circle),
                    label: const Text('Гледај на YouTube'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
