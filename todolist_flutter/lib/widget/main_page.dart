import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:todolist_flutter/widget/login_signup.dart';

class MainPage extends StatefulWidget {
  final int userId;
  const MainPage({super.key, required this.userId});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final TextEditingController taskController = TextEditingController();
  List<dynamic> incompleteTasks = [];
  List<dynamic> completeTasks = [];

  @override
  void initState() {
    super.initState();
    fetchAllTasks();
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  Future<void> fetchAllTasks() async {
    await fetchTask(false);
    await fetchTask(true);
  }

  Future<void> fetchTask(bool filter) async {
    try {
      final uri = Uri.parse(
          'http://10.0.2.2:8080/todoapp/tasks?id=${widget.userId}&toggle=${filter}');
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        setState(() {
          if (!filter)
            incompleteTasks = jsonDecode(response.body);
          else
            completeTasks = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> addTask() async {
    final task = taskController.text.trim();
    if (task.isEmpty) return;

    try {
      final uri = Uri.parse('http://10.0.2.2:8080/todoapp/add');
      final body = jsonEncode({"task": task, "user": {"id": widget.userId}});
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );
      if (response.statusCode == 200) {
        taskController.clear();
        await fetchAllTasks();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      final uri = Uri.parse(
          'http://10.0.2.2:8080/todoapp/delete?user_id=${widget.userId}&task_id=$taskId'
      );
      final response = await http.delete(uri);
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      if (response.statusCode == 200) {
        await fetchAllTasks();
      } else {
        print('Failed to delete task');
      }
    } catch (e) {
      print('Error: $e');
    }
  }


  Future<void> toggleTask(int id) async {
    try {
      final uri = Uri.parse('http://10.0.2.2:8080/todoapp/toggle?id=$id');
      final response = await http.put(uri);
      if (response.statusCode == 200) {
        await fetchAllTasks();
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'TodoList',
            style: TextStyle(
              fontSize: 30,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: Icon(Icons.calendar_today_rounded, color: Colors.white),
          backgroundColor: Colors.purple,
          actions: [
            IconButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginSignupPage()),
              ),
              icon: Icon(Icons.logout_rounded, color: Colors.white),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Input field
                TextField(
                  controller: taskController,
                  decoration: InputDecoration(
                    hintText: 'Enter task',
                    suffixIcon: IconButton(
                      onPressed: addTask,
                      icon: Icon(Icons.add_box_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Incomplete tasks
                if (incompleteTasks.isNotEmpty) ...[
                  const Text(
                    'Incomplete Tasks',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: incompleteTasks.length,
                    itemBuilder: (context, index) {
                      final task = incompleteTasks[index];
                      return ListTile(
                        title: Text(task['task'] ?? ''),
                        leading: IconButton(
                          icon: Icon(Icons.circle_outlined),
                          onPressed: () => toggleTask(task['id']),
                        ),
                        trailing: IconButton(
                            onPressed: ()=>deleteTask(task['id']),
                            icon: Icon(Icons.delete_outline_rounded)
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // Completed tasks
                if (completeTasks.isNotEmpty) ...[
                  const Text(
                    'Completed Tasks',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: completeTasks.length,
                    itemBuilder: (context, index) {
                      final task = completeTasks[index];
                      return ListTile(
                        title: Text(
                          task['task'],
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                          ),
                        ),
                        leading: IconButton(
                          icon: Icon(Icons.task_alt_outlined),
                          onPressed: () => toggleTask(task['id']),
                        ),
                        trailing: IconButton(
                            onPressed: ()=>deleteTask(task['id']),
                            icon: Icon(Icons.delete_outline_rounded)
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
