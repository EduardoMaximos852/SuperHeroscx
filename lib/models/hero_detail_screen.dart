// hero_detail_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/dados/db_herois.dart';


class HeroDetailScreen extends StatefulWidget {
  final Map<String, dynamic> hero;

  const HeroDetailScreen({super.key, required this.hero});

  @override
  State<HeroDetailScreen> createState() => _HeroDetailScreenState();
}

class _HeroDetailScreenState extends State<HeroDetailScreen> {
  List<Map<String, dynamic>> images = [];
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  // Carrega imagens do banco
  Future<void> _loadImages() async {
    final imgs = await DatabaseHelper.instance.getHeroImages(widget.hero['id']);
    setState(() {
      images = imgs;
    });
  }

  // Adicionar imagem da galeria (até 3)
  Future<void> _addImage() async {
    if (images.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você só pode adicionar até 3 imagens.')),
      );
      return;
    }

    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 600,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        await DatabaseHelper.instance.insertHeroImage(widget.hero['id'], pickedFile.path);
        _loadImages();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao selecionar a imagem: $e')),
      );
    }
  }

  // Remover imagem
  Future<void> _removeImage(int id) async {
    await DatabaseHelper.instance.deleteHeroImage(id);
    _loadImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.hero['name'])),
      floatingActionButton: FloatingActionButton(
        onPressed: _addImage,
        child: const Icon(Icons.add_a_photo),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Galeria horizontal
            SizedBox(
              height: 200,
              child: images.isEmpty
                  ? const Center(child: Text('Nenhuma imagem', style: TextStyle(color: Colors.white70)))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        final img = images[index];
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GestureDetector(
                            onLongPress: () => _removeImage(img['id']),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                File(img['imagePath']),
                                width: 150,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetail('Força', widget.hero['strength'].toString()),
                  _buildDetail('Velocidade', widget.hero['speed'].toString()),
                  _buildDetail('Altura', '${widget.hero['height']} m'),
                  _buildDetail('Peso', '${widget.hero['weight']} kg'),
                  _buildDetail('Universo', widget.hero['universe']),
                  _buildDetail('Arqui-inimigo', widget.hero['enemy']),
                  _buildDetail('Fraqueza', widget.hero['weakness']),
                  const SizedBox(height: 10),

                  // Descrição com botão para adicionar imagem
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Descrição:',
                        style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      ElevatedButton.icon(
                        onPressed: _addImage,
                        icon: const Icon(Icons.add_a_photo, size: 18),
                        label: const Text('Adicionar Imagem'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Text(widget.hero['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text('$title: ', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}
