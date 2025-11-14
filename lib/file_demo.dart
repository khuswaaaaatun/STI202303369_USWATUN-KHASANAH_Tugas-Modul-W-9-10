// lib/file_demo.dart
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

// --- Model Profil ---
class UserProfile {
  final String name;
  final int age;

  UserProfile({required this.name, required this.age});

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'],
        age: json['age'],
      );
}

class FileDemoPage extends StatefulWidget {
  const FileDemoPage({super.key});

  @override
  State<FileDemoPage> createState() => _FileDemoPageState();
}

class _FileDemoPageState extends State<FileDemoPage> {
  int _counter = 0;
  // --- Tugas Lanjutan ---
  UserProfile? _userProfile;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _readCounter();
    _readProfile();
  }

  // --- Counter Logic (Bawaan Modul) ---
  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/counter.txt');
  }

  Future<void> _readCounter() async {
    try {
      final file = await _localFile;
      final content = await file.readAsString();
      setState(() => _counter = int.tryParse(content) ?? 0);
    } catch (_) {
      setState(() => _counter = 0);
    }
  }

  Future<void> _writeCounter(int value) async {
    final file = await _localFile;
    await file.writeAsString('$value');
  }

  // --- Tugas Lanjutan: Profile JSON Logic ---
  Future<File> get _profileFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/profile.json');
  }

  Future<void> _readProfile() async {
    try {
      final file = await _profileFile;
      final jsonString = await file.readAsString();
      final jsonMap = jsonDecode(jsonString);
      setState(() {
        _userProfile = UserProfile.fromJson(jsonMap);
      });
    } catch (_) {
      setState(() => _userProfile = null);
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text;
    final age = int.tryParse(_ageCtrl.text);

    if (name.isNotEmpty && age != null) {
      final profile = UserProfile(name: name, age: age);
      final jsonString = jsonEncode(profile.toJson());
      final file = await _profileFile;
      await file.writeAsString(jsonString);

      _nameCtrl.clear();
      _ageCtrl.clear();
      _readProfile();
    }
  }

  Future<void> _deleteProfile() async {
    try {
      final file = await _profileFile;
      if (await file.exists()) {
        await file.delete();
        _readProfile();
      }
    } catch (_) {
      // Ignore error if file doesn't exist
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('File Demo (Lanjutan)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Bagian Counter ---
            const Text('Demo Counter (counter.txt)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Center(
                child: Text('Counter: $_counter',
                    style: const TextStyle(fontSize: 24))),
            const Divider(),

            // --- Bagian Profile JSON (Tugas Lanjutan) ---
            const Text('Demo Profile (profile.json)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // Input Form
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: _ageCtrl, decoration: const InputDecoration(labelText: 'Usia'), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _saveProfile, child: const Text('Simpan Profil')),
            const SizedBox(height: 10),

            // Display Profile
            if (_userProfile != null) ...[
              Card(
                child: ListTile(
                  title: Text('Nama: ${_userProfile!.name}'),
                  subtitle: Text('Usia: ${_userProfile!.age}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: _deleteProfile,
                  ),
                ),
              ),
            ] else ...[
              const Text('Profil belum tersimpan.', textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          setState(() => _counter += 1);
          await _writeCounter(_counter);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}