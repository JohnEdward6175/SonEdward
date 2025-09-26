import 'package:flutter/material.dart';

class TaskPage extends StatefulWidget {
  static const String id = 'task_page';

  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<String> todoTasks = ['Add to list', 'Add to list', 'Add to list'];
  List<String> reminders = ['7:00 AM', 'TODAY! 12NN', 'MON 3:00 AM'];

  final TextEditingController todoController = TextEditingController();
  final TextEditingController reminderController = TextEditingController();

  @override
  void dispose() {
    todoController.dispose();
    reminderController.dispose();
    super.dispose();
  }

  void addTodo() {
    final text = todoController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        todoTasks.add(text);
        todoController.clear();
      });
    }
  }

  void addReminder() {
    final text = reminderController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        reminders.add(text);
        reminderController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // --- Fixed background ---
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Center(child: Text('Background image not found')),
            ),
          ),

          // --- Foreground content ---
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header image
                Center(
                  child: Image.asset(
                    'images/timed.png',
                    height: 130,
                    errorBuilder: (context, error, stackTrace) =>
                    const Text('timed.png not found'),
                  ),
                ),
                const SizedBox(height: 20),

                // TO DO Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TO DO:',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white, // White text
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < todoTasks.length; i++)
                        CheckboxListTile(
                          title: Text(
                            todoTasks[i],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white, // White text
                            ),
                          ),
                          checkColor: Colors.black,
                          activeColor: Colors.white,
                          value: false,
                          onChanged: (_) {
                            setState(() {
                              todoTasks.removeAt(i);
                            });
                          },
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: todoController,
                              style: const TextStyle(color: Colors.white), // White text
                              decoration: InputDecoration(
                                hintText: 'Add new to-do',
                                hintStyle: const TextStyle(color: Colors.white70),
                                border: const OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.3),
                                contentPadding:
                                const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: addTodo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // REMINDERS Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5), // Changed to 0.5
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REMINDERS:',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white, // White text
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < reminders.length; i++)
                        CheckboxListTile(
                          title: Text(
                            reminders[i],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white, // White text
                            ),
                          ),
                          checkColor: Colors.black,
                          activeColor: Colors.white,
                          value: false,
                          onChanged: (_) {
                            setState(() {
                              reminders.removeAt(i);
                            });
                          },
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: reminderController,
                              style: const TextStyle(color: Colors.white), // White text
                              decoration: InputDecoration(
                                hintText: 'Add new reminder',
                                hintStyle: const TextStyle(color: Colors.white70),
                                border: const OutlineInputBorder(),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.3),
                                contentPadding:
                                const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: addReminder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60), // Extra space at bottom
              ],
            ),
          ),
        ],
      ),
    );
  }
}
