import 'package:flutter/material.dart';
import 'login_page.dart'; // Import halaman login
import 'signup_page.dart'; // Import halaman signup

void main() {
  runApp(const MainPage());
}

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DataDiecast',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F4E88)),
        useMaterial3: true,
      ),
      home: const WelcomePage(), // Halaman pertama yang dibuka
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(
        children: [
          // Dekorasi lingkaran di pojok kiri atas
          Positioned(
            top: -40,
            left: -40,
            child: _buildCircleDecoration(),
          ),
          
          // Dekorasi lingkaran di pojok kanan bawah
          Positioned(
            bottom: -50,
            right: -50,
            child: _buildCircleDecoration(),
          ),
          
          // Konten Utama
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  const Text(
                    'Welcome to DataDiecast.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const Spacer(),
                  // Tombol Login
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigasi ke LoginPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F4E88),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('Login', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Tombol Sign Up
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigasi ke SignUpPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SignUpPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD9D9D9),
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('Sign up', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 80), // Jarak dari bawah
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleDecoration() {
    return Container(
      width: 200,
      height: 200,
      decoration: const BoxDecoration(
        color: Color(0xFF32416E),
        shape: BoxShape.circle,
      ),
    );
  }
}