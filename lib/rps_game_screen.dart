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
  int winStreak = 0; // <-- Win streak counter

  void _play(String choice) {
    final rand = Random();
    final compChoice = choices[rand.nextInt(choices.length)];

    String outcome;
    if (choice == compChoice) {
      outcome = 'Draw!';
      winStreak = 0; // reset streak on draw
    } else if ((choice == 'Rock' && compChoice == 'Scissors') ||
        (choice == 'Paper' && compChoice == 'Rock') ||
        (choice == 'Scissors' && compChoice == 'Paper')) {
      outcome = 'You Win!';
      winStreak += 1; // increase streak on win
    } else {
      outcome = 'You Lose!';
      winStreak = 0; // reset streak on loss
    }

    setState(() {
      playerChoice = choice;
      computerChoice = compChoice;
      result = outcome;
    });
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

  // Player/Computer boxes without borders or background
  Widget _buildChoiceBox(String? choice, String placeholder) {
    return Container(
      height: 220,
      width: 280,
      alignment: Alignment.center,
      child: choice == null
          ? Text(
        placeholder,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      )
          : Image.asset(
        _getImageForChoice(choice),
        fit: BoxFit.contain,
      ),
    );
  }

  // Buttons without border or background
  Widget _buildChoiceButton(String choice) {
    return GestureDetector(
      onTap: () => _play(choice),
      child: Image.asset(
        _getImageForChoice(choice),
        width: 120,
        height: 120,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rock Paper Scissors"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SizedBox.expand(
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
                _buildChoiceBox(computerChoice, "COMPUTER"),
                const SizedBox(height: 5),
                _buildChoiceBox(playerChoice, "USER"),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: choices.map((c) => _buildChoiceButton(c)).toList(),
                ),
                const SizedBox(height: 10),
                if (result.isNotEmpty)
                  Column(
                    children: [
                      Text(
                        result,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Win Streak: $winStreak', // display win streak
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
