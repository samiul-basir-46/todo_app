import 'package:flutter/material.dart';

import '../helper/db_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];
  Set<int> selectedIds = {};

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  Future<void> fetchTodos() async {
    final data = await DatabaseHelper.getTasks();
    setState(() {
      todos = data;
    });
  }

  void _showAddTodoSheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add New Task",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add Task"),
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  final newTask = Todo(
                    title: titleController.text,
                    description: descController.text,
                  );
                  await DatabaseHelper.insertTask(newTask);
                  Navigator.pop(context);
                  fetchTodos();
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleComplete(Todo todo) async {
    final updatedTodo = Todo(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      isDone: todo.isDone == 1 ? 0 : 1,
    );
    await DatabaseHelper.updateTask(updatedTodo);
    fetchTodos();
  }

  Future<void> _deleteTodoById(int id) async {
    await DatabaseHelper.deleteTask(id);
    fetchTodos();
  }

  Future<void> _deleteSelectedTodos() async {
    for (var id in selectedIds) {
      await DatabaseHelper.deleteTask(id);
    }
    setState(() {
      selectedIds.clear();
    });
    fetchTodos();
  }

  @override
  Widget build(BuildContext context) {
    final pending = todos.where((t) => t.isDone == 0).toList();
    final completed = todos.where((t) => t.isDone == 1).toList();

    return Scaffold(
      appBar: AppBar(
        title: selectedIds.isEmpty
            ? const Text('My Todo List')
            : Text('${selectedIds.length} selected'),
        centerTitle: true,
        actions: [
          if (selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelectedTodos,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (pending.isNotEmpty)
            const Text(
              "Pending Tasks",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ...pending.map(
            (todo) => Dismissible(
              key: ValueKey(todo.id),
              background: Container(
                color: Colors.redAccent,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _deleteTodoById(todo.id!),
              child: ListTile(
                onLongPress: () {
                  setState(() {
                    if (selectedIds.contains(todo.id)) {
                      selectedIds.remove(todo.id);
                    } else {
                      selectedIds.add(todo.id!);
                    }
                  });
                },
                title: Text(todo.title),
                subtitle: Text(todo.description),
                trailing: Checkbox(
                  value: selectedIds.contains(todo.id)
                      ? true
                      : (todo.isDone == 1),
                  onChanged: (val) {
                    if (selectedIds.isNotEmpty) {
                      setState(() {
                        if (selectedIds.contains(todo.id)) {
                          selectedIds.remove(todo.id);
                        } else {
                          selectedIds.add(todo.id!);
                        }
                      });
                    } else {
                      _toggleComplete(todo);
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          if (completed.isNotEmpty)
            const Text(
              "Completed Tasks",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ...completed.map(
            (todo) => Dismissible(
              key: ValueKey(todo.id),
              background: Container(
                color: Colors.redAccent,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _deleteTodoById(todo.id!),
              child: ListTile(
                onLongPress: () {
                  setState(() {
                    if (selectedIds.contains(todo.id)) {
                      selectedIds.remove(todo.id);
                    } else {
                      selectedIds.add(todo.id!);
                    }
                  });
                },
                title: Text(
                  todo.title,
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                  ),
                ),
                subtitle: Text(todo.description),
                trailing: Checkbox(
                  value: selectedIds.contains(todo.id)
                      ? true
                      : (todo.isDone == 1),
                  onChanged: (val) {
                    if (selectedIds.isNotEmpty) {
                      setState(() {
                        if (selectedIds.contains(todo.id)) {
                          selectedIds.remove(todo.id);
                        } else {
                          selectedIds.add(todo.id!);
                        }
                      });
                    } else {
                      _toggleComplete(todo);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}
