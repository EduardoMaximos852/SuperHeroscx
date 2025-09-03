// search_screen.dart
import 'package:flutter/material.dart';
import 'package:myapp/dados/db_herois.dart';

class SearchScreen extends StatefulWidget {
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, dynamic>> heroes = [];
  String query = '';

  Future<void> _searchHeroes(String search) async {
    final allHeroes = await DatabaseHelper.instance.getHeroes();
    setState(() {
      heroes = allHeroes
          .where(
            (hero) =>
                hero['name'].toLowerCase().contains(search.toLowerCase()) ||
                hero['universe'].toLowerCase().contains(search.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buscar Herói'),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Digite nome ou universo...',
                hintStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.search, color: Colors.cyanAccent),
              ),
              onChanged: (value) {
                query = value;
                _searchHeroes(query);
              },
            ),
          ),
          Expanded(
            child: heroes.isEmpty
                ? Center(
                    child: Text(
                      'Nenhum herói encontrado',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : ListView.builder(
                    itemCount: heroes.length,
                    itemBuilder: (context, index) {
                      final hero = heroes[index];
                      return Card(
                        color: Colors.grey[900],
                        margin: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            hero['name'],
                            style: TextStyle(color: Colors.cyanAccent),
                          ),
                          subtitle: Text(
                            'Universo: ${hero['universe']}',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
