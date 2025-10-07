import 'package:flutter/material.dart';
import 'homepage_screen.dart'; // Optional if you want to navigate after submit

class SignupScreen extends StatefulWidget {
  static const String id = 'signup_screen';
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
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
          // Background
          Positioned.fill(
            child: Image.asset('images/paper.png', fit: BoxFit.cover),
          ),
          Padding(
            padding: EdgeInsets.all(widthScale(16)),
            child: Center(
              child: SingleChildScrollView(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Static Sign-up icon on the left
                    Container(
                      width: widthScale(210),
                      height: heightScale(320),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: const DecorationImage(
                          image: AssetImage('images/sign_in.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: widthScale(7)),
                    // Right form fields
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: heightScale(20)),
                          Text(
                            'SIGN UP',
                            style: TextStyle(
                              fontSize: fontScale(38),
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: heightScale(10)),
                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              hintText: 'EMAIL',
                              filled: true,
                              fillColor: const Color(0xFFE0E0E0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(widthScale(12))),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          SizedBox(height: heightScale(10)),
                          TextField(
                            controller: usernameController,
                            decoration: InputDecoration(
                              hintText: 'USERNAME',
                              filled: true,
                              fillColor: const Color(0xFFE0E0E0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(widthScale(12))),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          SizedBox(height: heightScale(10)),
                          TextField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'PASSWORD',
                              filled: true,
                              fillColor: const Color(0xFFE0E0E0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(widthScale(12))),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: const Icon(Icons.lock_outline, color: Colors.black),
                            ),
                          ),
                          SizedBox(height: heightScale(15)),
                          ElevatedButton(
                            onPressed: () {
                              // Submit action (keep empty for now)
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(
                                vertical: heightScale(25),
                                horizontal: widthScale(40),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(widthScale(12)),
                              ),
                            ),
                            child: Text(
                              'SUBMIT',
                              style: TextStyle(color: Colors.white, fontSize: fontScale(18)),
                            ),
                          ),
                          SizedBox(height: heightScale(10)),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context); // Back to login
                            },
                            child: Text(
                              'Log In?',
                              style: TextStyle(color: Colors.black, fontSize: fontScale(16)),
                            ),
                          ),
                        ],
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
