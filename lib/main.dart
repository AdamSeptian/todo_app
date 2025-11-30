import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/todo.dart';
import 'providers/todo_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => TodoProvider()..loadTodos(),
      child: const MaterialApp(home: TodoPage()),
    ),
  );
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _deadlineController = TextEditingController();

  Future<void> addTodo(BuildContext context) async {
    if (_titleController.text.isEmpty) return;
    
    await context.read<TodoProvider>().addTodo(
      _titleController.text,
      _descController.text,
      _deadlineController.text,
    );
    
    _titleController.clear();
    _descController.clear();
    _deadlineController.clear();
  }

  Future<void> editTodoDialog(BuildContext context, Todo todo) async {
    final TextEditingController editTitle =
        TextEditingController(text: todo.title);
    final TextEditingController editDesc =
        TextEditingController(text: todo.description ?? '');
    final TextEditingController editDeadline =
        TextEditingController(text: todo.deadline ?? '');

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Tugas'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: editTitle,
                  decoration: const InputDecoration(
                    labelText: 'Judul',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: editDesc,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: editDeadline,
                  decoration: const InputDecoration(
                    labelText: 'Deadline (YYYY-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                await context.read<TodoProvider>().updateTodo(Todo(
                  id: todo.id,
                  title: editTitle.text,
                  description: editDesc.text,
                  deadline: editDeadline.text,
                  isDone: todo.isDone,
                ));
                Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List'),
        actions: [
          Consumer<TodoProvider>(
            builder: (context, provider, child) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.filter_list),
                onSelected: (value) {
                  provider.setFilter(value);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'Semua', child: Text('Semua')),
                  const PopupMenuItem(value: 'Selesai', child: Text('Selesai')),
                  const PopupMenuItem(
                      value: 'Belum Selesai', child: Text('Belum Selesai')),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.filteredTodos.isEmpty) {
            return Center(child: Text('Tidak ada tugas (${provider.filter}).'));
          }

          return ListView.builder(
            itemCount: provider.filteredTodos.length,
            itemBuilder: (context, index) {
              final todo = provider.filteredTodos[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  leading: Checkbox(
                    value: todo.isDone,
                    onChanged: (_) => provider.toggleTodoStatus(todo),
                  ),
                  title: Text(
                    todo.title,
                    style: TextStyle(
                      decoration:
                          todo.isDone ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (todo.description != null &&
                          todo.description!.isNotEmpty)
                        Text(todo.description!),
                      if (todo.deadline != null && todo.deadline!.isNotEmpty)
                        Text('Deadline: ${todo.deadline}'),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editTodoDialog(context, todo),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => provider.deleteTodo(todo.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Judul tugas',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(
                  hintText: 'Deskripsi tugas',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _deadlineController,
                decoration: const InputDecoration(
                  hintText: 'Deadline (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => addTodo(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40),
                ),
                child: const Text('Tambah'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}