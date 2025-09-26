import 'dart:math';
import 'package:flutter/material.dart';

/// SudokuScreen
/// Randomized Sudoku generator + puzzle player
class SudokuScreen extends StatefulWidget {
  static const String id = 'sudoku_screen';

  const SudokuScreen({super.key});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

enum Difficulty { easy, medium, hard }

class _SudokuScreenState extends State<SudokuScreen> {
  static const int size = 9;
  late List<List<int>> solution;
  late List<List<int?>> puzzle;
  late List<List<bool>> given;
  Difficulty difficulty = Difficulty.medium;
  int? selectedRow;
  int? selectedCol;

  @override
  void initState() {
    super.initState();
    _newPuzzle();
  }

  void _newPuzzle() {
    solution = List.generate(size, (_) => List.filled(size, 0));
    _generateSolution(solution);
    puzzle = solution.map((r) => r.map<int?>((v) => v).toList()).toList();
    int removals;
    switch (difficulty) {
      case Difficulty.easy:
        removals = 35;
        break;
      case Difficulty.medium:
        removals = 45;
        break;
      case Difficulty.hard:
        removals = 55;
        break;
    }
    _removeNumbers(puzzle, removals);
    given = List.generate(
        size, (r) => List.generate(size, (c) => puzzle[r][c] != null));
    selectedRow = null;
    selectedCol = null;
    setState(() {});
  }

  bool _generateSolution(List<List<int>> board) {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] == 0) {
          List<int> nums = List.generate(9, (i) => i + 1)..shuffle(Random());
          for (int val in nums) {
            if (_isSafe(board, r, c, val)) {
              board[r][c] = val;
              if (_generateSolution(board)) return true;
              board[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  bool _isSafe(List<List<int>> board, int row, int col, int val) {
    for (int i = 0; i < size; i++) {
      if (board[row][i] == val) return false;
      if (board[i][col] == val) return false;
    }
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (board[r][c] == val) return false;
      }
    }
    return true;
  }

  void _removeNumbers(List<List<int?>> board, int count) {
    final rand = Random();
    int removed = 0;
    List<int> all = List.generate(size * size, (i) => i)..shuffle(rand);
    for (int idx in all) {
      if (removed >= count) break;
      int r = idx ~/ size;
      int c = idx % size;
      if (board[r][c] != null) {
        board[r][c] = null;
        removed++;
      }
    }
  }

  void _enterNumber(int n) {
    if (selectedRow == null || selectedCol == null) return;
    if (given[selectedRow!][selectedCol!]) return;
    setState(() {
      puzzle[selectedRow!][selectedCol!] = n;
    });
  }

  void _eraseNumber() {
    if (selectedRow == null || selectedCol == null) return;
    if (given[selectedRow!][selectedCol!]) return;
    setState(() {
      puzzle[selectedRow!][selectedCol!] = null;
    });
  }

  bool _isSolved() {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (puzzle[r][c] != solution[r][c]) return false;
      }
    }
    return true;
  }

  bool _isCellValid(int r, int c) {
    int? val = puzzle[r][c];
    if (val == null) return true;
    for (int i = 0; i < size; i++) {
      if (i != c && puzzle[r][i] == val) return false;
    }
    for (int i = 0; i < size; i++) {
      if (i != r && puzzle[i][c] == val) return false;
    }
    int boxRow = (r ~/ 3) * 3;
    int boxCol = (c ~/ 3) * 3;
    for (int rr = boxRow; rr < boxRow + 3; rr++) {
      for (int cc = boxCol; cc < boxCol + 3; cc++) {
        if ((rr != r || cc != c) && puzzle[rr][cc] == val) return false;
      }
    }
    return true;
  }

  Widget _buildCell(int r, int c) {
    final bool isGiven = given[r][c];
    final int? val = puzzle[r][c];
    final bool selected = (selectedRow == r && selectedCol == c);
    final bool valid = _isCellValid(r, c);

    Color bg;
    if (selected) {
      bg = Colors.yellow.withOpacity(0.35);
    } else if (!valid) {
      bg = Colors.red.withOpacity(0.35);
    } else {
      bg = Colors.transparent;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRow = r;
          selectedCol = c;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            top: BorderSide(width: r % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            left: BorderSide(width: c % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            right: BorderSide(width: (c + 1) % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            bottom: BorderSide(width: (r + 1) % 3 == 0 ? 2 : 0.5, color: Colors.black54),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          val == null ? '' : val.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: isGiven ? FontWeight.bold : FontWeight.normal,
            color: isGiven ? Colors.black : Colors.blue.shade900,
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(2),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: size,
          ),
          itemCount: size * size,
          itemBuilder: (context, index) {
            final int r = index ~/ size;
            final int c = index % size;
            return _buildCell(r, c);
          },
        ),
      ),
    );
  }

  Widget _numberPad() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 1; i <= 9; i++)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(46, 46),
                ),
                onPressed: () => _enterNumber(i),
                child: Text(i.toString(), style: const TextStyle(fontSize: 18)),
              ),
            ElevatedButton(
              onPressed: _eraseNumber,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade300,
                foregroundColor: Colors.white,
                minimumSize: const Size(46, 46),
              ),
              child: const Icon(Icons.backspace),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            DropdownButton<Difficulty>(
              value: difficulty,
              items: const [
                DropdownMenuItem(value: Difficulty.easy, child: Text('Easy')),
                DropdownMenuItem(value: Difficulty.medium, child: Text('Medium')),
                DropdownMenuItem(value: Difficulty.hard, child: Text('Hard')),
              ],
              onChanged: (d) {
                if (d == null) return;
                setState(() {
                  difficulty = d;
                });
              },
            ),
            ElevatedButton(
              onPressed: _newPuzzle,
              child: const Text('New Puzzle'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_isSolved()) {
                  showDialog(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: Text('Solved!'),
                      content: Text('Congratulations, the puzzle is correct.'),
                    ),
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: Text('Not solved'),
                      content: Text('The puzzle is not solved or contains errors.'),
                    ),
                  );
                }
              },
              child: const Text('Check'),
            ),
          ],
        ),
      ],
    );
  }

  /// Picks the right image for the selected difficulty
  String _getDifficultyImage() {
    switch (difficulty) {
      case Difficulty.easy:
        return 'images/easy.png';
      case Difficulty.medium:
        return 'images/medium.png';
      case Difficulty.hard:
        return 'images/hard.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Sudoku'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- Top Title Image (instead of "SUDOKU" text) ---
                    Image.asset(
                      _getDifficultyImage(),
                      height: 200,
                      width: 300,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),

                    // --- Sudoku Grid ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: _buildGrid(),
                    ),

                    // --- Number Pad ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: _numberPad(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
