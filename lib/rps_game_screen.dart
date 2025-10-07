import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class RPSGameScreen extends StatefulWidget {
  const RPSGameScreen({super.key});

  @override
  State<RPSGameScreen> createState() => _RPSGameScreenState();
}

class _RPSGameScreenState extends State<RPSGameScreen> {
  final List<String> choices = ['Rock', 'Paper', 'Scissors'];
  String? playerChoice;
  String? computerChoice;
  String result = '';
  int winStreak = 0;
  String difficulty = 'Normal';

  int hp = 3;
  bool isCountingDown = false;
  int countdown = 3;
  bool hasAttemptedTugOfWar = false;

  final Random _random = Random();

  // ✅ Track current level image to match lose images
  String currentLevelImage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showIntroDialog();
    });
  }

  void _showIntroDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.white,
      transitionDuration: Duration.zero,
      pageBuilder: (context, anim1, anim2) {
        return GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
            _showLevelDialog(difficulty);
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Image.asset(
                'images/dialog_rps.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }

  Map<String, String> _getThemeImagesForDifficulty() {
    switch (difficulty) {
      case 'Easy':
        return {
          'level': _random.nextBool()
              ? 'images/level_easy.png'
              : 'images/level1.png',
          'lose': '', // will be set using currentLevelImage
        };
      case 'Normal':
        return {
          'level': _random.nextBool()
              ? 'images/level_medium.png'
              : 'images/level2.png',
          'lose': '',
        };
      case 'Hard':
        return {
          'level': _random.nextBool()
              ? 'images/level_hard.png'
              : 'images/level3.png',
          'lose': '',
        };
      default:
        return {
          'level': 'images/level_easy.png',
          'lose': '',
        };
    }
  }

  // ✅ Map current level image to corresponding lose image
  String _getLoseImageForLevel(String levelImage) {
    switch (levelImage) {
      case 'images/level1.png':
        return 'images/lose1.png';
      case 'images/level_easy.png':
        return 'images/lose_easy.png';
      case 'images/level2.png':
        return 'images/lose2.png';
      case 'images/level_medium.png':
        return 'images/lose_medium.png';
      case 'images/level3.png':
        return 'images/lose3.png';
      case 'images/level_hard.png':
        return 'images/lose_hard.png';
      default:
        return 'images/lose.png';
    }
  }

  void _play(String choice) {
    if (hp <= 0 || isCountingDown) return;

    final rand = Random();
    final compChoice = choices[rand.nextInt(choices.length)];
    String outcome;

    if (choice == compChoice) {
      outcome = 'Draw';
      _showResultDialog(outcome, showWinStreak: false);
    } else if ((choice == 'Rock' && compChoice == 'Scissors') ||
        (choice == 'Paper' && compChoice == 'Rock') ||
        (choice == 'Scissors' && compChoice == 'Paper')) {
      outcome = 'Win';
      winStreak += 1;
      _showResultDialog(outcome, showWinStreak: true);
    } else {
      outcome = 'Lose';
      _loseHp();
      if (hp > 0) {
        _showResultDialog(outcome, showWinStreak: true);
      }
    }

    setState(() {
      playerChoice = choice;
      computerChoice = compChoice;
      result = outcome;
    });
  }

  void _loseHp() {
    setState(() {
      hp--;
    });

    if (hp <= 0) {
      if (!hasAttemptedTugOfWar) {
        hasAttemptedTugOfWar = true;
        _showTugOfWarLoseDialog();
      } else {
        _showLoseFullscreenDialog();
      }
    }
  }

  void _showTugOfWarLoseDialog() {
    isCountingDown = true;
    int counter = 0;
    int timeLeft = 3;
    countdown = timeLeft;

    final loseImage = _getLoseImageForLevel(currentLevelImage);

    Timer? gameTimer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            counter -= 2;
            timeLeft--;
          });
          if (timeLeft <= 0) {
            timer.cancel();
            Navigator.of(context).pop();
            if (counter > 5) {
              setState(() {
                hp = 1;
                isCountingDown = false;
              });
            } else {
              _showLoseFullscreenDialog();
            }
          }
        });

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return GestureDetector(
              onTap: () {
                setDialogState(() {
                  if (counter < 10) counter++;
                });
              },
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.zero,
                child: SizedBox.expand(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          loseImage,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: kToolbarHeight + 20,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Column(
                            children: [
                              const Text(
                                'Tug of War!',
                                style: TextStyle(
                                  fontSize: 32,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Counter: $counter',
                                style: const TextStyle(
                                  fontSize: 26,
                                  color: Colors.yellow,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Time Left: $timeLeft',
                                style: const TextStyle(
                                  fontSize: 22,
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tap fast to survive!',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      gameTimer?.cancel();
    });
  }

  void _showLoseFullscreenDialog() {
    isCountingDown = true;
    countdown = 3;

    final loseImage = _getLoseImageForLevel(currentLevelImage);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            countdown--;
          });
          if (countdown <= 0) {
            timer.cancel();
            Navigator.of(context).pop();
            _resetGame(difficulty);
            isCountingDown = false;
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: SizedBox.expand(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    loseImage,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: kToolbarHeight + 20,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Restarting in $countdown...',
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showResultDialog(String outcome, {bool showWinStreak = true}) {
    if (outcome == 'Lose' && hp <= 0) return;

    String imagePath;
    switch (outcome) {
      case 'Win':
        imagePath = 'images/win.png';
        break;
      case 'Draw':
        imagePath = 'images/draw.png';
        break;
      case 'Lose':
        imagePath = 'images/lose.png';
        break;
      default:
        imagePath = 'images/draw.png';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(imagePath, fit: BoxFit.contain, height: 200, width: 200),
            if (showWinStreak) ...[
              const SizedBox(height: 10),
              Text(
                'Win Streak: $winStreak',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                  fontSize: 18,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _resetGame(String newDifficulty) {
    setState(() {
      difficulty = newDifficulty;
      hp = 3;
      winStreak = 0;
      hasAttemptedTugOfWar = false;
      playerChoice = null;
      computerChoice = null;
      result = '';
    });
    _showLevelDialog(newDifficulty);
  }

  void _showLevelDialog(String diff) {
    final theme = _getThemeImagesForDifficulty();
    currentLevelImage = theme['level']!; // ✅ store current level image
    final img = currentLevelImage;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: Duration.zero,
      pageBuilder: (context, anim1, anim2) {
        return GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Scaffold(
            backgroundColor: Colors.black.withOpacity(0.5),
            body: Center(
              child: Image.asset(img, fit: BoxFit.contain),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final offsetAnim = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(1.5, 0),
        ).animate(anim2);
        return SlideTransition(position: offsetAnim, child: child);
      },
    );
  }

  String _getImageForChoice(String choice) {
    switch (choice) {
      case 'Rock':
        return 'images/rock.png';
      case 'Paper':
        return 'images/papers.png';
      case 'Scissors':
        return 'images/scissors .png';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('images/ring.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildChoiceBox(computerChoice, _getComputerImageForDifficulty()),
                    const SizedBox(height: 1),
                    _buildChoiceBox(playerChoice, _getUserImageForDifficulty()),
                    const SizedBox(height: 1),
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: Image.asset(
                        _getHpImage(),
                        fit: BoxFit.contain,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children:
                      choices.map((c) => _buildChoiceButton(c)).toList(),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 48,
                      width: 200,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: Center(
                          child: DropdownButton<String>(
                            value: difficulty,
                            dropdownColor: Colors.white,
                            icon: const SizedBox.shrink(),
                            isExpanded: true,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            items: ['Easy', 'Normal', 'Hard']
                                .map((diff) => DropdownMenuItem<String>(
                              value: diff,
                              child: Center(
                                child: Text(
                                  diff,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                            ))
                                .toList(),
                            onChanged: (newDiff) {
                              if (newDiff != null) {
                                _resetGame(newDiff);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: SizedBox(
              width: 70,
              height: 70,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  borderRadius: BorderRadius.circular(35),
                  onTap: () {
                    Navigator.of(context).pop(winStreak);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.asset(
                      'images/b2g.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
        return 'images/3hp.png';
    }
  }

  Widget _buildChoiceBox(String? choice, String placeholder) {
    return Container(
      height: 200,
      width: 260,
      alignment: Alignment.center,
      child: choice == null
          ? Image.asset(
        placeholder,
        fit: BoxFit.contain,
      )
          : Image.asset(
        _getImageForChoice(choice),
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildChoiceButton(String choice) {
    return GestureDetector(
      onTap: () => _play(choice),
      child: Image.asset(
        _getImageForChoice(choice),
        width: 100,
        height: 100,
        fit: BoxFit.contain,
      ),
    );
  }

  // ✅ get user image based on difficulty
  String _getUserImageForDifficulty() {
    switch (difficulty) {
      case 'Easy':
        return 'images/user.png';
      case 'Normal':
        return 'images/user_medium.png';
      case 'Hard':
        return 'images/user_hard.png';
      default:
        return 'images/user.png';
    }
  }

  // ✅ get computer image based on difficulty
  String _getComputerImageForDifficulty() {
    switch (difficulty) {
      case 'Easy':
        return 'images/computer_easy.png';
      case 'Normal':
        return 'images/computer.png';
      case 'Hard':
        return 'images/computer_hard.png';
      default:
        return 'images/computer.png';
    }
  }
}
