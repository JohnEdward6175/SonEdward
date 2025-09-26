import 'package:flutter/material.dart';
import 'game_screen.dart'; // Adjust this import if needed

class LeaderboardsScreen extends StatelessWidget {
  const LeaderboardsScreen({super.key});

  // Example leaderboards
  final List<Map<String, dynamic>> sudokuLeaderboard = const [
    {'name': 'Alice', 'score': 120},
    {'name': 'Bob', 'score': 100},
    {'name': 'Charlie', 'score': 80},
  ];

  final List<Map<String, dynamic>> crosswordLeaderboard = const [
    {'name': 'Alice', 'score': 90},
    {'name': 'Bob', 'score': 70},
    {'name': 'Charlie', 'score': 50},
  ];

  final List<Map<String, dynamic>> rpsLeaderboard = const [
    {'name': 'Alice', 'score': 10},
    {'name': 'Bob', 'score': 8},
    {'name': 'Charlie', 'score': 5},
  ];

  Widget _buildLeaderboardPanel(
      String title, List<Map<String, dynamic>> leaderboard) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white.withOpacity(0.9),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(thickness: 1, color: Colors.black38),
            ...leaderboard.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry['name'], style: const TextStyle(fontSize: 16)),
                    Text(entry['score'].toString(),
                        style: const TextStyle(fontSize: 16)),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Removed the top-right close button
      ),
      body: Stack(
        children: [
          // Stretch paper background to cover entire screen
          SizedBox.expand(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover, // stretches to fill screen
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _buildLeaderboardPanel('SUDOKU', sudokuLeaderboard),
                  _buildLeaderboardPanel('Crossword', crosswordLeaderboard),
                  _buildLeaderboardPanel(
                      'Rock, Paper, Scissors', rpsLeaderboard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
