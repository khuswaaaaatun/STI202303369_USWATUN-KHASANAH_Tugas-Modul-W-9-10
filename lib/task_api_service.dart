// lib/task_api_service.dart
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'task_api_model.dart';

// --- MASALAH ADA DI SINI: RETROFIT PERLU 'part of' ---
// (Biasanya diabaikan karena Retrofit Generator sudah pintar, tapi mari kita pastikan)
part 'task_api_service.g.dart'; // Jangan dihapus!

@RestApi(baseUrl: "https://jsonplaceholder.typicode.com")
abstract class TaskApiService {
  // Redirecting constructor perlu part of di file .g.dart
  factory TaskApiService(Dio dio, {String baseUrl}) = _TaskApiService;

  // READ (GET)
  @GET("/todos")
  Future<List<TaskApiModel>> getTasks();

  // CREATE (POST)
  @POST("/todos")
  Future<TaskApiModel> createTask(@Body() TaskApiModel task);

  // UPDATE (PUT)
  @PUT("/todos/{id}")
  Future<TaskApiModel> updateTask(@Path("id") int id, @Body() TaskApiModel task);

  // DELETE (DELETE)
  @DELETE("/todos/{id}")
  Future<void> deleteTask(@Path("id") int id);
}