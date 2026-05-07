import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:resep_123230049/models/meal.dart';

class DetailPage extends StatefulWidget {
  final String mealId;

  const DetailPage({super.key, required this.mealId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? _meal;
  bool _isLoading = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _fetchMealDetail();
  }

  Future<void> _fetchMealDetail() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=${widget.mealId}',),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _meal = data['meals'][0];
        });
        _checkFavorite();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat detail resep')));
      }
    }
    setState(() => _isLoading = false);
  }

  void _checkFavorite() {
    final box = Hive.box<Meal>('favorites');
    final isFav = box.values.any((meal) => meal.idMeal == widget.mealId);
    setState(() => _isFavorite = isFav);
  }

  void _toggleFavorite() {
    final box = Hive.box<Meal>('favorites');
    if (_isFavorite) {
      final index = box.values.toList().indexWhere(
        (meal) => meal.idMeal == widget.mealId,
      );
      if (index != -1) {
        box.deleteAt(index);
      }
      setState(() => _isFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dihapus dari favorit')));
    } else {
      final newMeal = Meal(
        idMeal: _meal!['idMeal'],
        strMeal: _meal!['strMeal'],
        strMealThumb: _meal!['strMealThumb'],
      );
      box.add(newMeal);
      setState(() => _isFavorite = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ditambahkan ke favorit')));
    }
  }

  List<String> _getIngredients() {
    if (_meal == null) return [];
    final List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = _meal!['strIngredient$i'];
      final measure = _meal!['strMeasure$i'];
      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        ingredients.add('${measure?.toString().trim() ?? ''} ${ingredient.toString().trim()}'.trim(),
        );
      }
    }
    return ingredients;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _meal?['strMeal'] ?? 'Detail Resep',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.orange,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_meal != null)
            IconButton(
              icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : Colors.white,
              ),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _meal == null
          ? const Center(child: Text('Gagal memuat data'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      _meal!['strMealThumb'] ?? '',
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.broken_image, size: 100),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(_meal!['strMeal'] ?? '',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(Icons.category, color: Colors.orange, size: 18),
                      SizedBox(width: 6),
                      Text('Kategori ${_meal!['strCategory'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.orange, size: 18),
                      SizedBox(width: 6),
                      Text('Asal ${_meal!['strArea'] ?? '-'}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _toggleFavorite,
                      icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(_isFavorite
                            ? 'Hapus dari Favorit'
                            : 'Tambah ke Favorit',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isFavorite
                            ? Colors.red
                            : Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  Text('Bahan-Bahan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  ..._getIngredients().map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Icon(Icons.circle, size: 7, color: Colors.orange,),
                          ),
                          SizedBox(width: 10),

                          Expanded(
                            child: Text(ingredient,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  Text('Cara Memasak',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(_meal!['strInstructions'] ?? '-',
                    style: const TextStyle(fontSize: 14, height: 1.7),
                    textAlign: TextAlign.justify,
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
