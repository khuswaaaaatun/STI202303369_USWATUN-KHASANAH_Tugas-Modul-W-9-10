// lib/task_api_page.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'task_api_model.dart';
import 'task_api_service.dart';

class TaskApiPage extends StatefulWidget {
  const TaskApiPage({super.key});

  @override
  State<TaskApiPage> createState() => _TaskApiPageState();
}

class _TaskApiPageState extends State<TaskApiPage> {
  late final TaskApiService _apiService;
  List<TaskApiModel> _tasks = [];
  bool _isLoading = false;
  final TextEditingController _titleCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Inisialisasi Dio
    final dio = Dio();
    // --- TUGAS: Set timeout (Contoh Error Handling) ---
    dio.options.connectTimeout = const Duration(seconds: 5); 
    dio.options.receiveTimeout = const Duration(seconds: 5);
    _apiService = TaskApiService(dio);
    _loadTasks();
  }

  // --- READ (GET) + Error Handling ---
  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _tasks.clear();
    });
    try {
      final allTasks = await _apiService.getTasks();
      setState(() {
        _tasks = allTasks.take(10).toList(); 
      });
    } on DioException catch (e) {
      // --- TUGAS: Penanganan Error Dio (Timeout, Network Issue) ---
      _showErrorSnackbar("Gagal memuat task: ${e.type.name}. Cek koneksi.");
    } catch (e) {
      _showErrorSnackbar("Terjadi error tak terduga: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- CREATE (POST) ---
  Future<void> _addTask() async {
    if (_titleCtrl.text.isEmpty) return;
    final newTask = TaskApiModel(userId: 1, title: _titleCtrl.text, completed: false);
    _titleCtrl.clear();
    
    try {
      final createdTask = await _apiService.createTask(newTask);
      _showSuccessSnackbar("Task berhasil ditambahkan (ID simulasi: ${createdTask.id})");

      // Tambahkan ke daftar lokal (simulasi berhasil)
      setState(() {
         // Beri ID unik lokal sementara karena JSONPlaceholder mengembalikan ID 201
         _tasks.insert(0, createdTask.copyWith(id: DateTime.now().millisecondsSinceEpoch, completed: false)); 
      });

    } on DioException catch (e) {
      _showErrorSnackbar("Gagal menambah task: ${e.message}");
    }
  }

  // --- UPDATE (PUT) ---
  Future<void> _toggleComplete(TaskApiModel task) async {
    final updatedTask = task.copyWith(completed: !task.completed);
    
    try {
      // JSONPlaceholder tidak benar-benar menyimpan perubahan, ini simulasi sukses
      await _apiService.updateTask(task.id ?? 1, updatedTask);
      
      // Update daftar lokal
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        setState(() => _tasks[index] = updatedTask);
      }
      _showSuccessSnackbar("Task di-update (Simulasi berhasil)");
      
    } on DioException catch (e) {
      _showErrorSnackbar("Gagal update task: ${e.message}");
    }
  }

  // --- DELETE (DELETE) ---
  Future<void> _deleteTask(TaskApiModel task) async {
    try {
      // JSONPlaceholder akan selalu mengembalikan 200/204, ini simulasi sukses
      await _apiService.deleteTask(task.id ?? 1); 
      
      // Hapus dari daftar lokal
      setState(() {
        _tasks.removeWhere((t) => t.id == task.id);
      });
      _showSuccessSnackbar("Task berhasil dihapus (Simulasi)");

    } on DioException catch (e) {
      _showErrorSnackbar("Gagal menghapus task: ${e.message}");
    }
  }
  
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
  
  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task (API) - CRUD & Error Handling'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks)
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul Task Baru')),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _addTask, child: const Text('Tambah Task (POST)')),
                const Divider(),
              ],
            ),
          ),
          
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: _tasks.isEmpty
                      ? const Center(child: Text('Tidak ada task atau gagal memuat.'))
                      : ListView.builder(
                          itemCount: _tasks.length,
                          itemBuilder: (context, i) {
                            final t = _tasks[i];
                            return ListTile(
                              title: Text(t.title),
                              subtitle: Text('ID: ${t.id}'),
                              leading: IconButton(
                                icon: Icon(t.completed ? Icons.check_box : Icons.check_box_outline_blank),
                                onPressed: () => _toggleComplete(t),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _deleteTask(t),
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