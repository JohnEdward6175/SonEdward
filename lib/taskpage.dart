import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For formatting AM/PM

class TaskPage extends StatefulWidget {
  static const String id = 'task_page';

  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  // ✅ static lists survive screen switching
  static final List<String> todoTasks = ['Add to list', 'Add to list', 'Add to list'];
  static final List<String> reminders = ['7:00 AM', 'TODAY! 12NN', 'MON 3:00 AM'];

  final TextEditingController todoController = TextEditingController();
  final TextEditingController reminderController = TextEditingController();

  // Real-time clock
  late Timer _clockTimer;
  String currentTime = '';

  @override
  void initState() {
    super.initState();
    _updateTime(); // initialize
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      currentTime = DateFormat('hh:mm a').format(now); // oras, alang seconds, AM/PM
    });
  }

  @override
  void dispose() {
    todoController.dispose();
    reminderController.dispose();
    _clockTimer.cancel();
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
          // papel na bg--- Fixed background ---
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Center(child: Text('Background image not found')),
            ),
          ),

          // TIMED TASK ata?
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header image
                Center(
                  child: Image.asset(
                    'images/timed.png',
                    height: 170,
                    errorBuilder: (context, error, stackTrace) =>
                    const Text('timed.png not found'),
                  ),
                ),
                const SizedBox(height: 0),

                // Real-time Clock
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0), // subtle background
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      currentTime, // Will show HH:MM AM/PM
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 0),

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
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < todoTasks.length; i++)
                        CheckboxListTile(
                          title: Text(
                            todoTasks[i],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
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
                              style: const TextStyle(color: Colors.white),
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

                const SizedBox(height: 10),

                // REMINDERS Section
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
                        'REMINDERS:',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (int i = 0; i < reminders.length; i++)
                        CheckboxListTile(
                          title: Text(
                            reminders[i],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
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
                              style: const TextStyle(color: Colors.white),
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
