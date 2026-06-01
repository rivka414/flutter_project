import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'אפליקציית מתכונים',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const RecipeHomePage(),
    );
  }
}

class RecipeHomePage extends StatefulWidget {
  const RecipeHomePage({super.key});

  @override
  State<RecipeHomePage> createState() => _RecipeHomePageState();
}

class _RecipeHomePageState extends State<RecipeHomePage> {
  List<dynamic> _meals = [];
  bool _isLoading = false;

  // פונקציה לביצוע קריאת ה-API
  Future<void> _fetchRecipes() async {
    setState(() {
      _isLoading = true;
    });

    final url = Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=chicken');
    
    try {
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _meals = data['meals'] ?? [];
          _isLoading = false;
        });
      } else {
        throw Exception('שגיאה בטעינת הנתונים');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('שגיאת תקשורת: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchRecipes(); // טעינת המתכונים מיד עם פתיחת האפליקציה
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        title: const Text('מתכוני עוף טעימים'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // מציג אנימציית טעינה
          : _meals.isEmpty
              ? const Center(child: Text('לא נמצאו מתכונים'))
              : ListView.builder(
                  itemCount: _meals.length,
                  itemBuilder: (context, index) {
                    final meal = _meals[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: ListTile(
                        leading: meal['strMealThumb'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  meal['strMealThumb'],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.fastfood),
                        title: Text(
                          meal['strMeal'] ?? 'ללא שם',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(meal['strCategory'] ?? ''),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // כאן אפשר להוסיף מעבר למסך שמציג את הוראות ההכנה (meal['strInstructions'])
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchRecipes,
        tooltip: 'רענן',
        child: const Icon(Icons.refresh),
      ),
    );
  }
}