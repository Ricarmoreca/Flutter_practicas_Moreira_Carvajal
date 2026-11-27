import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/task.dart';

class TaskApiService {
  static const int userId = 1;

  TaskApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://jsonplaceholder.typicode.com',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  Future<List<Task>> getTasks() async {
    final response = await _dio.get<List<dynamic>>(
      '/todos',
      queryParameters: {'userId': userId},
    );

    debugPrint('GET /todos?userId=$userId → HTTP ${response.statusCode}');
    final rows = response.data;
    if (rows == null) {
      throw const FormatException('La respuesta no contiene una lista.');
    }

    return rows.map((row) {
      final json = Map<String, dynamic>.from(row as Map);
      return Task.fromJson(json);
    }).toList();
  }

  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/todos',
      data: {
        'title': title,
        'description': description,
        'priority': priority,
        'completed': false,
        'userId': userId,
      },
    );
    final json = response.data;
    if (json == null) throw const FormatException('Respuesta vacía.');
    return Task.fromJson(json);
  }

  Future<void> updateTask(Task task) async {
    await _dio.patch(
      '/todos/${task.id}',
      data: {
        'title': task.title,
        'description': task.description,
        'priority': task.priority,
        'completed': task.isCompleted,
        'userId': task.userId,
      },
    );
  }

  Future<void> deleteTask(int id) async {
    await _dio.delete('/todos/$id');
  }
}
