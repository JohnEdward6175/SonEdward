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
    'INPUT', 'NAVIGATION', 'WEATHER', 'LIST', 'MENU', 'USERS', 'GUEST', 'DIALOG',
  ];

  late List<String> words;
  late List<List<String>> grid;
  List<List<bool>> found = [];
  List<Offset> selectedCells = [];
  Set<String> foundWords = {};
  Offset? startCell;

  int wordCount = 5; // default number of words

  @override
  void initState() {
    super.initState();
    _generateGridAsync();

    // ✅ Show wordsearch image popup when the game opens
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
              'images/wordsearch.png', // ✅ Intro image
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    });
  }

  void _generateRandomWordList(int count) {
    final random = Random();
    words = List<String>.from(wordPool)..shuffle(random);
    words = words.take(count).toList();
  }

  Future<void> _generateGridAsync() async {
    _generateRandomWordList(wordCount);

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

        // ✅ Check if all words are found
        if (foundWords.length == words.length) {
          Future.delayed(const Duration(milliseconds: 300), () {
            _showCongratsDialog();
          });
        }
      });
    }

    selectedCells.clear();
    startCell = null;
  }

  void _showCongratsDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) {
        return Center(
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Future.delayed(const Duration(milliseconds: 300), () {
                _generateGridAsync();
              });
            },
            child: Image.asset(
              'images/cons.png',
              width: 250,
              height: 250,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
        _generateGridAsync();
      }
    });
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

  Widget _buildWordCountButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [5, 7, 9].map((count) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              setState(() {
                wordCount = count;
              });
              _generateGridAsync();
            },
            child: Text(
              "$count Words",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        );
      }).toList(),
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
          SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Image.asset(
                          'images/b2g.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Image.asset(
                        'images/wordsearch.png',
                        height: 80,
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),
                        _buildGrid(),
                        const SizedBox(height: 8),
                        _buildWordList(),
                        const SizedBox(height: 8),
                        _buildWordCountButtons(),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () async {
                            await _generateGridAsync();
                          },
                          child: const Text('New Puzzle'),
                        ),
                      ],
                    ),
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
