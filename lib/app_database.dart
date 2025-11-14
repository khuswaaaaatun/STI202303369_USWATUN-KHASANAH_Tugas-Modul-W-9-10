// lib/app_database.dart
import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'task_entity.dart'; // <-- Pastikan ini ada
import 'task_dao.dart'; // <-- Pastikan ini ada

// 🚨 BARIS INI WAJIB ADA. Ini yang mencoba mencari file g.dart
part 'app_database.g.dart';

@Database(version: 1, entities: [Task])
abstract class AppDatabase extends FloorDatabase {
  TaskDao get taskDao;
}