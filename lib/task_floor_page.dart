// lib/task_floor_page.dart
import 'package:flutter/material.dart';
import 'app_database.dart';
import 'task_entity.dart';

class TaskFloorPage extends StatefulWidget {
  const TaskFloorPage({super.key});

  @override
  State<TaskFloorPage> createState() => _TaskFloorPageState();
}

class _TaskFloorPageState extends State<TaskFloorPage> {
  late final Future<AppDatabase> _dbFuture;
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dbFuture = $FloorAppDatabase.databaseBuilder('app_floor.db').build();
  }

  Future<void> _add(AppDatabase db) async {
    if (_titleCtrl.text.isEmpty) return;
    await db.taskDao.insertTask(Task(
        title: _titleCtrl.text, description: _descCtrl.text));
    _titleCtrl.clear();
    _descCtrl.clear();
  }

  Future<void> _toggle(AppDatabase db, Task t) async {
    final updatedTask = t.copyWith(isCompleted: !t.isCompleted);
    await db.taskDao.updateTask(updatedTask);
  }

  Future<void> _delete(AppDatabase db, Task t) async {
    await db.taskDao.deleteTask(t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task (Floor) - Stream/Auto-Refresh')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul')),
                TextField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(labelText: 'Deskripsi')),
                const SizedBox(height: 8),
                
                FutureBuilder<AppDatabase>(
                  future: _dbFuture,
                  builder: (context, snapshot) {
                    final db = snapshot.data;
                    return ElevatedButton(
                      onPressed: db == null ? null : () => _add(db),
                      child: const Text('Tambah Task'),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          
          Expanded(
            child: FutureBuilder<AppDatabase>(
              future: _dbFuture,
              builder: (context, dbSnapshot) {
                if (dbSnapshot.connectionState != ConnectionState.done || !dbSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final db = dbSnapshot.data!;
                
                // --- TUGAS: StreamBuilder untuk Auto-Refresh ---
                return StreamBuilder<List<Task>>(
                  stream: db.taskDao.findAllAsStream(),
                  builder: (context, taskSnapshot) {
                    if (!taskSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final tasks = taskSnapshot.data ?? [];

                    if (tasks.isEmpty) {
                      return const Center(child: Text('Tidak ada task.'));
                    }

                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (_, i) {
                        final t = tasks[i];
                        return ListTile(
                          title: Text(t.title),
                          subtitle: Text(t.description ?? ''),
                          leading: IconButton(
                            icon: Icon(t.isCompleted ? Icons.check_box : Icons.check_box_outline_blank),
                            onPressed: () => _toggle(db, t),
                          ),
                          trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _delete(db, t)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}