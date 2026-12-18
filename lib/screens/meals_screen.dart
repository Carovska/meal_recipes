
import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({
    super.key,
    required this.category,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService apiService = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<Meal> meals = [];
  List<Meal> filteredMeals = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  Future<void> loadMeals() async {
    try {
      final data = await apiService.getMealsByCategory(widget.category);

      final loadedMeals = data
          .map((item) => Meal.fromJson(item))
          .toList();

      setState(() {
        meals = loadedMeals;
        filteredMeals = loadedMeals;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Не може да се преземат јадењата.';
        isLoading = false;
      });
    }
  }

  Future<void> searchMeals(String query) async {
    if (query.isEmpty) {
      setState(() {
        filteredMeals = meals;
      });
      return;
    }

    try {
      final data = await apiService.searchMeals(query);

      final searchedMeals = data
          .map((item) => Meal.fromJson(item))
          .where((meal) => meals.any((item) => item.id == meal.id))
          .toList();

      setState(() {
        filteredMeals = searchedMeals;
      });
    } catch (e) {
      setState(() {
        filteredMeals = [];
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: searchMeals,
              decoration: InputDecoration(
                hintText: 'Пребарај јадење...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.orange,
                ),
                filled: true,
                fillColor: Colors.orange.withValues(alpha: 0.06),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Colors.orange,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(child: Text(errorMessage!))
                : filteredMeals.isEmpty
                ? const Center(
              child: Text('Нема пронајдени јадења'),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
              const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 280,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.9,
              ),
              itemCount: filteredMeals.length,
              itemBuilder: (context, index) {
                final meal = filteredMeals[index];

                return MealCard(
                  meal: meal,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: meal.id,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
