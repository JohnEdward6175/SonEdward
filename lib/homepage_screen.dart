import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:audioplayers/audioplayers.dart';

import 'taskpage.dart';
import 'diary_screen.dart';
import 'game_screen.dart';
import 'sudoku_screen.dart';
import 'rps_game_screen.dart';
import '4pics.dart';

class HomepageScreen extends StatefulWidget {
  static const String id = 'homepage_screen';
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  int selectedIndex = 0;
  DateTime now = DateTime.now();
  late Timer _timer;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() {
        now = DateTime.now();
      });
    });

    _playBackgroundAudio();
  }

  void _playBackgroundAudio() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('audio/elevator.mp3'));
    } catch (e) {
      debugPrint('Audio failed to play: $e');
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _audioPlayer.stop();
    super.dispose();
  }

  final List<String> pageTitles = ['Task', 'Weather', 'Games', 'Diary'];

  void _logout() {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Center(
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('images/do_out.png', fit: BoxFit.contain),
              const SizedBox(height: 0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          backgroundColor: Colors.black),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _audioPlayer.stop();
                      Navigator.of(context).pop();
                      Navigator.pushNamedAndRemoveUntil(
                          context, 'login_screen', (route) => false);
                    },
                    child: const Text(
                      "Continue",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          backgroundColor: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  final List<Widget> pages = [
    const TaskPage(),
    const WeatherPage(),
    const GameScreen(),
    const DiaryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('images/paper.png', fit: BoxFit.cover),
          ),
          pages[selectedIndex],
          // Logout "x" button top-right
          Positioned(
            top: 16,
            right: 16,
            child: TextButton(
              onPressed: _logout,
              child: const Text(
                "x",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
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

// ----------------------------------------------
// WeatherPage (unchanged layout, paper background)
class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String weatherCondition = "RAIN";
  int temperature = 28;
  DateTime now = DateTime.now();
  late Timer _timer;

  bool showPlaceholder = false;
  Timer? _placeholderTimer;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() {
        now = DateTime.now();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchWeatherByLocation();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _placeholderTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchWeatherByLocation() async {
    if (showPlaceholder) return;

    const apiKey = "YOUR_API_KEY"; // Replace with your API key
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showErrorDialog("Location services are disabled. Please enable GPS.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showErrorDialog("Location permission denied. Please allow access in settings.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showErrorDialog("Location permission permanently denied. Please enable it in settings.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final url = Uri.parse(
          "https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric");

      final response = await http.get(url);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          temperature = data["main"]["temp"].round();
          weatherCondition = data["weather"][0]["main"];
          isLoading = false;
          showPlaceholder = false;
        });
      } else {
        _showErrorDialog("Failed to fetch weather data.");
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog("Error: $e");
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          titlePadding: const EdgeInsets.only(top: 8, right: 8, left: 16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  _startPlaceholder();
                },
                child: const Text(
                  "x",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              child: const Text("Retry"),
              onPressed: () {
                Navigator.of(context).pop();
                fetchWeatherByLocation();
              },
            ),
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
                _startPlaceholder();
              },
            ),
          ],
        ));
  }

  void _startPlaceholder() {
    if (!mounted) return;
    setState(() {
      showPlaceholder = true;
      isLoading = false;
    });

    _placeholderTimer?.cancel();
    _placeholderTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted) return;
      setState(() {
        final conditions = ["RAIN", "SUNNY", "CLOUDY"];
        weatherCondition = conditions[timer.tick % conditions.length];
        temperature = 25 + (timer.tick % 10);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    double widthScale(double val) => val * screenWidth / 500;
    double heightScale(double val) => val * screenHeight / 900;
    double fontScale(double val) => val * ((screenWidth + screenHeight) / 2) / 700;

    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(strokeWidth: widthScale(4)),
      );
    }

    return SafeArea(
      child: showPlaceholder
          ? buildPlaceholderWeather(widthScale, heightScale, fontScale)
          : buildLiveWeather(widthScale, heightScale, fontScale),
    );
  }

  Widget buildLiveWeather(double widthScale(double val), double heightScale(double val), double fontScale(double val)) {
    String dayName = DateFormat('EEEE').format(now);
    String formattedDate = DateFormat('MMMM d, y').format(now);
    String weatherImage = getWeatherImage();

    return Container(
      decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage("images/paper.png"), fit: BoxFit.cover)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(top: heightScale(20)),
            child: Column(
              children: [
                Image.asset("images/weather_head.png", height: heightScale(250), fit: BoxFit.contain),
                SizedBox(height: heightScale(15)),
                Image.asset(weatherImage, height: heightScale(250), fit: BoxFit.contain),
                SizedBox(height: heightScale(20)),
                Text(dayName.toUpperCase(),
                    style: TextStyle(fontSize: fontScale(40), fontWeight: FontWeight.bold)),
                Text(formattedDate, style: TextStyle(fontSize: fontScale(20))),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: heightScale(60)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text("TEMPERATURE   |",
                        style: TextStyle(fontSize: fontScale(23), fontWeight: FontWeight.bold)),
                    Text("$temperature°",
                        style: TextStyle(fontSize: fontScale(34), fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  children: [
                    Text("WEATHER",
                        style: TextStyle(fontSize: fontScale(32), fontWeight: FontWeight.bold)),
                    Text(weatherCondition,
                        style: TextStyle(fontSize: fontScale(34), fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPlaceholderWeather(double widthScale(double val), double heightScale(double val), double fontScale(double val)) {
    String dayName = DateFormat('EEEE').format(now);
    String formattedDate = DateFormat('MMMM d, y').format(now);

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
        image: DecorationImage(image: AssetImage("images/paper.png"), fit: BoxFit.cover),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(top: heightScale(20)),
            child: Column(
              children: [
                Image.asset("images/weather_head.png", height: heightScale(120), fit: BoxFit.contain),
                SizedBox(height: heightScale(15)),
                Image.asset(weatherImage, height: heightScale(200), fit: BoxFit.contain),
                SizedBox(height: heightScale(20)),
                Text(dayName.toUpperCase(),
                    style: TextStyle(fontSize: fontScale(40), fontWeight: FontWeight.bold)),
                Text(formattedDate, style: TextStyle(fontSize: fontScale(20))),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: heightScale(30)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text("TEMPERATURE   |",
                            style: TextStyle(fontSize: fontScale(23), fontWeight: FontWeight.bold)),
                        Text("$temperature°",
                            style: TextStyle(fontSize: fontScale(34), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        Text("WEATHER",
                            style: TextStyle(fontSize: fontScale(32), fontWeight: FontWeight.bold)),
                        Text(weatherCondition,
                            style: TextStyle(fontSize: fontScale(34), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: heightScale(20)),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      showPlaceholder = false;
                      isLoading = true;
                    });
                    fetchWeatherByLocation();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: widthScale(40), vertical: heightScale(15)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widthScale(12))),
                  ),
                  child: Text("Retry",
                      style: TextStyle(fontSize: fontScale(20), color: Colors.black)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getWeatherImage() {
    final condition = weatherCondition.toLowerCase();
    if (condition.contains("cloud")) return "images/cloudy.png";
    if (condition.contains("rain")) return "images/rain.png";
    return "images/sunny.png";
  }
}
