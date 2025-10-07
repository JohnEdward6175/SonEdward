import 'dart:math';
import 'package:flutter/material.dart';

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
  int hp = 3; // Health points

  @override
  void initState() {
    super.initState();
    _newPuzzle();

    // Show image popup when the game opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: true, // Tap anywhere to close
        barrierColor: Colors.white, // Solid white background
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(80), // Reduce image size
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(), // Close on tap
            child: Image.asset(
              'images/dialog_sudoku.png', // ✅ changed from paper.png
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    });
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
    hp = 3;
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

      if (solution[selectedRow!][selectedCol!] != n) {
        hp--;
        if (hp <= 0) {
          Future.delayed(const Duration(milliseconds: 300), () {
            showDialog(
              context: context,
              barrierColor: Colors.black54,
              builder: (_) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(20),
                child: Image.asset(
                  'images/failed.png',
                  fit: BoxFit.contain,
                ),
              ),
            );

            Future.delayed(const Duration(seconds: 2), () {
              Navigator.of(context).pop();
              setState(() {
                _newPuzzle();
              });
            });
          });
        }
      } else if (_isSolved()) {
        _showCongratsDialog();
      }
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
    return val == solution[r][c];
  }

  int _countOccurrences(int n) {
    int count = 0;
    for (var row in puzzle) {
      for (var val in row) {
        if (val == n) count++;
      }
    }
    return count;
  }

  String _getHpImage() {
    switch (hp) {
      case 3:
        return 'images/3hp.png';
      case 2:
        return 'images/2hp.png';
      case 1:
        return 'images/1hp.png';
      default:
        return 'images/1hp.png';
    }
  }

  String _getBackgroundImage() {
    switch (difficulty) {
      case Difficulty.easy:
        return 'images/basic.jpg';
      case Difficulty.medium:
        return 'images/average .jpeg';
      case Difficulty.hard:
        return 'images/expert.jpg';
    }
  }

  Widget _buildCell(int r, int c, double cellSize, double fontSize) {
    final bool isGiven = given[r][c];
    final int? val = puzzle[r][c];
    final bool selected = (selectedRow == r && selectedCol == c);
    final bool valid = _isCellValid(r, c);

    bool highlightRow = selectedRow == r;
    bool highlightCol = selectedCol == c;

    Color bg = Colors.transparent;

    if (highlightRow || highlightCol) {
      bg = Colors.yellow.withOpacity(0.15);
    }
    if (selected) {
      bg = Colors.yellow.withOpacity(0.35);
    }
    if (!valid) {
      bg = Colors.red.withOpacity(0.35);
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRow = r;
          selectedCol = c;
        });
      },
      child: Container(
        width: cellSize,
        height: cellSize,
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            top: BorderSide(width: r % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            left: BorderSide(width: c % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            right:
            BorderSide(width: (c + 1) % 3 == 0 ? 2 : 0.5, color: Colors.black54),
            bottom:
            BorderSide(width: (r + 1) % 3 == 0 ? 2 : 0.5, color: Colors.black54),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          val == null ? '' : val.toString(),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isGiven ? FontWeight.bold : FontWeight.normal,
            color: isGiven ? Colors.black : Colors.blue.shade900,
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(double gridSize) {
    final cellSize = gridSize / size;
    final fontSize = cellSize * 0.6;

    return Container(
      width: gridSize,
      height: gridSize,
      padding: const EdgeInsets.all(2),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
        itemCount: size * size,
        itemBuilder: (context, index) {
          final int r = index ~/ size;
          final int c = index % size;
          return _buildCell(r, c, cellSize, fontSize);
        },
      ),
    );
  }

  Widget _numberPad(double buttonSize, double fontSize) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (int i = 1; i <= 9; i++)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  _countOccurrences(i) >= 9 ? Colors.grey.shade400 : Colors.grey.shade300,
                  foregroundColor: Colors.black,
                  minimumSize: Size(buttonSize, buttonSize),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                _countOccurrences(i) >= 9 ? null : () => _enterNumber(i),
                child: Text(i.toString(), style: TextStyle(fontSize: fontSize)),
              ),
            ElevatedButton(
              onPressed: _eraseNumber,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: Size(buttonSize, buttonSize),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('DEL',
                  style:
                  TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionButtons(double fontSize) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton(
          onPressed: () async {
            final selected = await showDialog<Difficulty>(
              context: context,
              builder: (context) => SimpleDialog(
                title: const Text('Select Difficulty'),
                children: [
                  SimpleDialogOption(
                    child: const Text('Easy'),
                    onPressed: () => Navigator.pop(context, Difficulty.easy),
                  ),
                  SimpleDialogOption(
                    child: const Text('Medium'),
                    onPressed: () => Navigator.pop(context, Difficulty.medium),
                  ),
                  SimpleDialogOption(
                    child: const Text('Hard'),
                    onPressed: () => Navigator.pop(context, Difficulty.hard),
                  ),
                ],
              ),
            );
            if (selected != null) {
              setState(() {
                difficulty = selected;
                _newPuzzle();
              });
            }
          },
          child: Text(
            difficulty.name[0].toUpperCase() + difficulty.name.substring(1),
            style: TextStyle(fontSize: fontSize),
          ),
        ),
        const SizedBox(width: 6),
        ElevatedButton(
          onPressed: _newPuzzle,
          child: Text('New Puzzle', style: TextStyle(fontSize: fontSize)),
        ),
      ],
    );
  }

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

  void _showCongratsDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Image.asset(
          'images/congrats.png',
          fit: BoxFit.contain,
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop();
      _newPuzzle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    double gridSize = min(screenWidth * 1.2, screenHeight * 0.38);
    double buttonSize = gridSize / 8;
    double fontSize = buttonSize * 0.4;
    double difficultyImageHeight = gridSize * 0.4;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              _getBackgroundImage(),
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  left: 8,
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(35),
                        onTap: () => Navigator.of(context).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Image.asset('images/b2g.png', fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        _getDifficultyImage(),
                        height: difficultyImageHeight,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      Image.asset(
                        _getHpImage(),
                        height: 50,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      _buildGrid(gridSize),
                      const SizedBox(height: 6),
                      _numberPad(buttonSize, fontSize),
                      const SizedBox(height: 6),
                      _actionButtons(fontSize),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
