// favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:myapp/dados/db_herois.dart';


class FavoritesScreen extends StatefulWidget {
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final data = await DatabaseHelper.instance.getHeroes();
    setState(() {
      favorites = data.where((hero) => hero['isFavorite'] == 1).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Favoritos'), backgroundColor: Colors.deepPurpleAccent),
      body: favorites.isEmpty
          ? Center(child: Text('Nenhum herói favorito ainda', style: TextStyle(color: Colors.white70)))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final hero = favorites[index];
                return Card(
                  color: Colors.grey[900],
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(hero['name'], style: TextStyle(color: Colors.cyanAccent)),
                    subtitle: Text('Universo: ${hero['universe']}', style: TextStyle(color: Colors.white70)),
                  ),
                );
              },
            ),
    );
  }
}
