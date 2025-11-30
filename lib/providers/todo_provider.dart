import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/todo_services.dart';

class TodoProvider extends ChangeNotifier {
  final TodoService _service = TodoService();
  
  List<Todo> _todos = [];
  bool _isLoading = true;
  String _filter = 'Semua';

  // Getters
  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  // Filtered todos berdasarkan filter aktif
  List<Todo> get filteredTodos {
    if (_filter == 'Selesai') {
      return _todos.where((t) => t.isDone).toList();
    } else if (_filter == 'Belum Selesai') {
      return _todos.where((t) => !t.isDone).toList();
    }
    return _todos;
  }

  // Load todos dari API
  Future<void> loadTodos() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final data = await _service.getTodos();
      _todos = data;
    } catch (e) {
      debugPrint('Error loading todos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tambah todo baru
  Future<void> addTodo(String title, String? description, String? deadline) async {
    if (title.isEmpty) return;
    
    try {
      await _service.addTodo(title, description, deadline);
      await loadTodos();
    } catch (e) {
      debugPrint('Error adding todo: $e');
    }
  }

  // Toggle status todo (selesai/belum selesai)
  Future<void> toggleTodoStatus(Todo todo) async {
    try {
      await _service.updateTodo(Todo(
        id: todo.id,
        title: todo.title,
        isDone: !todo.isDone,
        description: todo.description,
        deadline: todo.deadline,
      ));
      await loadTodos();
    } catch (e) {
      debugPrint('Error toggling todo: $e');
    }
  }

  // Update todo
  Future<void> updateTodo(Todo todo) async {
    try {
      await _service.updateTodo(todo);
      await loadTodos();
    } catch (e) {
      debugPrint('Error updating todo: $e');
    }
  }

  // Hapus todo
  Future<void> deleteTodo(int id) async {
    try {
      await _service.deleteTodo(id);
      await loadTodos();
    } catch (e) {
      debugPrint('Error deleting todo: $e');
    }
  }

  // Set filter
  void setFilter(String newFilter) {
    _filter = newFilter;
    notifyListeners();
  }
}