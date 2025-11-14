// lib/task_sqflite_page.dart
import 'package:flutter/material.dart';
import 'db_helper.dart';

class TaskSqflitePage extends StatefulWidget {
  const TaskSqflitePage({super.key});

  @override
  State<TaskSqflitePage> createState() => _TaskSqflitePageState();
}

class _TaskSqflitePageState extends State<TaskSqflitePage> {
  final List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();

  // --- Paging Variables ---
  final ScrollController _scrollController = ScrollController();
  int _offset = 0;
  final int _limit = 10;
  bool _isLoading = false;
  bool _hasMore = true;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTasks();
    
    // Listener untuk Paging (Load More)
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent && !_isLoading && _hasMore) {
        _loadTasks(isLoadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTasks({bool isLoadMore = false}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      if (!isLoadMore) {
        _tasks.clear();
        _offset = 0;
        _hasMore = true;
      }
    });

    try {
      List<Map<String, dynamic>> data;

      if (_currentQuery.isNotEmpty) {
        // Mode Pencarian: tidak menggunakan Paging
        data = await DbHelper.searchTasks(_currentQuery);
        _hasMore = false;
      } else {
        // Mode Normal: menggunakan Paging
        data = await DbHelper.getAll(limit: _limit, offset: _offset);
        if (data.isEmpty || data.length < _limit) {
          _hasMore = false;
        }
      }

      setState(() {
        if (isLoadMore) {
          _tasks.addAll(data);
        } else {
          _tasks.addAll(data);
        }
        _offset += _limit;
        _isLoading = false;
      });

    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addTask() async {
    if (_titleCtrl.text.isEmpty) return;
    await DbHelper.insert({
      'title': _titleCtrl.text,
      'description': _descCtrl.text,
      'isCompleted': 0,
    });
    _titleCtrl.clear();
    _descCtrl.clear();
    _loadTasks();
  }

  Future<void> _toggleComplete(Map<String, dynamic> t) async {
    final id = t['id'] as int;
    final newVal = (t['isCompleted'] as int) == 1 ? 0 : 1;
    await DbHelper.update(id, {'isCompleted': newVal});
    _loadTasks();
  }

  Future<void> _delete(int id) async {
    await DbHelper.delete(id);
    _loadTasks();
  }
  
  void _performSearch(String query) {
    setState(() {
      _currentQuery = query;
    });
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task (sqflite) - Search & Paging')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Judul')),
                TextField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Deskripsi')),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _addTask, child: const Text('Tambah Task')),
                const Divider(),
                
                // --- Search Input ---
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    labelText: 'Cari Task',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        _performSearch('');
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) => _performSearch(value),
                ),
              ],
            ),
          ),
          const Divider(),
          
          // --- Daftar Task dengan Paging ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _tasks.length + (_isLoading && _hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i < _tasks.length) {
                  final t = _tasks[i];
                  final done = (t['isCompleted'] as int) == 1;
                  return ListTile(
                    title: Text(t['title']),
                    subtitle: Text(t['description'] ?? ''),
                    leading: IconButton(
                      icon: Icon(done ? Icons.check_box : Icons.check_box_outline_blank),
                      onPressed: () => _toggleComplete(t),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(t['id'] as int),
                    ),
                  );
                } else {
                  // Loading Indicator (saat Load More)
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ));
                }
              },
            ),
          ),
          if (_tasks.isEmpty && !_isLoading) 
             Center(child: Text(_currentQuery.isNotEmpty ? 'Tidak ada hasil untuk "$_currentQuery"' : 'Tidak ada task.')),
        ],
      ),
    );
  }
}