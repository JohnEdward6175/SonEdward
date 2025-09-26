import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import 'taskpage.dart';
import 'diary_screen.dart';
import 'game_screen.dart';

class HomepageScreen extends StatefulWidget {
  static const String id = 'homepage_screen';
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  int selectedIndex = 0;

  // --- Weather State ---
  String weatherCondition = "RAIN";
  int temperature = 28;
  DateTime now = DateTime.now();
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    // Update the date every minute
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() {
        now = DateTime.now();
      });
    });

    // Demo: Change weather condition every 10 seconds
    Timer.periodic(const Duration(seconds: 10), (timer) {
      setState(() {
        final conditions = ["RAIN", "SUNNY", "CLOUDY"];
        weatherCondition = conditions[timer.tick % conditions.length];
        temperature = 25 + (timer.tick % 10);
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // --- Pages list ---
  late final List<Widget> pages = [
    const TaskPage(),
    buildWeatherPage(),
    const GameScreen(), // ✅ GameScreen stays inside Scaffold
    const DiaryScreen(),
  ];

  final List<String> pageTitles = ['Task', 'Weather', 'Games', 'Diary'];

  // --- Weather page widget ---
  Widget buildWeatherPage() {
    String dayName = DateFormat('EEEE').format(now);
    String formattedDate = DateFormat('MMMM d, y').format(now);

    // Choose weather image dynamically
    String weatherImage;
    switch (weatherCondition.toUpperCase()) {
      case "SUNNY":
        weatherImage = "images/sunny.png";
        break;
      case "CLOUDY":
        weatherImage = "images/cloudy.png";
        break;
      case "RAIN":
      default:
        weatherImage = "images/rain.png";
        break;
    }

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("images/paper.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // --- Top section ---
          Padding(
            padding: const EdgeInsets.only(top: 40.0),
            child: Column(
              children: [
                Image.asset(
                  "images/weather_head.png",
                  height: 120,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 15),

                // Dynamic weather icon
                Image.asset(
                  weatherImage,
                  height: 200,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 20),

                Text(
                  dayName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formattedDate,
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
          ),

          // --- Bottom section ---
          Padding(
            padding: const EdgeInsets.only(bottom: 60.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text(
                      "TEMPERATURE   |",
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "$temperature°",
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                      "WEATHER",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      weatherCondition,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _logout() {
    Navigator.pushNamedAndRemoveUntil(context, 'login_screen', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          pageTitles[selectedIndex],
          style: const TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: _logout,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'images/paper.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(child: Text('Background not found'));
              },
            ),
          ),
          pages[selectedIndex], // ✅ Ensures navigation works across all tabs
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white.withOpacity(0.85),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        currentIndex: selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => selectedIndex = index),
        items: [
          BottomNavigationBarItem(
              icon: Image.asset('images/Task.png', width: 35, height: 35),
              label: 'Task'),
          BottomNavigationBarItem(
              icon: Image.asset('images/Weather.png', width: 35, height: 35),
              label: 'Weather'),
          BottomNavigationBarItem(
              icon: Image.asset('images/Games.png', width: 35, height: 35),
              label: 'Games'),
          BottomNavigationBarItem(
              icon: Image.asset('images/Diary.png', width: 35, height: 35),
              label: 'Diary'),
        ],
      ),
    );
  }
}
