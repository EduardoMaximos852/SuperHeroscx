// add_hero_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/dados/db_herois.dart';


class AddHeroScreen extends StatefulWidget {
  @override
  State<AddHeroScreen> createState() => _AddHeroScreenState();
}

class _AddHeroScreenState extends State<AddHeroScreen> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  // Campos do herói
  String name = '';
  int strength = 0;
  int speed = 0;
  double height = 0;
  double weight = 0;
  String universe = '';
  String enemy = '';
  String weakness = '';
  String description = '';
  File? image;

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveHero() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Map<String, dynamic> hero = {
        'name': name,
        'strength': strength,
        'speed': speed,
        'height': height,
        'weight': weight,
        'universe': universe,
        'enemy': enemy,
        'weakness': weakness,
        'description': description,
        'imagePath': image?.path,
        'isFavorite': 0,
      };
      await DatabaseHelper.instance.insertHero(hero);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Adicionar Herói'), backgroundColor: Colors.deepPurpleAccent),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[800],
                  backgroundImage: image != null ? FileImage(image!) : null,
                  child: image == null
                      ? Icon(Icons.camera_alt, color: Colors.cyanAccent, size: 50)
                      : null,
                ),
              ),
              SizedBox(height: 20),
              _buildTextField('Nome', (val) => name = val!, validator: (val) => val!.isEmpty ? 'Informe o nome' : null),
              _buildNumberField('Força', (val) => strength = int.parse(val!), max: 100),
              _buildNumberField('Velocidade', (val) => speed = int.parse(val!), max: 100),
              _buildNumberField('Altura (m)', (val) => height = double.parse(val!)),
              _buildNumberField('Peso (kg)', (val) => weight = double.parse(val!)),
              _buildTextField('Universo', (val) => universe = val!),
              _buildTextField('Arqui-inimigo', (val) => enemy = val!),
              _buildTextField('Fraqueza', (val) => weakness = val!),
              _buildTextField('Descrição', (val) => description = val!, maxLines: 3),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveHero,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('Salvar Herói', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, Function(String?) onSaved, {int maxLines = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.cyanAccent),
          filled: true,
          fillColor: Colors.grey[850],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        maxLines: maxLines,
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }

  Widget _buildNumberField(String label, Function(String?) onSaved, {int? max}) {
    return _buildTextField(
      label,
      onSaved,
      validator: (val) {
        if (val == null || val.isEmpty) return 'Informe $label';
        if (max != null && int.tryParse(val)! > max) return '$label máximo $max';
        return null;
      },
    );
  }
}
