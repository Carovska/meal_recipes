
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService apiService = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<Category> categories = [];
  List<Category> filteredCategories = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final data = await apiService.getCategories();

      final loadedCategories = data
          .map((item) => Category.fromJson(item))
          .toList();

      setState(() {
        categories = loadedCategories;
        filteredCategories = loadedCategories;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Не може да се преземат категориите.';
        isLoading = false;
      });
    }
  }

  void searchCategories(String query) {
    setState(() {
      filteredCategories = categories
          .where((category) =>
          category.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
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
        title: const Text('Meal Recipes'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            onPressed: () {
              Navigator.pushNamed(context, '/random');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: searchCategories,
              decoration: InputDecoration(
                hintText: 'Пребарај категорија...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(child: Text(errorMessage!))
                : filteredCategories.isEmpty
                ? const Center(
              child: Text('Нема пронајдени категории'),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(12),

              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 280,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),

              itemCount: filteredCategories.length,
              itemBuilder: (context, index) {
                final category = filteredCategories[index];

                return CategoryCard(
                  category: category,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/meals',
                      arguments: category.name,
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
