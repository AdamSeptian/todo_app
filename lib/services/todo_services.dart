import 'package:dio/dio.dart';
import '../models/todo.dart';

class TodoService {
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'https://unpredictive-inclemently-pierce.ngrok-free.dev/api/',
    headers: {"ngrok-skip-browser-warning": "69420"},
  ));

  Future<List<Todo>> getTodos() async {
    final response = await dio.get('todos');
    List data = response.data;
    return data.map((e) => Todo.fromJson(e)).toList();
  }

  Future<Todo> addTodo(String title, String? description, String? deadline) async {
    final response = await dio.post('todos', data: {
      'title': title,
      'description': description,
      'deadline': deadline,
    });
    return Todo.fromJson(response.data);
  }

  Future<void> updateTodo(Todo todo) async {
    await dio.put('todos/${todo.id}', data: todo.toJson());
  }

  Future<void> deleteTodo(int id) async {
    await dio.delete('todos/$id');
  }
}
