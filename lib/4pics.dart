import 'dart:math';
import 'package:flutter/material.dart';

class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({super.key});

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  final int gridSize = 9;

  final List<String> wordPool = [
    'FLUTTER', 'DART', 'WIDGET', 'STATE', 'GRID', 'BUTTON', 'STACK',
    'COLUMN', 'ROW', 'TEXT', 'IMAGE', 'CONTAINER', 'SCAFFOLD', 'LIST',
    'INPUT', 'NAVIGATION'
  ];

  late List<String> words;
  late List<List<String>> grid;
  List<List<bool>> found = [];
  List<Offset> selectedCells = [];
  Set<String> foundWords = {};
  Offset? startCell;

  int winStreak = 0; // win streak counter

  @override
  void initState() {
    super.initState();
    _generateGridAsync();
  }

  void _generateRandomWordList(int count) {
    final random = Random();
    words = List<String>.from(wordPool)..shuffle(random);
    words = words.take(count).toList();
  }

  Future<void> _generateGridAsync() async {
    _generateRandomWordList(5);

    grid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => ''));
    found = List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
    foundWords.clear();

    final random = Random();

    for (String word in words) {
      bool placed = false;
      int attempts = 0;

      while (!placed && attempts < 100) {
        int row = random.nextInt(gridSize);
        int col = random.nextInt(gridSize);
        int direction = random.nextInt(3);

        if (_canPlaceWord(word, row, col, direction)) {
          _placeWord(word, row, col, direction);
          placed = true;
        }

        attempts++;
        if (attempts % 10 == 0) await Future.delayed(Duration.zero);
      }
    }

    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (grid[r][c] == '') grid[r][c] = letters[random.nextInt(letters.length)];
      }
    }

    setState(() {});
  }

  bool _canPlaceWord(String word, int row, int col, int direction) {
    for (int i = 0; i < word.length; i++) {
      int r = row + (direction == 1 || direction == 2 ? i : 0);
      int c = col + (direction == 0 || direction == 2 ? i : 0);

      if (r >= gridSize || c >= gridSize) return false;
      if (grid[r][c] != '' && grid[r][c] != word[i]) return false;
    }
    return true;
  }

  void _placeWord(String word, int row, int col, int direction) {
    for (int i = 0; i < word.length; i++) {
      int r = row + (direction == 1 || direction == 2 ? i : 0);
      int c = col + (direction == 0 || direction == 2 ? i : 0);
      grid[r][c] = word[i];
    }
  }

  void _checkSelectedWord() {
    if (selectedCells.isEmpty) return;

    String selectedWord = '';
    for (var cell in selectedCells) {
      selectedWord += grid[cell.dy.toInt()][cell.dx.toInt()];
    }

    String reversedWord = selectedWord.split('').reversed.join();

    if (words.contains(selectedWord) || words.contains(reversedWord)) {
      setState(() {
        for (var cell in selectedCells) {
          found[cell.dy.toInt()][cell.dx.toInt()] = true;
        }
        foundWords.add(words.contains(selectedWord) ? selectedWord : reversedWord);

        // ✅ check if all words found = increase win streak
        if (foundWords.length == words.length) {
          winStreak++;
        }
      });
    }

    selectedCells.clear();
    startCell = null;
  }

  void _updateSelectedCells(Offset currentCell) {
    if (startCell == null) return;

    int r1 = startCell!.dy.toInt();
    int c1 = startCell!.dx.toInt();
    int r2 = currentCell.dy.toInt();
    int c2 = currentCell.dx.toInt();

    List<Offset> newSelection = [];
    int dr = r2 - r1;
    int dc = c2 - c1;

    if (dr == 0) {
      int step = dc.isNegative ? -1 : 1;
      for (int i = 0; i != dc + step; i += step) {
        newSelection.add(Offset((c1 + i).toDouble(), r1.toDouble()));
      }
    } else if (dc == 0) {
      int step = dr.isNegative ? -1 : 1;
      for (int i = 0; i != dr + step; i += step) {
        newSelection.add(Offset(c1.toDouble(), (r1 + i).toDouble()));
      }
    } else if (dr.abs() == dc.abs()) {
      int stepR = dr.isNegative ? -1 : 1;
      int stepC = dc.isNegative ? -1 : 1;
      for (int i = 0; i <= dr.abs(); i++) {
        newSelection.add(Offset((c1 + stepC * i).toDouble(), (r1 + stepR * i).toDouble()));
      }
    } else {
      return;
    }

    setState(() {
      selectedCells = newSelection;
    });
  }

  Widget _buildCell(int r, int c) {
    bool isSelected = selectedCells.any((cell) => cell.dx.toInt() == c && cell.dy.toInt() == r);
    bool isFound = found[r][c];

    Color bg;
    if (isSelected) {
      bg = Colors.yellow.withOpacity(0.35);
    } else if (isFound) {
      bg = Colors.green.withOpacity(0.5);
    } else {
      bg = Colors.white;
    }

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: Colors.black54, width: 0.5),
      ),
      child: Text(
        grid[r][c],
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(4),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            double cellSize = constraints.maxWidth / gridSize;

            return GestureDetector(
              onPanStart: (details) {
                RenderBox box = context.findRenderObject() as RenderBox;
                Offset local = box.globalToLocal(details.globalPosition);
                int startCol = (local.dx / cellSize).clamp(0, gridSize - 1).toInt();
                int startRow = (local.dy / cellSize).clamp(0, gridSize - 1).toInt();
                startCell = Offset(startCol.toDouble(), startRow.toDouble());
                _updateSelectedCells(startCell!);
              },
              onPanUpdate: (details) {
                RenderBox box = context.findRenderObject() as RenderBox;
                Offset local = box.globalToLocal(details.globalPosition);
                int newCol = (local.dx / cellSize).clamp(0, gridSize - 1).toInt();
                int newRow = (local.dy / cellSize).clamp(0, gridSize - 1).toInt();
                _updateSelectedCells(Offset(newCol.toDouble(), newRow.toDouble()));
              },
              onPanEnd: (_) => _checkSelectedWord(),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridSize,
                ),
                itemCount: gridSize * gridSize,
                itemBuilder: (context, index) {
                  int r = index ~/ gridSize;
                  int c = index % gridSize;
                  return _buildCell(r, c);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWordList() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: words.map((word) {
        bool foundWord = foundWords.contains(word);
        return Text(
          word,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            decoration: foundWord ? TextDecoration.lineThrough : TextDecoration.none,
            color: foundWord ? Colors.green.shade800 : Colors.black,
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: true, // ✅ adds back button style (upper left)
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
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
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'WORDSEARCH',
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildGrid(),
                    const SizedBox(height: 8),
                    _buildWordList(),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () async {
                        await _generateGridAsync();
                      },
                      child: const Text('New Puzzle'),
                    ),
                    const SizedBox(height: 8),
                    // ✅ Win streak counter
                    Text(
                      'Win Streak: $winStreak',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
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
