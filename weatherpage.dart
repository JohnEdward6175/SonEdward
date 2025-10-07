import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String weatherCondition = "";
  int temperature = 0;
  bool isLoading = true;
  Timer? _timer;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchWeatherByLocation();

    _timer = Timer.periodic(const Duration(minutes: 5), (_) {
      fetchWeatherByLocation();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchWeatherByLocation() async {
    const apiKey = "YOUR_API_KEY"; // Replace with your OpenWeatherMap key

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showDialogWithImage("location.png");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showDialogWithImage("perm.png");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showDialogWithImage("perm.png");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?"
            "lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          temperature = data["main"]["temp"].round();
          weatherCondition = data["weather"][0]["main"];
          isLoading = false;
          hasError = false;
        });
      } else {
        _showDialogWithImage("location.png");
      }
    } catch (e) {
      _showDialogWithImage("location.png");
    }
  }

  void _showDialogWithImage(String imageName) {
    if (!mounted) return;

    bool dialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/images/$imageName",
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: kToolbarHeight + 20,
                left: 0,
                right: 0,
                child: Center(
                  child: TextButton(
                    onPressed: () {
                      if (dialogOpen) {
                        dialogOpen = false;
                        Navigator.of(context).pop();
                        setState(() {
                          hasError = true;
                          isLoading = false;
                        });
                      }
                    },
                    child: const Text(
                      "OK",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (dialogOpen && mounted) {
        dialogOpen = false;
        Navigator.of(context).pop();
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    });
  }

  String getWeatherImage() {
    if (hasError) return "assets/images/no-service.png";
    final condition = weatherCondition.toLowerCase();
    if (condition.contains("cloud")) return "assets/images/cloudy.png";
    if (condition.contains("rain")) return "assets/images/rain.png";
    return "assets/images/sunny.png";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    double widthScale(double value) => value * screenWidth / 500;
    double heightScale(double value) => value * screenHeight / 900;
    double fontScale(double value) =>
        value * ((screenWidth + screenHeight) / 2) / 700;

    DateTime now = DateTime.now();
    String dayName = DateFormat('EEEE').format(now);
    String formattedDate = DateFormat('MMMM d, y').format(now);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Weather",
          style: TextStyle(fontSize: fontScale(22)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/paper.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(widthScale(20)),
          child: isLoading
              ? Center(child: CircularProgressIndicator(strokeWidth: widthScale(4)))
              : Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: heightScale(20)),
              Text(
                "WEATHER",
                style: TextStyle(
                  fontSize: fontScale(32),
                  fontWeight: FontWeight.bold,
                  fontFamily: "Handwritten",
                ),
              ),
              SizedBox(height: heightScale(10)),
              Image.asset(
                getWeatherImage(),
                height: heightScale(120),
              ),
              SizedBox(height: heightScale(20)),
              Text(
                dayName.toUpperCase(),
                style: TextStyle(
                  fontSize: fontScale(26),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                formattedDate,
                style: TextStyle(fontSize: fontScale(18)),
              ),
              SizedBox(height: heightScale(30)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Text(
                        "TEMPERATURE",
                        style: TextStyle(
                          fontSize: fontScale(16),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        hasError ? "--" : "$temperature°",
                        style: TextStyle(
                          fontSize: fontScale(28),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        "WEATHER",
                        style: TextStyle(
                          fontSize: fontScale(16),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        hasError ? "No Service" : weatherCondition,
                        style: TextStyle(
                          fontSize: fontScale(22),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
