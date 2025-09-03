import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:myapp/dados/db_herois.dart';
import 'package:myapp/models/hero_detail_screen.dart';
import 'package:myapp/pages/add_hero_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> heroes = [];
  String searchQuery = '';
  String selectedUniverse = 'all';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadHeroes();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadHeroes() async {
    List<Map<String, dynamic>> list;
    if (searchQuery.isNotEmpty) {
      list = await DatabaseHelper.instance.searchHeroes(searchQuery);
    } else {
      list = await DatabaseHelper.instance.getHeroesByUniverse(
        selectedUniverse,
      );
    }
    if (mounted) {
      setState(() => heroes = list);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchQuery = query;
      _loadHeroes();
    });
  }

  void _deleteHero(Map<String, dynamic> hero) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Confirmar exclusão',
          style: TextStyle(color: Colors.cyanAccent),
        ),
        content: Text(
          'Deseja realmente deletar ${hero['name']}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Deletar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteHero(hero['id']);
      _loadHeroes();
    }
  }

  void _toggleFavorite(Map<String, dynamic> hero) async {
    final updatedHero = Map<String, dynamic>.from(hero);
    updatedHero['isFavorite'] = updatedHero['isFavorite'] == 1 ? 0 : 1;
    await DatabaseHelper.instance.updateHero(updatedHero);
    _loadHeroes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddHeroScreen()),
          ).then((_) => _loadHeroes());
        },
        backgroundColor: Colors.cyanAccent,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            AppBar(
              title: const Text(
                'Super Heroes 2025',
                style: TextStyle(
                  color: Color(0xFF00FFFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                style: const TextStyle(color: Colors.white70),
                decoration: InputDecoration(
                  hintText: 'Buscar herói...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.cyanAccent,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1A1A1A).withOpacity(0.8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            _buildUniverseSelector(),
            Expanded(
              child: heroes.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum herói encontrado',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.7,
                          ),
                      itemCount: heroes.length,
                      itemBuilder: (context, index) {
                        final hero = heroes[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HeroDetailScreen(hero: hero),
                              ),
                            ).then((_) => _loadHeroes());
                          },
                          child: _HeroCard(
                            hero: hero,
                            onDelete: () => _deleteHero(hero),
                            onFavorite: () => _toggleFavorite(hero),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUniverseSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildUniverseButton(
            universe: 'all',
            label: 'Todos',
            imagePath: 'assets/universes/todos.jpg',
          ),
          _buildUniverseButton(
            universe: 'Marvel',
            label: 'Marvel',
            imagePath: 'assets/universes/marvel.png',
          ),
          _buildUniverseButton(
            universe: 'DC',
            label: 'DC',
            imagePath: 'assets/universes/dc.png',
          ),
          _buildUniverseButton(
            universe: 'Other',
            label: 'Outros',
            imagePath: 'assets/universes/other.jpeg',
          ),
        ],
      ),
    );
  }

  Widget _buildUniverseButton({
    required String universe,
    required String imagePath,
    required String label,
  }) {
    final isSelected = selectedUniverse == universe;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedUniverse = universe;
          _loadHeroes();
        });
      },
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.cyanAccent, width: 3)
                  : null,
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: 80,
                height: 80,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.cyanAccent : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Map<String, dynamic> hero;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;

  const _HeroCard({
    required this.hero,
    required this.onDelete,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = hero['imagePath'];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Stack(
          children: <Widget>[
            (imagePath != null && imagePath.isNotEmpty)
                ? ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.file(
                      File(imagePath!),
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A).withOpacity(0.5),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.white38,
                          ),
                        );
                      },
                    ),
                  )
                : Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A).withOpacity(0.5),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 80,
                      color: Colors.white38,
                    ),
                  ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hero['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    hero['universe'],
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Column(
                children: [
                  IconButton(
                    icon: Icon(
                      hero['isFavorite'] == 1 ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: onFavorite,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
