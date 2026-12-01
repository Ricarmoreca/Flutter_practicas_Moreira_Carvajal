import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/remote_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('translates a connection failure into a useful message', () async {
    final repository = RemoteTaskRepository(
      _FailingTaskApiService(
        getTasksError: DioException(
          requestOptions: RequestOptions(path: '/todos'),
          type: DioExceptionType.connectionError,
        ),
      ),
    );

    await expectLater(
      repository.getTasks(),
      throwsA(
        isA<TaskFailure>().having(
          (failure) => failure.message,
          'message',
          'Revisa tu conexión a internet.',
        ),
      ),
    );
  });

  test('translates an HTTP response failure into a useful message', () async {
    final requestOptions = RequestOptions(path: '/todos');
    final repository = RemoteTaskRepository(
      _FailingTaskApiService(
        getTasksError: DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 404),
          type: DioExceptionType.badResponse,
        ),
      ),
    );

    await expectLater(
      repository.getTasks(),
      throwsA(
        isA<TaskFailure>().having(
          (failure) => failure.message,
          'message',
          'La API respondió con HTTP 404.',
        ),
      ),
    );
  });
}

class _FailingTaskApiService implements TaskApiService {
  _FailingTaskApiService({this.getTasksError});

  final Object? getTasksError;

  @override
  Future<List<Task>> getTasks() async {
    throw getTasksError!;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async => throw UnimplementedError();

  @override
  Future<void> updateTask(Task task) async => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) async => throw UnimplementedError();
}
