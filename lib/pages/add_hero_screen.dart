
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:myapp/dados/db_herois.dart';

class AddHeroScreen extends StatefulWidget {
  const AddHeroScreen({super.key});

  @override
  _AddHeroScreenState createState() => _AddHeroScreenState();
}

class _AddHeroScreenState extends State<AddHeroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _universeController = TextEditingController();
  final _enemyController = TextEditingController();
  final _weaknessController = TextEditingController();
  final _descriptionController = TextEditingController();
  double _strength = 50;
  double _speed = 50;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  bool _isFavorite = false;
  File? _image;

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.cyanAccent),
                title: const Text('Galeria', style: TextStyle(color: Colors.white)),
                onTap: () {
                  _pickImageFromGallery();
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder_open, color: Colors.cyanAccent),
                title: const Text('Explorador de Arquivos', style: TextStyle(color: Colors.white)),
                onTap: () {
                  _pickImageFromFiles();
                  Navigator.of(context).pop();
                },
              ),
               ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.cyanAccent),
                title: const Text('Câmera', style: TextStyle(color: Colors.white)),
                onTap: () {
                  _pickImageFromCamera();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImageFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

    Future<void> _pickImageFromCamera() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickImageFromFiles() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null) {
      setState(() {
        _image = File(result.files.single.path!);
      });
    }
  }

  Future<void> _saveHero() async {
    if (_formKey.currentState!.validate()) {
      final newHero = {
        'name': _nameController.text,
        'strength': _strength.toInt(),
        'speed': _speed.toInt(),
        'height': double.tryParse(_heightController.text) ?? 0.0,
        'weight': double.tryParse(_weightController.text) ?? 0.0,
        'universe': _universeController.text,
        'enemy': _enemyController.text,
        'weakness': _weaknessController.text,
        'description': _descriptionController.text,
        'imagePath': _image?.path,
        'isFavorite': _isFavorite ? 1 : 0,
      };
      await DatabaseHelper.instance.insertHero(newHero);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Novo Herói'),
        backgroundColor: const Color(0xFF1A1A1A),
      ),
      backgroundColor: const Color(0xFF0D0D0D),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: const Color(0xFF1A1A1A),
                  backgroundImage: _image != null ? FileImage(_image!) : null,
                  child: _image == null
                      ? const Icon(Icons.add_a_photo, size: 80, color: Colors.cyanAccent)
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              _buildTextFormField(_nameController, 'Nome'),
              _buildTextFormField(_universeController, 'Universo'),
              _buildTextFormField(_enemyController, 'Inimigo Principal'),
              _buildTextFormField(_weaknessController, 'Fraqueza'),
              _buildTextFormField(_descriptionController, 'Descrição', maxLines: 3),
              _buildSlider(
                label: 'Força',
                value: _strength,
                onChanged: (value) => setState(() => _strength = value),
              ),
              _buildSlider(
                label: 'Velocidade',
                value: _speed,
                onChanged: (value) => setState(() => _speed = value),
              ),
              _buildTextFormField(_heightController, 'Altura (m)', keyboardType: TextInputType.number),
              _buildTextFormField(_weightController, 'Peso (kg)', keyboardType: TextInputType.number),
              _buildSwitch(
                label: 'Favorito',
                value: _isFavorite,
                onChanged: (value) => setState(() => _isFavorite = value),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveHero,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Salvar Herói', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label, {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.cyanAccent),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Por favor, insira o $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSlider({required String label, required double value, required ValueChanged<double> onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 100,
            label: value.round().toString(),
            onChanged: onChanged,
            activeColor: Colors.cyanAccent,
            inactiveColor: Colors.grey[700],
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({required String label, required bool value, required ValueChanged<bool> onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.cyanAccent,
          ),
        ],
      ),
    );
  }
}
