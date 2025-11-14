// lib/task_api_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'task_api_model.g.dart';

@JsonSerializable()
class TaskApiModel {
  final int? id;
  final int userId;
  final String title;
  final bool completed;

  TaskApiModel({
    this.id,
    required this.userId,
    required this.title,
    this.completed = false,
  });

  factory TaskApiModel.fromJson(Map<String, dynamic> json) => _$TaskApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$TaskApiModelToJson(this);

  TaskApiModel copyWith({bool? completed, int? id}) {
    return TaskApiModel(
      id: id ?? this.id,
      userId: userId,
      title: title,
      completed: completed ?? this.completed,
    );
  }
}