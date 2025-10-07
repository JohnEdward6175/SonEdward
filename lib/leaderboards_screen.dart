import 'package:flutter/material.dart';

// Import your game screens
import 'sudoku_screen.dart';
import '4pics.dart';
import 'rps_game_screen.dart';

class LeaderboardsScreen extends StatefulWidget {
  const LeaderboardsScreen({super.key});

  @override
  State<LeaderboardsScreen> createState() => _LeaderboardsScreenState();
}

class _LeaderboardsScreenState extends State<LeaderboardsScreen> {
  // Empty leaderboards (start with no scores)
  List<Map<String, dynamic>> sudokuScores = [];
  List<Map<String, dynamic>> wordSearchScores = [];
  List<Map<String, dynamic>> rpsScores = [];

  void _addScore(String game, String player, int score) {
    setState(() {
      List<Map<String, dynamic>> targetList;

      if (game == "Sudoku") {
        targetList = sudokuScores;
      } else if (game == "Word Search") {
        targetList = wordSearchScores;
      } else {
        targetList = rpsScores;
      }

      targetList.add({"player": player, "score": score});
      targetList.sort((a, b) => b["score"].compareTo(a["score"])); // Highest first
    });
  }

  Widget _buildLeaderboardPanel(
      String title,
      List<Map<String, dynamic>> scores,
      Future<Map<String, dynamic>?> Function() onRedirect,
      ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            Table(
              border: TableBorder.all(color: Colors.black54, width: 1),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
              },
              children: [
                const TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Player", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Score", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                for (var entry in scores)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(entry["player"].toString()),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(entry["score"].toString()),
                      ),
                    ],
                  ),
                //
                TableRow(
                  children: [
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await onRedirect();
                            if (result != null) {
                              _addScore(title, result["player"], result["score"]);
                            }
                          },
                          child: const Text("Play Now"),
                        ),
                      ),
                    ),
                    const SizedBox(),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      //button balik sa game
      appBar: AppBar(
        title: const Text('Leaderboards'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(
              'images/b2g.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),


      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
            ),
          ),
          ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildLeaderboardPanel("Sudoku", sudokuScores, () async {
                return await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(builder: (context) => const SudokuScreen()),
                );
              }),
              _buildLeaderboardPanel("Word Search", wordSearchScores, () async {
                return await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(builder: (context) => const WordSearchScreen()),
                );
              }),
              _buildLeaderboardPanel("Rock Paper Scissors", rpsScores, () async {
                return await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(builder: (context) => const RPSGameScreen()),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
