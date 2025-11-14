// lib/task_entity.dart
import 'package:floor/floor.dart';

@Entity(tableName: 'task')
class Task {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String title;
  final String? description;
  final bool isCompleted;

  Task({this.id, required this.title, this.description, this.isCompleted = false});

  Task copyWith({int? id, String? title, String? description, bool? isCompleted}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}