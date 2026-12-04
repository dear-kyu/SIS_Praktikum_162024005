import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:latihan_week8/services/auth_service.dart';
import 'package:latihan_week8/util/rounded_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  void _loadCurrentUser() {
    final sessionUser = AuthService.instance.currentUser;
    final firebaseUser = FirebaseAuth.instance.currentUser;
    _userEmail = sessionUser?.email ?? firebaseUser?.email;
  }

  Future<void> _handleLogout() async {
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      'welcome_screen',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              onTap: _handleLogout,
              child: const Icon(
                Icons.power_settings_new,
                size: 26.0,
                color: Colors.white,
              ),
            ),
          ),
        ],
        title: const Text('Home Page', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Welcome to Goal Tracker!',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              if (_userEmail != null) ...[
                const SizedBox(height: 8.0),
                Text(
                  'Login sebagai: $_userEmail',
                  style: const TextStyle(fontSize: 14.0, color: Colors.black54),
                ),
              ],
              const SizedBox(height: 16.0),
              RoundedButton(
                colour: const Color(0xFF6F35A5),
                title: 'To Do List',
                onPressed: () {
                  Navigator.pushNamed(context, 'data_todo');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
