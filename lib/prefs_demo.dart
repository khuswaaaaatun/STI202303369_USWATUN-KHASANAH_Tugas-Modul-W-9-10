// lib/prefs_demo.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsDemoPage extends StatefulWidget {
  const PrefsDemoPage({super.key});

  @override
  State<PrefsDemoPage> createState() => _PrefsDemoPageState();
}

class _PrefsDemoPageState extends State<PrefsDemoPage> {
  final TextEditingController _controller = TextEditingController();
  String _storedText = '';
  bool _darkMode = false;
  // --- Tugas Lanjutan ---
  bool _notifications = false; 
  String _language = 'id';
  final List<String> _availableLanguages = ['id', 'en', 'es'];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _storedText = prefs.getString('greeting') ?? '(kosong)';
      _darkMode = prefs.getBool('darkMode') ?? false;
      _notifications = prefs.getBool('notifications') ?? false;
      _language = prefs.getString('language') ?? 'id';
    });
  }

  Future<void> _saveText() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('greeting', _controller.text);
    _controller.clear();
    _loadPrefs();
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() => _darkMode = value);
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    setState(() => _notifications = value);
  }

  Future<void> _setLanguage(String? value) async {
    if (value != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', value);
      setState(() => _language = value);
    }
  }

 Future<void> _exportJson() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = {
      'greeting': prefs.getString('greeting') ?? '',
      'darkMode': prefs.getBool('darkMode') ?? false,
      'notifications': prefs.getBool('notifications') ?? false,
      'language': prefs.getString('language') ?? 'id',
    };
    final jsonString = jsonEncode(jsonMap);

    // 🚨 PERBAIKAN: Cek mounted sebelum menggunakan context
    if (!mounted) return;
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferensi dalam JSON'),
        content: SelectableText(jsonString),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      brightness: _darkMode ? Brightness.dark : Brightness.light,
      useMaterial3: true,
    );
    return MaterialApp(
      theme: theme,
      home: Scaffold(
        appBar: AppBar(title: const Text('Prefs Demo (Lanjutan)')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                title: const Text('Mode Gelap'),
                value: _darkMode,
                onChanged: _toggleDarkMode,
              ),
              const Divider(),

              // --- TUGAS: PENGATURAN NOTIFIKASI ---
              SwitchListTile(
                title: const Text('Aktifkan Notifikasi'),
                value: _notifications,
                onChanged: _toggleNotifications,
              ),
              const Divider(),

              // --- TUGAS: PENGATURAN BAHASA ---
              ListTile(
                title: const Text('Pilih Bahasa'),
                trailing: DropdownButton<String>(
                  value: _language,
                  items: _availableLanguages
                      .map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase())))
                      .toList(),
                  onChanged: _setLanguage,
                ),
              ),
              const Divider(),

              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                    labelText: 'Tulis salam', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                  onPressed: _saveText, child: const Text('Simpan Salam')),
              const SizedBox(height: 12),
              Text('Tersimpan: ${_storedText.isEmpty ? "(kosong)" : _storedText}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              
              // --- TUGAS: EKSPOR JSON ---
              ElevatedButton.icon(
                onPressed: _exportJson,
                icon: const Icon(Icons.download),
                label: const Text('Ekspor Preferensi ke JSON'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}