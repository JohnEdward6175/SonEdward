import 'package:flutter/material.dart';
import 'sudoku_screen.dart';
import 'rps_game_screen.dart';
import '4pics.dart'; // <-- FourPicsOneWordScreen
import 'leaderboards_screen.dart'; // <-- New leaderboard screen

class GameScreen extends StatelessWidget {
  static const String id = 'game_screen';

  const GameScreen({super.key});

  // --- Game page layout ---
  Widget buildGamePage(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header image (Let's Play)
          Center(
            child: Image.asset(
              'images/gmeHead.png',
              height: 140,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),

          // --- Grid layout for games ---
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2, // 2 per row
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: [
              _buildGameButton(
                context: context,
                imagePath: "images/sudoku.png",
                label: "Sudoku",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SudokuScreen()),
                  );
                },
              ),
              _buildGameButton(
                context: context,
                imagePath: "images/rps.png",
                label: "RPS",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RPSGameScreen()),
                  );
                },
              ),
              _buildGameButton(
                context: context,
                imagePath: "images/cross.png",
                label: "Crossword",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WordSearchScreen()),
                  );
                },
              ),
              _buildGameButton(
                context: context,
                imagePath: "images/leaderboards.png",
                label: "Leaderboards",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LeaderboardsScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Game Button Widget ---
  Widget _buildGameButton({
    required String imagePath,
    required String label,
    BuildContext? context,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
            ),
          ),
          buildGamePage(context),
        ],
      ),
    );
  }
}
