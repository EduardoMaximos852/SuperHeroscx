// profile_screen.dart
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Perfil'), backgroundColor: Colors.deepPurpleAccent),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.cyanAccent,
              child: Icon(Icons.person, size: 50, color: Colors.black),
            ),
            SizedBox(height: 20),
            Text('Usuário Geek', style: TextStyle(color: Colors.cyanAccent, fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('Nível: Mestre dos Heróis', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {},
              child: Text('Editar Perfil'),
            )
          ],
        ),
      ),
    );
  }
}
