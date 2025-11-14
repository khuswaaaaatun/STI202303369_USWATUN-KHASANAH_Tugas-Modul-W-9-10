// lib/task_dao.dart
import 'package:floor/floor.dart';
import 'task_entity.dart';

@dao
abstract class TaskDao {
  // --- TUGAS: Mengubah kueri menjadi STREAM ---
  @Query('SELECT * FROM task ORDER BY id DESC')
  Stream<List<Task>> findAllAsStream();

  @Query('SELECT * FROM task ORDER BY id DESC')
  Future<List<Task>> findAll();
  
  @insert
  Future<int> insertTask(Task task);

  @update
  Future<int> updateTask(Task task);
  
  @delete
  Future<int> deleteTask(Task task);
}