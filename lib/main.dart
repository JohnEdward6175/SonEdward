import 'package:flutter/material.dart';
import 'homepage_screen.dart';
import 'signup_screen.dart';
import 'package:audioplayers/audioplayers.dart';

// Global audio player
final AudioPlayer backgroundAudioPlayer = AudioPlayer();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: LoginScreen.id,
      routes: {
        LoginScreen.id: (context) => const LoginScreen(),
        HomepageScreen.id: (context) => const HomepageScreen(),
        SignupScreen.id: (context) => const SignupScreen(),
      },
    );
  }
}

// ------------------- LOGIN SCREEN -------------------
class LoginScreen extends StatefulWidget {
  static const String id = 'login_screen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String currentImage = 'images/edd.png';

  void _showImageSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choose Image"),
        content: SizedBox(
          width: 320,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      currentImage = 'images/edd.png';
                    });
                    Navigator.of(context).pop();
                  },
                  child: Image.asset(
                    'images/edd.png',
                    width: 90,
                    height: 135,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      currentImage = 'images/eda.png';
                    });
                    Navigator.of(context).pop();
                  },
                  child: Image.asset(
                    'images/eda.png',
                    width: 90,
                    height: 135,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //pop up WARNING
  void _signInAnonymouslyWarning() {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Image.asset(
          'images/no_account.png',
          fit: BoxFit.contain,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              "Cancel",
              style: TextStyle(
                  color: Colors.white,
                  backgroundColor: Colors.black,
                  fontSize: 20),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              try {
                await backgroundAudioPlayer.setReleaseMode(ReleaseMode.loop);
                await backgroundAudioPlayer
                    .play(AssetSource('audio/elevator.mp3'));
              } catch (e) {
                debugPrint("Audio failed to play: $e");
              }

              Navigator.pushReplacementNamed(context, HomepageScreen.id);
            },
            child: const Text(
              "Continue",
              style: TextStyle(
                  color: Colors.white,
                  backgroundColor: Colors.green,
                  fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Scale factors for resizing
    double widthScale(double value) => value * screenWidth / 500;
    double heightScale(double value) => value * screenHeight / 900;
    double fontScale(double value) =>
        value * ((screenWidth + screenHeight) / 2) / 700;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('images/paper.png', fit: BoxFit.cover),
          ),
          Padding(
            padding: EdgeInsets.all(widthScale(16)),
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: _showImageSelectionDialog,
                        child: Container(
                          width: widthScale(210),
                          height: heightScale(320),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: AssetImage(currentImage),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: widthScale(7)),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: heightScale(20)),
                            Text(
                              'LOG IN',
                              style: TextStyle(
                                fontSize: fontScale(70),
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: heightScale(1)),
                            TextField(
                              decoration: InputDecoration(
                                hintText: 'USERNAME',
                                filled: true,
                                fillColor: const Color(0xFFE0E0E0),
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            SizedBox(height: heightScale(10)),
                            // ✅ Updated PASSWORD field (removed icon)
                            TextField(
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: 'PASSWORD',
                                filled: true,
                                fillColor: const Color(0xFFE0E0E0),
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            SizedBox(height: heightScale(15)),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: EdgeInsets.symmetric(
                                  vertical: heightScale(20),
                                  horizontal: widthScale(40),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'LOG IN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: fontScale(18),
                                ),
                              ),
                            ),
                            SizedBox(height: heightScale(10)),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, SignupScreen.id);
                              },
                              child: Text(
                                'SIGN UP',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: fontScale(20)),
                              ),
                            ),
                            SizedBox(height: heightScale(1)),
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                ' ',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: fontScale(15)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: heightScale(30),
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: _signInAnonymouslyWarning,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(
                    vertical: heightScale(16),
                    horizontal: widthScale(40),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Sign In Anonymously',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontScale(18),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
